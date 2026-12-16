#include <fcitx-utils/capabilityflags.h>
#include <fcitx/addonfactory.h>
#include <fcitx/addonmanager.h>
#include <fcitx/inputcontext.h>
#include <fcitx/inputcontextmanager.h>
#include <fcitx/inputmethodengine.h>
#include <fcitx/inputpanel.h>
#include <fcitx/instance.h>
#include "preedit.hpp"

using namespace fcitx;
namespace {
struct State : InputContextProperty {
    Preedit edit;
};

bool allowed(CapabilityFlags flags) {
    using C = CapabilityFlag;
    for (auto blocked : {C::Password, C::Sensitive, C::Digit, C::Number, C::Dialable,
                         C::Email, C::Url, C::Terminal, C::Date, C::Time})
        if (flags.test(blocked)) return false;
    return flags.test(C::Preedit) && (flags.test(C::Alpha) || flags.test(C::Name) ||
        flags.test(C::SpellCheck) || flags.test(C::Multiline) || flags.test(C::WordCompletion));
}

void display(InputContext *ic, const std::string &word) {
    Text text(word, TextFormatFlag::Underline);
    text.setCursor(static_cast<int>(word.size()));
    ic->inputPanel().setClientPreedit(text);
    ic->updatePreedit();
}

class Engine final : public InputMethodEngine {
    FactoryFor<State> factory{[](InputContext &) { return new State; }};
public:
    explicit Engine(Instance *instance) {
        instance->inputContextManager().registerProperty("alifboxState", &factory);
    }
    void reset(const InputMethodEntry &, InputContextEvent &event) override {
        auto ic = event.inputContext();
        auto &edit = ic->propertyFor(&factory)->edit;
        bool visible = !edit.word.empty();
        edit.reset();
        if (visible) display(ic, {});
    }
    void keyEvent(const InputMethodEntry &entry, KeyEvent &event) override {
        auto ic = event.inputContext();
        if (!ic->hasFocus() || !allowed(ic->capabilityFlags())) {
            reset(entry, event);
            return;
        }
        if (event.isRelease() || event.key().isModifier()) return;
        auto key = event.key();
        Action action = Action::Flush;
        std::string text;
        if (!key.states().test(KeyState::Ctrl) && !key.states().test(KeyState::Alt) &&
            !key.states().test(KeyState::Super) && !key.states().test(KeyState::Meta)) {
            auto sym = key.sym();
            auto ch = Key::keySymToUnicode(sym);
            if (sym == FcitxKey_space && !key.states().test(KeyState::Shift)) action = Action::Space;
            else if (sym == FcitxKey_Return || sym == FcitxKey_KP_Enter || sym == FcitxKey_ISO_Enter)
                action = Action::Enter;
            else if (sym == FcitxKey_BackSpace) action = Action::Backspace;
            else if (sym == FcitxKey_Escape) action = Action::Escape;
            else if (ch > 32 && !(ch >= 127 && ch <= 160)) {
                text = Key::keySymToUTF8(sym);
                if (!text.empty()) action = Action::Text;
            }
        }
        auto &edit = ic->propertyFor(&factory)->edit;
        auto result = edit.key(action, text);
        if (result.handled || !result.commit.empty()) display(ic, edit.word);
        if (!result.commit.empty()) ic->commitString(result.commit);
        if (result.handled) event.filterAndAccept();
    }
};
class Factory final : public AddonFactory {
    AddonInstance *create(AddonManager *manager) override {
        return new Engine(manager->instance());
    }
};
}
FCITX_ADDON_FACTORY(Factory)
