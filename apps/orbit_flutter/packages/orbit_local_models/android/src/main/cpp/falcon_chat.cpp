#include "falcon.h"
#include "falcon_reply.h"
#include "llama.h"

#include <algorithm>
#include <array>
#include <memory>
#include <mutex>
#include <thread>

namespace orbit {
namespace {

constexpr uint32_t kContext = 1024;
constexpr int32_t kAnswerTokens = 128;
constexpr int32_t kBatch = 64;

bool is_cancelled(const std::atomic_bool &cancelled) {
    return cancelled.load(std::memory_order_relaxed);
}

// Non-tool Falcon3 Instruct template from the official GGUFs. Do not run
// Jinja or enable tool calls; only user/assistant text is supplied here.
std::string format_prompt(const std::string &prompt, const std::vector<std::string> &history,
                          size_t skip, const char *eos) {
    std::string text = "<|system|>\nVocê é o Orbit, um assistente útil. Responda em português do Brasil. "
                       "Escreva apenas a resposta do assistente para a última mensagem. "
                       "Não invente novas falas do usuário.\n";
    for (size_t i = skip; i + 1 < history.size(); i += 2) {
        const auto reply = FalconReply::first_turn(history[i + 1]);
        if (reply.empty()) continue;
        text += "<|user|>\n" + history[i] + "\n<|assistant|>\n";
        text.append(reply);
        text += eos;
        text += '\n';
    }
    return text + "<|user|>\n" + prompt + "\n<|assistant|>\n";
}

}  // namespace

const char *generate_falcon(const std::string &file, const std::string &prompt,
                            const std::vector<std::string> &history,
                            const std::atomic_bool &cancelled,
                            const std::function<void(const char *, int)> &on_token) {
    try {
        if (is_cancelled(cancelled)) return "cancelled";
        static std::once_flag init;
        std::call_once(init, [] {
            // Don't print prompt or response text to logcat.
            llama_log_set([](ggml_log_level, const char *, void *) {}, nullptr);
            llama_backend_init();
        });
        auto params = llama_model_default_params();
        params.n_gpu_layers = 0;
        params.load_mode = LLAMA_LOAD_MODE_MMAP;
        params.use_extra_bufts = false;
        params.progress_callback = [](float, void *data) {
            return !is_cancelled(*static_cast<const std::atomic_bool *>(data));
        };
        params.progress_callback_user_data = const_cast<std::atomic_bool *>(&cancelled);
        const auto model = std::unique_ptr<llama_model, decltype(&llama_model_free)>(
            llama_model_load_from_file(file.c_str(), params), llama_model_free);
        if (is_cancelled(cancelled)) return "cancelled";
        if (!model) return "load_failed";
        const auto *vocab = llama_model_get_vocab(model.get());
        const char *eos = llama_vocab_get_text(vocab, llama_vocab_eos(vocab));
        if (!eos) return "invalid_model";

        // Keep the newest complete turns that fit, but never silently truncate
        // the user's latest prompt. Leave room for the entire answer.
        std::vector<llama_token> tokens(kContext - kAnswerTokens);
        size_t skip = 0;
        int32_t token_count;
        do {
            if (is_cancelled(cancelled)) return "cancelled";
            const auto input = format_prompt(prompt, history, skip, eos);
            token_count = llama_tokenize(vocab, input.data(), input.size(), tokens.data(),
                                         tokens.size(), true, true);
            if (token_count > 0) break;
            if (skip + 1 >= history.size()) return "context_limit";
            skip += 2;
        } while (true);

        auto ctx_params = llama_context_default_params();
        ctx_params.n_ctx = kContext;
        ctx_params.n_batch = kBatch;
        ctx_params.n_ubatch = kBatch;
        ctx_params.n_threads = std::clamp(std::thread::hardware_concurrency(), 1u, 4u);
        ctx_params.n_threads_batch = ctx_params.n_threads;
        const auto ctx = std::unique_ptr<llama_context, decltype(&llama_free)>(
            llama_init_from_model(model.get(), ctx_params), llama_free);
        if (!ctx) return "load_failed";
        llama_set_abort_callback(ctx.get(), [](void *data) {
            return is_cancelled(*static_cast<const std::atomic_bool *>(data));
        }, const_cast<std::atomic_bool *>(&cancelled));

        for (int32_t i = 0; i < token_count; i += kBatch) {
            if (is_cancelled(cancelled)) return "cancelled";
            if (llama_decode(ctx.get(), llama_batch_get_one(tokens.data() + i,
                    std::min(kBatch, token_count - i))) != 0) {
                return is_cancelled(cancelled) ? "cancelled" : "generate_failed";
            }
        }

        const auto sampler = std::unique_ptr<llama_sampler, decltype(&llama_sampler_free)>(
            llama_sampler_chain_init(llama_sampler_chain_default_params()), llama_sampler_free);
        if (!sampler) return "generate_failed";
        llama_sampler_chain_add(sampler.get(), llama_sampler_init_top_k(40));
        llama_sampler_chain_add(sampler.get(), llama_sampler_init_top_p(0.9f, 1));
        llama_sampler_chain_add(sampler.get(), llama_sampler_init_temp(0.65f));
        llama_sampler_chain_add(sampler.get(), llama_sampler_init_dist(LLAMA_DEFAULT_SEED));

        FalconReply reply(on_token);
        for (int32_t i = 0; i < kAnswerTokens; ++i) {
            if (is_cancelled(cancelled)) return "cancelled";
            auto token = llama_sampler_sample(sampler.get(), ctx.get(), -1);
            if (llama_vocab_is_eog(vocab, token)) break;
            // Decoding without special tokens can silently hide a role change.
            const char *raw = llama_vocab_get_text(vocab, token);
            if (raw && FalconReply::is_turn_token(raw)) break;
            std::array<char, 256> piece{};
            const int len = llama_token_to_piece(vocab, token, piece.data(), piece.size(), 0, false);
            if (len < 0) {
                std::vector<char> larger(-len);
                const int size = llama_token_to_piece(vocab, token, larger.data(), larger.size(), 0, false);
                if (size <= 0) return "generate_failed";
                if (!reply.append({larger.data(), static_cast<std::size_t>(size)})) break;
            } else if (len > 0 && !reply.append({piece.data(), static_cast<std::size_t>(len)})) {
                break;
            }
            if (is_cancelled(cancelled)) return "cancelled";
            if (i + 1 < kAnswerTokens && llama_decode(ctx.get(), llama_batch_get_one(&token, 1)) != 0) {
                return is_cancelled(cancelled) ? "cancelled" : "generate_failed";
            }
        }
        if (is_cancelled(cancelled)) return "cancelled";
        reply.finish();
        if (is_cancelled(cancelled)) return "cancelled";
        return reply.has_text() ? nullptr : "empty_response";
    } catch (const std::exception &) {
        return "generate_failed";
    }
}
}  // namespace orbit
