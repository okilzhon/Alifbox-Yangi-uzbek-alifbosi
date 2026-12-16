#pragma once
#include <cstddef>
#include <string>
#include <utility>

extern "C" size_t alifbox_linux_convert(const char *, size_t, char *, size_t);

enum class Action { Text, Backspace, Space, Enter, Flush, Escape };
struct Result {
    bool handled;
    std::string commit;
};

// Each instance belongs to one input context. No document or clipboard reads.
struct Preedit {
    std::string word;
    bool bypass = false;
    void reset() {
        word.clear();
        bypass = false;
    }
    Result key(Action action, const std::string &text = {}) {
        if (bypass) {
            if (action == Action::Space || action == Action::Enter || action == Action::Flush)
                bypass = false;
            return {false, {}};
        }
        if (action == Action::Text) {
            if (word.size() + text.size() > 256) {
                bypass = true;
                return {false, std::exchange(word, {})};
            }
            word += text;
            return {true, {}};
        }
        if (word.empty())
            return {false, {}};
        if (action == Action::Backspace) {
            auto i = word.size() - 1;
            while (i && (word[i] & 0xc0) == 0x80) --i;
            word.resize(i);
            return {true, {}};
        }
        auto original = std::exchange(word, {});
        if (action == Action::Space || action == Action::Enter) {
            char output[1024];
            auto n = alifbox_linux_convert(original.data(), original.size(), output, sizeof output);
            if (n) original.assign(output, n);
            // Enter commits the converted word and still reaches the app.
            if (action == Action::Enter) return {false, original};
            original += ' ';
            return {true, original};
        }
        // Escape accepts the literal token. Navigation and shortcuts pass through.
        return {action == Action::Escape, original};
    }
};
