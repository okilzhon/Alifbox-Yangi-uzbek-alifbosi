package uz.alifbox.ime;
import android.content.res.Configuration;
import android.graphics.drawable.Drawable;
import android.graphics.drawable.GradientDrawable;
import android.inputmethodservice.InputMethodService;
import android.os.SystemClock;
import android.text.InputType;
import android.text.TextUtils;
import android.view.*;
import android.view.inputmethod.*;
import android.widget.*;
import java.util.Locale;
import static uz.alifbox.ime.Ui.*;

public final class Keyboard extends InputMethodService {
    private static final String[][] PAGES = {
        {"qwertyuiop","asdfghjkl","zxcvbnm"},
        {"1234567890","@#$%&-+()","!?/:;_*"},
        {"[]{}<>~^=|","€£¥•\\©®…'","№°§«»–—"}
    };
    private static final int LIME = 0xffc6f6a1;
    private final Engine engine = new Engine();
    private boolean shift, caps, autoCap, deleting, auto = true;
    // The user turned off a Shift the field asked for; stays off until the field stops asking.
    private boolean declined;
    private int page, back, face, fn, ink, muted, uz, accent, shade;
    private long lastShift;
    private FrameLayout root;
    private LinearLayout board;
    private TextView bubble, space;
    private final Runnable repeat = new Runnable() {
        @Override public void run() { erase(); board.postDelayed(this,50); }
    };
    // Every key ticks on touch-down; character keys also show their letter above the finger.
    private final View.OnTouchListener press = (v,e) -> {
        int a = e.getActionMasked();
        if (a == MotionEvent.ACTION_DOWN) {
            v.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP);
            if (v.getTag() != null) showBubble(v,(String) v.getTag());
        } else if (a == MotionEvent.ACTION_UP || a == MotionEvent.ACTION_CANCEL) bubble.setVisibility(View.GONE);
        return false;
    };
    private final View.OnTouchListener hold = (v,e) -> {
        int a = e.getActionMasked();
        if (a == MotionEvent.ACTION_DOWN) {
            v.setPressed(true);
            v.performHapticFeedback(HapticFeedbackConstants.KEYBOARD_TAP);
            deleting = true;
            erase();
            board.postDelayed(repeat,450);
        } else if (a == MotionEvent.ACTION_UP || a == MotionEvent.ACTION_CANCEL) {
            v.setPressed(false);
            stopDelete();
        }
        return true;
    };

    @Override public boolean onEvaluateFullscreenMode() { return false; }
    @Override public View onCreateInputView() {
        root = new FrameLayout(this);
        board = new LinearLayout(this);
        board.setOrientation(LinearLayout.VERTICAL);
        board.setPadding(dp(this,3),dp(this,4),dp(this,3),dp(this,6));
        root.addView(board,new FrameLayout.LayoutParams(-1,-2));
        bubble = label(this,"",28,INK);
        bubble.setVisibility(View.GONE);
        bubble.setElevation(dp(this,6));
        root.addView(bubble,new FrameLayout.LayoutParams(0,0));
        render();
        return root;
    }
    @Override public void onStartInput(EditorInfo info, boolean restarting) {
        super.onStartInput(info,restarting);
        // A restart keeps the same field: close the word there and keep Shift and the page.
        if (restarting) engine.finish(getCurrentInputConnection());
        else {
            engine.reset();
            shift = caps = autoCap = declined = false;
            lastShift = 0;
            int kind = info == null ? 0 : info.inputType & InputType.TYPE_MASK_CLASS;
            page = kind == InputType.TYPE_CLASS_NUMBER || kind == InputType.TYPE_CLASS_PHONE
                    || kind == InputType.TYPE_CLASS_DATETIME ? 1 : 0;
        }
        if (board != null) render();
    }
    @Override public void onStartInputView(EditorInfo info, boolean restarting) {
        super.onStartInputView(info,restarting);
        refresh();
    }
    @Override public void onFinishInputView(boolean finishing) {
        stopDelete();
        engine.finish(getCurrentInputConnection());
        super.onFinishInputView(finishing);
    }
    @Override public void onFinishInput() {
        engine.reset();
        super.onFinishInput();
    }
    @Override public void onUpdateSelection(int os,int oe,int ns,int ne,int cs,int ce) {
        super.onUpdateSelection(os,oe,ns,ne,cs,ce);
        engine.selection(getCurrentInputConnection(),ns,ne,cs,ce);
        refresh();
    }
    /** Follows the field's capitalisation (only Shift that it set itself) and shows what Space will commit. */
    private void refresh() {
        if (board == null || deleting) return;
        InputConnection ic = getCurrentInputConnection();
        EditorInfo info = getCurrentInputEditorInfo();
        if (!caps && page == 0 && ic != null && info != null) {
            boolean asked = ic.getCursorCapsMode(info.inputType) != 0;
            if (!asked) declined = false;
            boolean on = asked && !declined;
            if (on != shift && (on || autoCap)) { shift = autoCap = on; render(); return; }
        }
        updateSpace();
    }
    private void updateSpace() {
        if (space == null) return;
        String next = engine.preview();
        space.setText(next.isEmpty() ? "AlifboX" : "→ " + next);
        space.setTextColor(next.isEmpty() ? muted : uz);
    }
    private void palette() {
        boolean dark = (getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK)
                == Configuration.UI_MODE_NIGHT_YES;
        back = dark ? 0xff131b19 : 0xffdbe5e1;
        face = dark ? 0xff2c3734 : WHITE;
        fn = dark ? 0xff3d4a46 : 0xffbccdc8;
        ink = dark ? 0xffe8f0ed : INK;
        muted = dark ? 0xff9fb3ad : 0xff5a756e;
        uz = dark ? 0xff86d9c3 : GREEN;
        accent = dark ? 0xff1d7a67 : GREEN;
        shade = dark ? 0x80000000 : 0x330b2b25;
    }
    private LinearLayout row(int h) {
        LinearLayout r = new LinearLayout(this);
        board.addView(r,new LinearLayout.LayoutParams(-1,dp(this,h)));
        return r;
    }
    private TextView key(LinearLayout row,String s,float weight,int color,int size,Runnable action) {
        TextView v = label(this,s,size,color == accent ? WHITE : color == LIME ? INK : ink);
        background(v,color,8,shade);
        v.setOnClickListener(view -> action.run());
        v.setOnTouchListener(press);
        v.setFocusable(true);
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(0,-1,weight);
        int gap = dp(this,2);
        p.setMargins(gap,gap,gap,gap);
        row.addView(v,p);
        return v;
    }
    private void icon(TextView v,int id,int color) {
        Drawable d = getDrawable(id).mutate();
        d.setTint(color);
        v.setSingleLine(false); // a single-line centred TextView scrolls far right, off its foreground
        v.setForeground(d);
        v.setForegroundGravity(Gravity.CENTER);
    }
    private void showBubble(View key,String s) {
        int[] at = new int[2], base = new int[2];
        key.getLocationInWindow(at);
        root.getLocationInWindow(base);
        int w = key.getWidth() + dp(this,10), h = key.getHeight();
        FrameLayout.LayoutParams p = (FrameLayout.LayoutParams) bubble.getLayoutParams();
        p.width = w;
        p.height = h;
        p.leftMargin = Math.max(0,Math.min(root.getWidth() - w,at[0] - base[0] - dp(this,5)));
        p.topMargin = Math.max(0,at[1] - base[1] - h - dp(this,6));
        bubble.setLayoutParams(p);
        bubble.setText(s);
        bubble.setVisibility(View.VISIBLE);
    }
    private void type(String s) {
        engine.type(getCurrentInputConnection(),s,auto && Engine.ordinary(getCurrentInputEditorInfo()));
        if (shift && !caps) { shift = autoCap = false; render(); }
        else updateSpace();
    }
    private void changeShift() {
        if (page != 0) { page = 3-page; render(); return; }
        long now = SystemClock.uptimeMillis();
        caps = !caps && shift && now-lastShift < 420;
        shift = caps || !shift;
        declined = !shift;
        autoCap = false;
        lastShift = now;
        render();
    }
    private void erase() {
        if (!engine.backspace(getCurrentInputConnection())) sendDownUpKeyEvents(KeyEvent.KEYCODE_DEL);
        updateSpace();
    }
    private void stopDelete() {
        if (board != null) board.removeCallbacks(repeat);
        if (deleting) { deleting = false; refresh(); }
    }
    private void enter() {
        engine.accept(getCurrentInputConnection());
        if (!sendDefaultEditorAction(true)) sendDownUpKeyEvents(KeyEvent.KEYCODE_ENTER);
    }
    /** The field's own Enter action, or "" for a plain line break. */
    private String action() {
        EditorInfo info = getCurrentInputEditorInfo();
        if (info == null || (info.imeOptions & EditorInfo.IME_FLAG_NO_ENTER_ACTION) != 0) return "";
        switch (info.imeOptions & EditorInfo.IME_MASK_ACTION) {
            case EditorInfo.IME_ACTION_SEARCH: return "Izlash";
            case EditorInfo.IME_ACTION_SEND: return "Yubor";
            case EditorInfo.IME_ACTION_GO: return "O‘tish";
            case EditorInfo.IME_ACTION_NEXT: return "Keyingi";
            case EditorInfo.IME_ACTION_DONE: return "Tayyor";
            default: return "";
        }
    }
    private void render() {
        palette();
        board.removeAllViews();
        board.setBackgroundColor(back);
        GradientDrawable card = new GradientDrawable();
        card.setColor(face);
        card.setCornerRadius(dp(this,10));
        card.setStroke(dp(this,1),fn);
        bubble.setBackground(card);
        bubble.setTextColor(ink);
        int height = Math.min(56,Math.max(33,getResources().getConfiguration().screenHeightDp / 11));
        boolean safe = Engine.ordinary(getCurrentInputEditorInfo());
        LinearLayout top = row(height < 44 ? 34 : 41);
        TextView toggle = key(top,safe && auto ? "o‘ → ö" : "o‘ → o‘",2.3f,
                safe && auto ? accent : fn,14,() -> {
            engine.finish(getCurrentInputConnection());
            auto = !auto;
            render();
        });
        toggle.setEnabled(safe);
        toggle.setAlpha(safe ? 1 : 0.6f);
        toggle.setContentDescription(!safe ? "Oddiy kiritish" : auto ? "Avto yoqilgan" : "Avto o‘chiq");
        for (String s : new String[]{"o‘","g‘","sh","ch","’"}) {
            String literal = shift ? s.toUpperCase(Locale.ROOT) : s;
            TextView v = key(top,literal,1,face,16,() -> type(literal));
            v.setTextColor(uz);
            v.setTag(literal);
        }
        for (int i=0;i<3;i++) {
            LinearLayout line = row(height);
            if (i==1) {
                int pad = getResources().getDisplayMetrics().widthPixels/20;
                line.setPadding(pad,0,pad,0);
            }
            if (i==2) {
                TextView s = key(line,page==0 ? "" : page==1 ? "=<" : "123",1.5f,shift ? LIME : fn,19,this::changeShift);
                if (page==0) icon(s,caps ? R.drawable.caps : shift ? R.drawable.shift_on : R.drawable.shift,shift ? INK : ink);
                s.setContentDescription(page==0 ? caps ? "Katta harflar qulfi" : "Shift" : "Belgilar");
            }
            for (char c : PAGES[page][i].toCharArray()) {
                String s = String.valueOf(shift && page==0 ? Character.toUpperCase(c) : c);
                key(line,s,1,face,19,() -> type(s)).setTag(s);
            }
            if (i==2) {
                TextView del = key(line,"",1.5f,fn,21,this::erase);
                icon(del,R.drawable.backspace,ink);
                del.setContentDescription("O‘chirish");
                del.setOnTouchListener(hold);
            }
        }
        LinearLayout bottom = row(height);
        key(bottom,page==0 ? "?123" : "ABC",1.5f,fn,14,() -> {page = page==0 ? 1 : 0; render();});
        TextView globe = key(bottom,"",1,fn,19,() -> {
            engine.finish(getCurrentInputConnection());
            getSystemService(InputMethodManager.class).showInputMethodPicker();
        });
        icon(globe,R.drawable.globe,ink);
        globe.setContentDescription("Klaviatura tanlash");
        key(bottom,",",1,face,20,() -> type(",")).setTag(",");
        space = key(bottom,"",4,face,14,() -> type(" "));
        space.setEllipsize(TextUtils.TruncateAt.END);
        space.setContentDescription("Bo‘sh joy");
        key(bottom,".",1,face,20,() -> type(".")).setTag(".");
        String action = action();
        TextView enter = key(bottom,action,1.5f,accent,12,this::enter);
        if (action.isEmpty()) icon(enter,R.drawable.enter,WHITE);
        enter.setContentDescription(action.isEmpty() ? "Enter" : action);
        updateSpace();
    }
}
