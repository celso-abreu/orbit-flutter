#ifndef ORBIT_FALCON_REPLY_H
#define ORBIT_FALCON_REPLY_H

#include <cstddef>
#include <functional>
#include <string>
#include <string_view>

namespace orbit {

// Streams just one assistant turn, without leaking split role markers to Dart.
class FalconReply {
public:
    using Sink = std::function<void(const char *, int)>;

    explicit FalconReply(Sink emit);
    bool append(std::string_view bytes); // false when the next turn starts
    void finish();
    bool has_text() const { return emitted_ != 0; }

    static bool is_turn_token(std::string_view token);
    static std::string_view first_turn(std::string_view text);

private:
    void emit_to(std::size_t end);

    Sink emit_;
    std::string text_;
    std::size_t emitted_ = 0;
    bool stopped_ = false;
};

}  // namespace orbit
#endif
