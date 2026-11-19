#include "falcon.h"
#include "falcon_reply.h"
#include "gguf.h"
#include "llama.h"

#include <array>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <stdexcept>
#include <string_view>

using Bytes = std::vector<uint8_t>;

namespace {
void check(bool result, const char *description) {
    if (!result) throw std::runtime_error(description);
}

void number(Bytes &bytes, uint64_t value, size_t size) {
    for (size_t i = 0; i < size; ++i) bytes.push_back(uint8_t(value >> (i * 8)));
}
void text(Bytes &bytes, std::string_view value) {
    number(bytes, value.size(), 8);
    bytes.insert(bytes.end(), value.begin(), value.end());
}
void pad(Bytes &bytes) { bytes.resize((bytes.size() + 31) & ~size_t(31)); }

Bytes fixture(const std::array<float, 512> &expected) {
    Bytes bytes{'G', 'G', 'U', 'F'};
    number(bytes, 3, 4); // version
    number(bytes, 2, 8); // tensors
    number(bytes, 3, 8); // metadata
    text(bytes, "general.file_type"); number(bytes, 4, 4); number(bytes, 40, 4);
    text(bytes, "tokenizer.ggml.pre"); number(bytes, 8, 4); text(bytes, "falcon3");
    text(bytes, "tokenizer.ggml.tokens"); number(bytes, 9, 4); number(bytes, 8, 4);
    number(bytes, 2, 8); text(bytes, "Olá"); text(bytes, "fim");

    text(bytes, "mat"); number(bytes, 2, 4); number(bytes, 256, 8); number(bytes, 2, 8);
    number(bytes, 36, 4); number(bytes, 0, 8);
    text(bytes, "norm"); number(bytes, 1, 4); number(bytes, 1, 8);
    number(bytes, GGML_TYPE_F32, 4); number(bytes, 160, 8);
    pad(bytes);

    Bytes input(128);
    for (size_t i = 0; i < expected.size(); ++i) {
        const auto code = uint8_t(expected[i] / .125f + 1);
        input[i / 128 * 32 + i % 32] |= code << (6 - 2 * (i / 32 % 4));
    }
    bytes.insert(bytes.end(), input.begin(), input.end());
    number(bytes, 0x3e000000, 4); // scale 0.125f
    bytes.resize(bytes.size() + 28);
    number(bytes, 0x3f800000, 4); // norm 1.0f
    pad(bytes);
    return bytes;
}

void write(const char *path, const Bytes &bytes) {
    std::ofstream output(path, std::ios::binary);
    output.write(reinterpret_cast<const char *>(bytes.data()), bytes.size());
    check(bool(output), "write fixture");
}
void check_reply(std::string_view input, std::string_view expected, bool stops_while_streaming) {
    // Split everywhere, including inside markers and Portuguese UTF-8 chars.
    for (size_t split = 0; split <= input.size(); ++split) {
        std::string output;
        orbit::FalconReply reply([&](const char *bytes, int size) {
            output.append(bytes, size);
            check(expected.substr(0, output.size()) == output, "never stream a tentative role marker");
        });
        const bool needs_more = reply.append(input.substr(0, split)) && reply.append(input.substr(split));
        check(needs_more != stops_while_streaming, "recognize a new turn across token boundaries");
        reply.finish();
        check(output == expected, "stream only the assistant's first turn");
        check(reply.has_text() == !expected.empty(), "detect an empty first turn");
        check(!reply.append("More text"), "ignore pieces after the reply is finished");
    }
    check(orbit::FalconReply::first_turn(input) == expected, "exclude invented turns from old context");
}

void test_reply_boundaries() {
    check_reply("Olá, como posso ajudar?\n\n{user}\nFaça um pedido.", "Olá, como posso ajudar?", true);
    check_reply("Olá! Como posso ajudar você hoje?\nuser\n"
                "Write a python function to analyze a list of product reviews.",
                "Olá! Como posso ajudar você hoje?", true);
    check_reply("Olá!\r\n\tUsEr \r\nOutra pergunta.", "Olá!", true);
    check_reply("Olá!\nassistant\nOutra resposta.", "Olá!", true);
    check_reply("Olá!\nuser", "Olá!", false); // A final bare label is resolved by finish().
    check_reply("user", "user", false); // A legitimate single-word answer.
    check_reply("Os campos são:\nuser_id e username.\nUser profiles are optional.",
                "Os campos são:\nuser_id e username.\nUser profiles are optional.", false);
    check_reply("Exemplo:\n```text\nuser\nassistant\n```\nFim.",
                "Exemplo:\n```text\nuser\nassistant\n```\nFim.", false);
    check_reply("Olá!\r\n  {{UsEr}}\nFala inventada.", "Olá!", true);
    check_reply("Claro!<|user|>Outra pergunta.<|assistant|>Sim.", "Claro!", true);
    check_reply("Entendi.\nUsuário: Outra pergunta.", "Entendi.", true);
    check_reply("<|user|>Não é uma resposta.", "", true);
    check_reply("Use {user} no texto.\n{useful} não é um turno.",
                "Use {user} no texto.\n{useful} não é um turno.", false);
    check_reply("```text\n{user}\nUser: exemplo\n```\nFim.",
                "```text\n{user}\nUser: exemplo\n```\nFim.", false);
    check_reply("~~~text\n{user}\n~~~\n{assistant}\nFala seguinte.",
                "~~~text\n{user}\n~~~", true);
    check_reply("A expressão usa <", "A expressão usa <", false);
}

constexpr char kToyAnswer = 'X'; // Not a prefix of any role marker.

// A one-layer model with deterministic output. This exercises the GGUF loader,
// tokenizer, TQ matrix multiplication, chat decode and the actual abort path,
// without redistributing any weights or requiring network access.
Bytes tiny_llama_fixture(bool simulate_role_change = false) {
    constexpr uint64_t hidden = 256;
    constexpr uint64_t vocab_size = 260;
    constexpr int eos = 256;
    const std::array<std::string_view, 7> matrices{
        "attn_q", "attn_k", "attn_v", "attn_output", "ffn_gate", "ffn_up", "ffn_down"
    };
    Bytes bytes{'G', 'G', 'U', 'F'};
    number(bytes, 3, 4);
    number(bytes, 12, 8);
    number(bytes, 18, 8);
    const auto str = [&](std::string_view key, std::string_view value) {
        text(bytes, key); number(bytes, 8, 4); text(bytes, value);
    };
    const auto u32 = [&](std::string_view key, uint32_t value) {
        text(bytes, key); number(bytes, 4, 4); number(bytes, value, 4);
    };
    const auto array = [&](std::string_view key, uint32_t type, uint64_t count) {
        text(bytes, key); number(bytes, 9, 4); number(bytes, type, 4); number(bytes, count, 8);
    };
    str("general.architecture", "llama");
    u32("general.file_type", 40);
    u32("llama.context_length", 1024);
    u32("llama.embedding_length", hidden);
    u32("llama.block_count", 1);
    u32("llama.feed_forward_length", hidden);
    u32("llama.attention.head_count", 4);
    u32("llama.attention.head_count_kv", 4);
    u32("llama.rope.dimension_count", 64);
    text(bytes, "llama.attention.layer_norm_rms_epsilon"); number(bytes, 6, 4);
    number(bytes, 0x3727c5ac, 4); // float32(1e-5)
    str("tokenizer.ggml.model", "gpt2");
    str("tokenizer.ggml.pre", "falcon3");
    u32("tokenizer.ggml.bos_token_id", eos);
    u32("tokenizer.ggml.eos_token_id", eos);
    text(bytes, "tokenizer.ggml.add_bos_token"); number(bytes, 7, 4); number(bytes, 0, 1);
    array("tokenizer.ggml.merges", 8, 0);
    array("tokenizer.ggml.tokens", 8, vocab_size);
    int next = 256;
    for (int i = 0; i < 256; ++i) {
        // GPT-2 bytes-to-unicode mapping for a minimal byte-level vocabulary.
        const int c = (i >= 33 && i <= 126) || (i >= 161 && i <= 172) || i >= 174 ? i : next++;
        if (c < 128) text(bytes, std::string(1, char(c)));
        else text(bytes, std::string{char(0xc0 | (c >> 6)), char(0x80 | (c & 63))});
    }
    for (const auto token : {"<|endoftext|>", "<|system|>", "<|user|>", "<|assistant|>"}) {
        text(bytes, token);
    }
    array("tokenizer.ggml.token_type", 5, vocab_size);
    for (uint64_t i = 0; i < vocab_size; ++i) number(bytes, i < eos ? 1 : 3, 4);

    Bytes data;
    const auto tensor = [&](std::string_view name, uint32_t type, uint64_t height) {
        text(bytes, name); number(bytes, height == 1 ? 1 : 2, 4); number(bytes, hidden, 8);
        if (height != 1) number(bytes, height, 8);
        number(bytes, type, 4); number(bytes, data.size(), 8);
        if (type == 36) {
            data.resize(data.size() + hidden * height / 4, 0x55); // all trits are 1 (weight 0)
            number(data, 0x3f800000, 4);
            data.resize(data.size() + 28);
        } else if (type == GGML_TYPE_F32) {
            for (uint64_t i = 0; i < hidden; ++i) number(data, 0x3f800000, 4);
        } else {
            const uint64_t after_answer = simulate_role_change ? eos + 2 : kToyAnswer;
            for (uint64_t i = 0; i < hidden * height; ++i) {
                const auto token = i / hidden;
                const auto column = i % hidden;
                // Most inputs predict X; X itself can predict the <|user|> token.
                const bool set = name == "token_embd.weight"
                    ? column == (token == kToyAnswer ? 1u : 0u)
                    : (token == kToyAnswer && column == 0) || (token == after_answer && column == 1);
                number(data, set ? 0x3c00 : 0, 2);
            }
        }
        pad(data);
    };
    tensor("token_embd.weight", GGML_TYPE_F16, vocab_size);
    tensor("output_norm.weight", GGML_TYPE_F32, 1);
    tensor("output.weight", GGML_TYPE_F16, vocab_size);
    tensor("blk.0.attn_norm.weight", GGML_TYPE_F32, 1);
    tensor("blk.0.ffn_norm.weight", GGML_TYPE_F32, 1);
    for (const auto matrix : matrices) tensor("blk.0." + std::string(matrix) + ".weight", 36, hidden);
    pad(bytes);
    bytes.insert(bytes.end(), data.begin(), data.end());
    return bytes;
}

int smoke_model(const char *source, const char *target) {
    if (std::filesystem::exists(target)) {
        std::cerr << "Choose a new path for the converted GGUF.\n";
        return 1;
    }
    std::atomic_bool cancelled(false);
    const char *error = orbit::repack_falcon(source, target, cancelled, [](int percent) {
        if (percent % 10 == 0) std::cerr << "Preparing: " << percent << "%\n";
    });
    if (!error) {
        error = orbit::generate_falcon(target, "Quanto é 2 mais 2? Responda em uma frase curta.",
            {}, cancelled, [](const char *bytes, int size) { std::cout.write(bytes, size).flush(); });
        std::cout << '\n';
    }
    if (error) {
        std::cerr << error << '\n';
        std::filesystem::remove(target);
    }
    return error ? 1 : 0;
}

}  // namespace

int main(int argc, char **argv) {
    if (argc == 3) return smoke_model(argv[1], argv[2]);
    if (argc != 1) return 2;
    const char *source = "falcon-fixture.i2_s.gguf";
    const char *target = "falcon-fixture.tq1_0.gguf";
    const auto cleanup = [&]() {
        std::filesystem::remove(source);
        std::filesystem::remove(target);
    };
    cleanup();
    try {
        test_reply_boundaries();
        std::array<float, 512> expected{};
        uint32_t seed = 17;
        for (float &weight : expected) {
            seed = 1664525 * seed + 1013904223;
            weight = (int((seed >> 16) % 3) - 1) * 0.125f;
        }
        auto input = fixture(expected);
        write(source, input);
        std::atomic_bool cancelled(false);
        int percent = -1;
        const auto on_progress = [&](int value) {
            check(value >= percent, "progress must not go backward");
            percent = value;
        };
        const char *error = orbit::repack_falcon(source, target, cancelled, on_progress);
        check(!error, error);
        check(percent == 100, "progress at completion");

        // Read the result with upstream's actual GGUF reader and TQ1_0 decoder.
        ggml_context *ggml = nullptr;
        auto *gguf = gguf_init_from_file(target, gguf_init_params{false, &ggml});
        check(gguf && ggml, "read converted GGUF");
        check(gguf_get_val_u32(gguf, gguf_find_key(gguf, "general.file_type")) == LLAMA_FTYPE_MOSTLY_TQ1_0,
              "set current file type");
        check(gguf_get_tensor_type(gguf, 0) == GGML_TYPE_TQ1_0 && gguf_get_tensor_offset(gguf, 1) == 128,
              "update type and alignment after tensor shrinks");
        check(ggml_get_tensor(ggml, "mat") && ggml_get_tensor(ggml, "norm"), "preserve tensor names");
        check(*static_cast<float *>(ggml_get_tensor(ggml, "norm")->data) == 1.0f, "preserve F32 data");
        std::array<float, 512> decoded{};
        ggml_get_type_traits(GGML_TYPE_TQ1_0)->to_float(ggml_get_tensor(ggml, "mat")->data, decoded.data(), 512);
        check(expected == decoded, "preserve the exact ternary values of the fixture");
        ggml_free(ggml);
        gguf_free(gguf);

        auto malformed = input;
        malformed[malformed.size() - 192] = 0xff; // tensor's first byte has trits 3
        write(source, malformed);
        error = orbit::repack_falcon(source, target, cancelled, [](int) {});
        check(error && std::string_view(error) == "invalid_model", "reject a fourth ternary digit");

        input.resize(input.size() - 64);
        write(source, input);
        error = orbit::repack_falcon(source, target, cancelled, [](int) {});
        check(error && std::string_view(error) == "invalid_model", "reject a truncated tensor");

        cancelled.store(true);
        error = orbit::repack_falcon(source, target, cancelled, [](int) {});
        check(error && std::string_view(error) == "cancelled", "cancel before reading");
        error = orbit::generate_falcon(target, "Olá", {}, cancelled, [](const char *, int) {});
        check(error && std::string_view(error) == "cancelled", "cancel before loading model");
        cancelled.store(false);
        error = orbit::generate_falcon("absent.gguf", "Olá", {}, cancelled, [](const char *, int) {});
        check(error && std::string_view(error) == "load_failed", "fail gracefully on a missing model");
        write(source, tiny_llama_fixture());
        error = orbit::repack_falcon(source, target, cancelled, [](int) {});
        check(!error, error);
        std::string answer;
        error = orbit::generate_falcon(target, "Olá, Orbit!", {"Oi!", "Olá!"}, cancelled,
            [&](const char *bytes, int size) { answer.append(bytes, size); });
        check(!error, error);
        check(answer == std::string(128, kToyAnswer), "generate with the converted toy model");

        error = orbit::generate_falcon(target, std::string(1100, 'z'), {}, cancelled, [](const char *, int) {});
        check(error && std::string_view(error) == "context_limit", "report a prompt that does not fit");
        answer.clear();
        error = orbit::generate_falcon(target, "Olá", {}, cancelled, [&](const char *bytes, int size) {
            answer.append(bytes, size);
            cancelled.store(true);
        });
        check(error && std::string_view(error) == "cancelled" && answer == std::string(1, kToyAnswer),
              "cancel after the first token");

        cancelled.store(false);
        write(source, tiny_llama_fixture(true));
        error = orbit::repack_falcon(source, target, cancelled, [](int) {});
        check(!error, error);
        answer.clear();
        error = orbit::generate_falcon(target, "Olá", {}, cancelled,
            [&](const char *bytes, int size) { answer.append(bytes, size); });
        check(!error, error);
        check(answer == std::string(1, kToyAnswer),
              "stop before a hidden user role token and do not generate its continuation");
        cleanup();
    } catch (const std::exception &error) {
        cleanup();
        std::cerr << error.what() << '\n';
        return 1;
    }
}
