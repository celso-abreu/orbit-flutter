#include "falcon_reply.h"

#include <algorithm>
#include <array>
#include <utility>

namespace orbit {
namespace {

using namespace std::string_view_literals;

constexpr std::array kTurnTokens{
    "<|user|>"sv, "<|assistant|>"sv, "<|system|>"sv, "<|tool|>"sv,
};
constexpr std::array kLineMarkers{
    "{user}"sv, "{assistant}"sv, "{system}"sv, "{{user}}"sv, "{{assistant}}"sv,
    "[user]"sv, "[assistant]"sv, "user:"sv, "assistant:"sv, "usuário:"sv, "assistente:"sv,
};
constexpr std::array kBareRoles{
    "user"sv, "assistant"sv, "system"sv, "usuário"sv, "assistente"sv,
};

enum class Match { none, prefix, complete };

char lower_ascii(char ch) {
    return ch >= 'A' && ch <= 'Z' ? char(ch + ('a' - 'A')) : ch;
}

bool matches_prefix(std::string_view prefix, std::string_view marker, bool ignore_case) {
    return prefix.size() <= marker.size() &&
        std::equal(prefix.begin(), prefix.end(), marker.begin(), [ignore_case](char a, char b) {
            return (ignore_case ? lower_ascii(a) : a) == b;
        });
}

template <std::size_t N>
Match match_at(std::string_view suffix, const std::array<std::string_view, N> &markers,
               bool ignore_case = false) {
    Match match = Match::none;
    for (const auto marker : markers) {
        const auto prefix = suffix.substr(0, marker.size());
        if (!matches_prefix(prefix, marker, ignore_case)) continue;
        if (prefix.size() == marker.size()) return Match::complete;
        match = Match::prefix;
    }
    return match;
}

std::string_view trim_end(std::string_view text) {
    const auto last = text.find_last_not_of(" \t\r\n");
    return last == std::string_view::npos ? text.substr(0, 0) : text.substr(0, last + 1);
}

Match match_bare_role(std::string_view suffix, bool finished) {
    const auto newline = suffix.find('\n');
    const auto line = trim_end(suffix.substr(0, newline));
    for (const auto role : kBareRoles) {
        if (!matches_prefix(line, role, true)) continue;
        // Keep a possible role private until it is a complete line. `user_id`
        // and `user profiles` are ordinary text, not turn boundaries.
        if (!finished && newline == std::string_view::npos) return Match::prefix;
        if (line.size() == role.size()) return Match::complete;
    }
    return Match::none;
}

struct Boundary {
    std::size_t offset;
    Match match;
};

Boundary find_boundary(std::string_view text, bool finished = false) {
    bool line_start = true;
    char fence = '\0';
    std::size_t fence_length = 0;
    for (std::size_t i = 0; i < text.size(); ++i) {
        const char ch = text[i];
        const auto suffix = text.substr(i);
        if (ch == '<') {
            const auto match = match_at(suffix, kTurnTokens);
            if (match != Match::none) return {i, match};
        }
        if (ch == '\n') {
            line_start = true;
        } else if (line_start && ch != ' ' && ch != '\t' && ch != '\r') {
            line_start = false;
            if (ch == '`' || ch == '~') {
                const auto end = suffix.find_first_not_of(ch);
                const auto length = end == std::string_view::npos ? suffix.size() : end;
                if (!fence && length >= 3) {
                    fence = ch;
                    fence_length = length;
                } else if (fence == ch && length >= fence_length) {
                    const auto rest = suffix.substr(length);
                    const auto line = rest.substr(0, rest.find('\n'));
                    if (line.find_first_not_of(" \t\r") == std::string_view::npos) fence = '\0';
                }
            }
            // Text aliases are only structural at a line start, outside code.
            if (!fence) {
                auto match = match_at(suffix, kLineMarkers, true);
                // A bare label follows an answer; `user` alone can be a valid reply.
                if (match != Match::complete && !trim_end(text.substr(0, i)).empty()) {
                    const auto bare = match_bare_role(suffix, finished);
                    if (bare != Match::none) match = bare;
                }
                if (match != Match::none) return {i, match};
            }
        }
    }
    return {text.size(), Match::none};
}

}  // namespace

FalconReply::FalconReply(Sink emit) : emit_(std::move(emit)) {}

bool FalconReply::append(std::string_view bytes) {
    if (stopped_) return false;
    text_.append(bytes);
    // Generation is token-capped. Keep that small buffer so we can recognize
    // absolute line starts and split markers without sending tentative bytes.
    const auto boundary = find_boundary(text_);
    stopped_ = boundary.match == Match::complete;
    emit_to(trim_end(std::string_view(text_).substr(0, boundary.offset)).size());
    return !stopped_;
}

void FalconReply::finish() {
    if (stopped_) return;
    // EOS also completes a bare role line. An incomplete label remains literal.
    emit_to(trim_end(first_turn(text_)).size());
    stopped_ = true;
}

void FalconReply::emit_to(std::size_t end) {
    if (end <= emitted_) return;
    emit_(text_.data() + emitted_, static_cast<int>(end - emitted_));
    emitted_ = end;
}

bool FalconReply::is_turn_token(std::string_view token) {
    return std::find(kTurnTokens.begin(), kTurnTokens.end(), token) != kTurnTokens.end();
}

std::string_view FalconReply::first_turn(std::string_view text) {
    const auto boundary = find_boundary(text, true);
    return boundary.match == Match::complete ? trim_end(text.substr(0, boundary.offset)) : text;
}

}  // namespace orbit
