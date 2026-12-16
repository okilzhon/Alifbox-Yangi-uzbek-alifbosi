#include "../src/preedit.hpp"
#include <iostream>
#define CHECK(test) do { if (!(test)) { std::cerr << "Failed: " #test << '\n'; return 1; } } while (false)
int main() {
    Preedit a, b;
    for (auto ch : {"c","h","o","x"}) CHECK(a.key(Action::Text, ch).handled);
    CHECK(a.key(Action::Backspace).handled);
    a.key(Action::Text, "y");
    CHECK(a.word == "choy");
    b.key(Action::Text, "sh");
    CHECK(a.key(Action::Space).commit == "çoy ");
    CHECK(!a.key(Action::Space).handled);
    CHECK(b.key(Action::Escape).commit == "sh");
    b.key(Action::Text, "Ö");
    CHECK(b.key(Action::Backspace).handled && b.word.empty());
    CHECK(!b.key(Action::Backspace).handled);
    b.key(Action::Text, "choy");
    CHECK(b.key(Action::Space).commit == "çoy ");
    a.key(Action::Text, "ch");
    auto literal = a.key(Action::Flush);
    CHECK(literal.commit == "ch" && !literal.handled);
    a.key(Action::Text, "choy");
    auto enter = a.key(Action::Enter);
    CHECK(enter.commit == "çoy" && !enter.handled && a.word.empty());
    CHECK(!a.key(Action::Enter).handled && a.key(Action::Enter).commit.empty());
    a.key(Action::Text, "@shahar");
    CHECK(a.key(Action::Space).commit == "@shahar ");
    a.key(Action::Text, "choy");
    a.reset();
    CHECK(a.word.empty() && !a.key(Action::Space).handled);
    auto longword = std::string(256, 'x');
    a.key(Action::Text, longword);
    auto overflow = a.key(Action::Text, "y");
    CHECK(!overflow.handled && overflow.commit == longword);
    CHECK(!a.key(Action::Text, "sh").handled);
    CHECK(!a.key(Action::Space).handled);
    CHECK(a.key(Action::Text, "sh").handled);
    CHECK(a.key(Action::Space).commit == "ş ");
}
