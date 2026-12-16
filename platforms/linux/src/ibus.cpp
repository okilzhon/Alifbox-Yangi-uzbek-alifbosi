#include <ibus.h>
#include "preedit.hpp"

struct AlifEngine {
    IBusEngine parent;
    Preedit *state;
    gboolean allowed;
    gboolean focused;
};
struct AlifEngineClass { IBusEngineClass parent; };
G_DEFINE_TYPE(AlifEngine, alif_engine, IBUS_TYPE_ENGINE)

static void display(IBusEngine *base) {
    auto &word = reinterpret_cast<AlifEngine *>(base)->state->word;
    ibus_engine_update_preedit_text_with_mode(base, ibus_text_new_from_string(word.c_str()),
        g_utf8_strlen(word.c_str(), -1), !word.empty(), IBUS_ENGINE_PREEDIT_COMMIT);
}
static void reset(IBusEngine *base) {
    auto state = reinterpret_cast<AlifEngine *>(base)->state;
    bool visible = !state->word.empty();
    state->reset();
    if (visible) display(base);
}
static void focus_in(IBusEngine *base) {
    auto self = reinterpret_cast<AlifEngine *>(base);
    self->focused = TRUE;
}
static void focus_out(IBusEngine *base) {
    auto self = reinterpret_cast<AlifEngine *>(base);
    self->focused = self->allowed = FALSE;
    self->state->reset(); // IBus handles the visible preedit on focus loss.
}
static void content(IBusEngine *base, guint purpose, guint hints) {
    auto self = reinterpret_cast<AlifEngine *>(base);
    self->allowed = (purpose == IBUS_INPUT_PURPOSE_FREE_FORM ||
                     purpose == IBUS_INPUT_PURPOSE_ALPHA ||
                     purpose == IBUS_INPUT_PURPOSE_NAME) &&
                    !(hints & IBUS_INPUT_HINT_PRIVATE);
    if (!self->allowed) reset(base);
}
static gboolean process(IBusEngine *base, guint key, guint, guint mods) {
    auto self = reinterpret_cast<AlifEngine *>(base);
    if (!self->focused || !self->allowed ||
        !(base->client_capabilities & IBUS_CAP_PREEDIT_TEXT) ||
        (mods & IBUS_RELEASE_MASK) || (key >= IBUS_KEY_Shift_L && key <= IBUS_KEY_Hyper_R) ||
        key == IBUS_KEY_ISO_Level3_Shift || key == IBUS_KEY_ISO_Level5_Shift || key == IBUS_KEY_Mode_switch)
        return FALSE;
    Action action = Action::Flush;
    char text[8]{};
    if (!(mods & (IBUS_CONTROL_MASK | IBUS_MOD1_MASK | IBUS_SUPER_MASK |
                  IBUS_META_MASK | IBUS_HYPER_MASK | IBUS_MOD4_MASK))) {
        auto ch = ibus_keyval_to_unicode(key);
        if (key == IBUS_KEY_space && !(mods & IBUS_SHIFT_MASK)) action = Action::Space;
        else if (key == IBUS_KEY_Return || key == IBUS_KEY_KP_Enter || key == IBUS_KEY_ISO_Enter)
            action = Action::Enter;
        else if (key == IBUS_KEY_BackSpace) action = Action::Backspace;
        else if (key == IBUS_KEY_Escape) action = Action::Escape;
        else if (ch && g_unichar_isprint(ch) && !g_unichar_isspace(ch)) {
            g_unichar_to_utf8(ch, text);
            action = Action::Text;
        }
    }
    auto result = self->state->key(action, text);
    if (result.handled || !result.commit.empty()) display(base);
    if (!result.commit.empty())
        ibus_engine_commit_text(base, ibus_text_new_from_string(result.commit.c_str()));
    return result.handled;
}
static void finalize(GObject *obj) {
    delete reinterpret_cast<AlifEngine *>(obj)->state;
    G_OBJECT_CLASS(alif_engine_parent_class)->finalize(obj);
}
static void alif_engine_init(AlifEngine *self) { self->state = new Preedit; }
static void alif_engine_class_init(AlifEngineClass *klass) {
    G_OBJECT_CLASS(klass)->finalize = finalize;
    auto engine = IBUS_ENGINE_CLASS(klass);
    engine->process_key_event = process;
    engine->set_content_type = content;
    engine->focus_in = focus_in;
    engine->focus_out = focus_out;
    engine->disable = focus_out;
    engine->reset = reset;
}
int main() {
    ibus_init();
    auto bus = ibus_bus_new();
    if (!ibus_bus_is_connected(bus)) return 1;
    g_signal_connect(bus, "disconnected", G_CALLBACK(ibus_quit), nullptr);
    auto factory = ibus_factory_new(ibus_bus_get_connection(bus));
    ibus_factory_add_engine(factory, "alifbox", alif_engine_get_type());
    if (!ibus_bus_request_name(bus, "org.freedesktop.IBus.AlifboX", 0)) return 1;
    ibus_main();
    g_object_unref(factory);
    g_object_unref(bus);
}
