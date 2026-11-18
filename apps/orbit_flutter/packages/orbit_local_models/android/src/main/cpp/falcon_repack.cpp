#include "falcon.h"
#include "llama.h"

#include <algorithm>
#include <array>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <fstream>
#include <string_view>

namespace orbit {
namespace {

// Compatibility with the I2_S layout from the December 2024 Falcon3 release:
// 128 weights in 32 bytes (planes from MSB to LSB), then one float scale and
// padding per tensor. Type 36 has a different meaning in upstream llama.cpp.
// Reference: microsoft/BitNet@933e8950bda04566893fe19194a35e46c5f29bd3,
// src/ggml-bitnet-mad.cpp (quantize_i2_s).
constexpr uint32_t kI2S = 36;
constexpr uint32_t kFalconFileType = 40;
constexpr size_t kHeaderLimit = 16 * 1024 * 1024;
constexpr size_t kChunk = 1024 * 1024;
constexpr size_t kTq1BlockBytes = 54;

struct Failure { const char *code; };
void require(bool condition) {
    if (!condition) throw Failure{"invalid_model"};
}

void check_cancelled(const std::atomic_bool &cancelled) {
    if (cancelled.load(std::memory_order_relaxed)) throw Failure{"cancelled"};
}

uint64_t align_to(uint64_t value, uint64_t alignment) {
    return (value + alignment - 1) & ~(alignment - 1);
}

struct Header {
    std::vector<uint8_t> data;
    size_t pos = 0;

    void skip(uint64_t size) {
        require(size <= data.size() - pos);
        pos += size;
    }
    uint64_t read(size_t size) {
        const size_t start = pos;
        skip(size);
        uint64_t result = 0;
        for (size_t i = 0; i < size; ++i) {
            result |= uint64_t(data[start + i]) << (8 * i);
        }
        return result;
    }
    std::string_view text() {
        const uint64_t size = read(8);
        const size_t start = pos;
        skip(size);
        return {reinterpret_cast<const char *>(data.data() + start), size_t(size)};
    }
    void write(size_t offset, uint64_t value, size_t size) {
        for (size_t i = 0; i < size; ++i) data[offset + i] = uint8_t(value >> (8 * i));
    }
    void skip_value(uint32_t type) {
        if (type == 9) {  // array of non-array values
            const auto element_type = read(4);
            const auto count = read(8);
            require(element_type <= 12 && element_type != 9 && count <= kHeaderLimit);
            for (uint64_t i = 0; i < count; ++i) skip_value(element_type);
        } else if (type == 8) {
            text();
        } else {
            constexpr std::array<size_t, 13> sizes{1, 1, 2, 2, 4, 4, 4, 1, 0, 0, 8, 8, 8};
            require(type < sizes.size());
            skip(sizes[type]);
        }
    }
};

struct Tensor {
    bool quantized;
    uint64_t source_offset;
    uint64_t source_bytes;
    uint64_t target_offset;
};

// Decode the ternary digits (0,1,2), and pack them into standard GGML TQ1_0.
// The two encodings use different orderings, even though both are ternary.
void repack_block(const uint8_t *src, uint8_t *dst, uint16_t scale) {
    const auto digit = [src](size_t i) -> unsigned {
        return (src[32 * (i / 128) + i % 32] >> (6 - 2 * ((i / 32) % 4))) & 3u;
    };
    const auto pack = [&](size_t start, size_t stride, size_t count) -> uint8_t {
        unsigned code = 0;
        for (size_t n = 0; n < count; ++n) code = 3 * code + digit(start + n * stride);
        if (count == 4) code *= 3;
        return uint8_t((code * 256 + 242) / 243);
    };
    for (size_t i = 0; i < 32; ++i) dst[i] = pack(i, 32, 5);
    for (size_t i = 0; i < 16; ++i) dst[32 + i] = pack(160 + i, 16, 5);
    for (size_t i = 0; i < 4; ++i) dst[48 + i] = pack(240 + i, 4, 4);
    dst[52] = uint8_t(scale);
    dst[53] = uint8_t(scale >> 8);
}

void read_exact(std::istream &file, uint8_t *bytes, size_t size) {
    if (!file.read(reinterpret_cast<char *>(bytes), size)) throw Failure{"storage"};
}
void write_exact(std::ostream &file, const uint8_t *bytes, size_t size) {
    if (!file.write(reinterpret_cast<const char *>(bytes), size)) throw Failure{"storage"};
}

}  // namespace

const char *repack_falcon(const std::string &source, const std::string &target,
                          const std::atomic_bool &cancelled,
                          const std::function<void(int)> &progress) {
    try {
        check_cancelled(cancelled);
        require(ggml_blck_size(GGML_TYPE_TQ1_0) == 256 && ggml_type_size(GGML_TYPE_TQ1_0) == kTq1BlockBytes);
        std::ifstream in(source, std::ios::binary | std::ios::ate);
        if (!in) return "storage";
        const std::streamoff source_size = in.tellg();
        require(source_size >= 24 && source_size <= 6LL * 1024 * 1024 * 1024);
        uint64_t file_size = uint64_t(source_size);
        Header header{std::vector<uint8_t>(std::min<uint64_t>(file_size, kHeaderLimit))};
        in.seekg(0);
        read_exact(in, header.data.data(), header.data.size());
        require(header.read(4) == 0x46554747 && header.read(4) == 3);
        const auto tensor_count = header.read(8);
        const auto metadata_count = header.read(8);
        require(tensor_count > 0 && tensor_count <= 1024 && metadata_count <= 1024);
        uint64_t alignment = 32;
        bool falcon = false;
        bool i2s_file = false;
        for (uint64_t i = 0; i < metadata_count; ++i) {
            const auto name = header.text();
            const auto type = header.read(4);
            if (name == "general.file_type") {
                const auto offset = header.pos;
                require(type == 4 && header.read(4) == kFalconFileType);
                header.write(offset, LLAMA_FTYPE_MOSTLY_TQ1_0, 4);
                i2s_file = true;
            } else if (name == "general.alignment") {
                require(type == 4);
                alignment = header.read(4);
                require(alignment >= 32 && alignment <= 4096 && (alignment & (alignment - 1)) == 0);
            } else if (name == "tokenizer.ggml.pre") {
                require(type == 8);
                falcon = header.text() == "falcon3";
            } else {
                header.skip_value(type);
            }
        }
        require(falcon && i2s_file);

        std::vector<Tensor> tensors;
        uint64_t target_end = 0;
        uint64_t source_end = 0;
        bool has_ternary = false;
        for (uint64_t i = 0; i < tensor_count; ++i) {
            header.text();
            const auto dimensions = header.read(4);
            require(dimensions > 0 && dimensions <= 4);
            uint64_t elements = 1;
            uint64_t row_width = 0;
            for (uint64_t j = 0; j < dimensions; ++j) {
                const auto length = header.read(8);
                require(length > 0 && length <= (4 * file_size) / elements);
                if (j == 0) row_width = length;
                elements *= length;
            }
            const auto type_pos = header.pos;
            const auto type = header.read(4);
            const auto offset_pos = header.pos;
            const auto offset = header.read(8);
            const bool quantized = type == kI2S;
            require(quantized || type == GGML_TYPE_F16 || type == GGML_TYPE_F32);
            if (quantized) {
                require(dimensions == 2 && row_width % 256 == 0);
                header.write(type_pos, GGML_TYPE_TQ1_0, 4);
                has_ternary = true;
            }
            const auto size = quantized ? elements / 4 + 32
                                        : elements * (type == GGML_TYPE_F32 ? 4 : 2);
            require(offset >= source_end && offset % alignment == 0 && offset <= file_size &&
                    size <= file_size - offset);
            const auto dest = align_to(target_end, alignment);
            header.write(offset_pos, dest, 8);
            tensors.push_back(Tensor{quantized, offset, size, dest});
            source_end = offset + size;
            target_end = dest + (quantized ? elements / 256 * kTq1BlockBytes : size);
        }
        const auto data_offset = align_to(header.pos, alignment);
        require(has_ternary && data_offset <= header.data.size() &&
                data_offset <= file_size && source_end <= file_size - data_offset);

        std::ofstream out(target, std::ios::binary | std::ios::trunc);
        if (!out) return "storage";
        write_exact(out, header.data.data(), data_offset);
        std::vector<uint8_t> input(kChunk);
        std::vector<uint8_t> packed(kChunk / 64 * kTq1BlockBytes);
        const std::array<uint8_t, 4096> zeroes{};
        uint64_t written = 0;
        int last_progress = -1;
        for (const auto &tensor : tensors) {
            check_cancelled(cancelled);
            write_exact(out, zeroes.data(), tensor.target_offset - written);
            written = tensor.target_offset;
            uint16_t half_scale = 0;
            uint64_t remaining = tensor.source_bytes;
            if (tensor.quantized) {
                remaining -= 32;
                in.seekg(data_offset + tensor.source_offset + remaining);
                std::array<uint8_t, 4> scale_bytes{};
                read_exact(in, scale_bytes.data(), scale_bytes.size());
                uint32_t bits = 0;
                for (size_t i = 0; i < scale_bytes.size(); ++i) bits |= uint32_t(scale_bytes[i]) << (8 * i);
                float scale;
                std::memcpy(&scale, &bits, sizeof(scale));
                require(std::isfinite(scale) && scale >= 0 && scale <= 65504.f);
                half_scale = ggml_fp32_to_fp16(scale);
            }
            in.seekg(data_offset + tensor.source_offset);
            uint64_t consumed = data_offset + tensor.source_offset;
            while (remaining > 0) {
                check_cancelled(cancelled);
                const size_t size = std::min<uint64_t>(remaining, kChunk);
                read_exact(in, input.data(), size);
                if (tensor.quantized) {
                    const auto end = input.begin() + size;
                    // A pair of set bits would encode a fourth value, not a trit.
                    require(std::none_of(input.begin(), end, [](uint8_t packed) {
                        return (packed & (packed >> 1) & 0x55) != 0;
                    }));
                    for (size_t i = 0; i < size / 64; ++i) {
                        repack_block(input.data() + i * 64, packed.data() + i * kTq1BlockBytes, half_scale);
                    }
                    const size_t output_size = size / 64 * kTq1BlockBytes;
                    write_exact(out, packed.data(), output_size);
                    written += output_size;
                } else {
                    write_exact(out, input.data(), size);
                    written += size;
                }
                consumed += size;
                remaining -= size;
                const int percent = std::min(99, int(consumed * 100 / file_size));
                if (percent > last_progress) {
                    progress(percent);
                    last_progress = percent;
                }
            }
        }
        // Unlike the old reader, upstream GGUF expects the last tensor's pad too.
        write_exact(out, zeroes.data(), align_to(written, alignment) - written);
        out.close();
        if (!out) return "storage";
        check_cancelled(cancelled);
        progress(100);
        return nullptr;
    } catch (const Failure &failure) {
        return failure.code;
    } catch (const std::exception &) {
        return "prepare_failed";
    }
}
}  // namespace orbit
