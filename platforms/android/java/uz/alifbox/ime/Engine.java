package uz.alifbox.ime;

import android.text.InputType;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputConnection;

final class Engine {
    // Without the native library the keyboard still types; it only stops converting.
    private static final boolean LOADED = load();
    private static boolean load() {
        try { System.loadLibrary("alifbox"); return true; } catch (UnsatisfiedLinkError e) { return false; }
    }
    private static native String convert(String word);

    private String word = "";
    private boolean bypass;
    // Backspace right after Space restores the typed word: undoFrom is what Space committed.
    private String undoFrom = "", undoTo = "";
    private int undoAt = -1;
    // Selection updates arrive late. stale counts our own commits whose update has not arrived:
    // until then every update describes older text and must not end the current word.
    private int stale;

    static boolean ordinary(EditorInfo info) {
        if (!LOADED || info == null || (info.inputType & InputType.TYPE_MASK_CLASS) != InputType.TYPE_CLASS_TEXT
                || (info.imeOptions & EditorInfo.IME_FLAG_NO_PERSONALIZED_LEARNING) != 0
                || (info.inputType & InputType.TYPE_TEXT_FLAG_NO_SUGGESTIONS) != 0) return false;
        switch (info.inputType & InputType.TYPE_MASK_VARIATION) {
            case InputType.TYPE_TEXT_VARIATION_NORMAL:
            case InputType.TYPE_TEXT_VARIATION_SHORT_MESSAGE:
            case InputType.TYPE_TEXT_VARIATION_LONG_MESSAGE:
            case InputType.TYPE_TEXT_VARIATION_PERSON_NAME:
            case InputType.TYPE_TEXT_VARIATION_WEB_EDIT_TEXT:
                return true;
            default: return false;
        }
    }

    void clear() { word = ""; bypass = false; undoFrom = ""; }
    void reset() { clear(); stale = 0; }

    /** What Space would commit for the current word, or "" when it would stay as typed. */
    String preview() {
        if (word.isEmpty() || bypass) return "";
        String next = convert(word);
        return next == null || next.equals(word) ? "" : next;
    }

    void finish(InputConnection ic) {
        if (!word.isEmpty() && ic != null && ic.finishComposingText()) stale++;
        clear();
    }

    /** Enter: commit the word converted, as Space would, but without a space or undo. */
    void accept(InputConnection ic) {
        if (word.isEmpty() || ic == null) { finish(ic); return; }
        String literal = word;
        clear();
        String result = convert(literal);
        if (ic.commitText(result == null ? literal : result, 1)) stale++;
        else ic.finishComposingText();
    }

    void selection(InputConnection ic, int start, int end, int left, int right) {
        if (!undoFrom.isEmpty() && left < 0) {
            if (start != end || undoAt >= 0 && start != undoAt) undoFrom = "";
            else undoAt = start;
        }
        if (stale > 0) {
            if (left < 0) { stale--; return; }
            if (right - left != word.length()) return;
            stale = 0; // the update shows the current word, so nothing older is still on its way
        }
        if (word.isEmpty()) return;
        // A shorter composition is a late update for this word; a moved cursor is the user's.
        if (left < 0) clear();
        else if (start != end || end != right || right - left > word.length()) finish(ic);
    }

    void type(InputConnection ic, String key, boolean automatic) {
        if (ic == null) { clear(); return; }
        undoFrom = "";
        if (!automatic || bypass) {
            if (!word.isEmpty()) finish(ic);
            if (key.equals(" ")) bypass = false;
            if (ic.commitText(key, 1)) stale++;
            return;
        }
        if (key.equals(" ")) {
            String literal = word;
            clear();
            String result = literal.isEmpty() ? "" : convert(literal);
            if (result == null) result = literal;
            if (!ic.commitText(result + " ", 1)) { ic.finishComposingText(); return; }
            stale++;
            if (!result.equals(literal)) { undoFrom = result + " "; undoTo = literal + " "; undoAt = -1; }
        } else if (word.length() + key.length() > 256) {
            finish(ic);
            bypass = true;
            if (ic.commitText(key, 1)) stale++;
        } else {
            String next = word + key;
            word = next;
            if (!ic.setComposingText(next, 1)) {
                finish(ic);
                bypass = true;
                if (ic.commitText(key, 1)) stale++;
            }
        }
    }

    boolean backspace(InputConnection ic) {
        if (word.isEmpty()) return ic != null && undo(ic);
        if (ic == null) return false;
        word = word.substring(0, word.offsetByCodePoints(word.length(), -1));
        if (word.isEmpty()) { if (ic.commitText("", 1)) stale++; }
        else if (!ic.setComposingText(word, 1)) finish(ic);
        return true;
    }

    private boolean undo(InputConnection ic) {
        String from = undoFrom;
        undoFrom = "";
        CharSequence before = from.isEmpty() ? null : ic.getTextBeforeCursor(from.length(), 0);
        if (before == null || !from.contentEquals(before)) return false;
        ic.beginBatchEdit();
        ic.deleteSurroundingText(from.length(), 0);
        ic.commitText(undoTo, 1);
        ic.endBatchEdit();
        stale++;
        return true;
    }
}
