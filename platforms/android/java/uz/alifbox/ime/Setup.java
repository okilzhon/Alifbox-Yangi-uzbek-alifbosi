package uz.alifbox.ime;
import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.provider.Settings;
import android.text.InputType;
import android.view.*;
import android.view.inputmethod.InputMethodInfo;
import android.view.inputmethod.InputMethodManager;
import android.widget.*;
import static uz.alifbox.ime.Ui.*;

public final class Setup extends Activity {
    private LinearLayout panel;
    private TextView enable, choose;
    private TextView line(String s,int size,int color,int h,int gap) {
        TextView v = label(this,s,size,color);
        v.setGravity(Gravity.START | Gravity.CENTER_VERTICAL);
        LinearLayout.LayoutParams p = new LinearLayout.LayoutParams(-1,dp(this,h));
        p.topMargin = dp(this,gap);
        panel.addView(v,p);
        return v;
    }
    @Override protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        ScrollView scroll = new ScrollView(this);
        scroll.setBackgroundColor(0xfff2f7f4);
        scroll.setFitsSystemWindows(true);
        panel = new LinearLayout(this);
        panel.setOrientation(LinearLayout.VERTICAL);
        int pad=dp(this,22);
        panel.setPadding(pad,pad,pad,pad);
        scroll.addView(panel);
        setContentView(scroll);
        TextView title = line("AlifboX",30,GREEN,46,0);
        title.setCompoundDrawablesWithIntrinsicBounds(getApplicationInfo().icon,0,0,0);
        title.setCompoundDrawablePadding(dp(this,12));
        line("O‘zbekcha  /  1995 → 2026",16,INK,30,6);
        enable=line("",16,WHITE,50,18);
        enable.setGravity(Gravity.CENTER);
        enable.setOnClickListener(v -> startActivity(new Intent(Settings.ACTION_INPUT_METHOD_SETTINGS)));
        choose=line("",16,GREEN,50,10);
        choose.setGravity(Gravity.CENTER);
        choose.setOnClickListener(v -> getSystemService(InputMethodManager.class).showInputMethodPicker());
        line("Sinab ko‘ring",21,INK,36,20);
        TextView tip=line("choy yozing va bo‘sh joyni bosing.",15,0xff40685e,28,0);
        tip.setSingleLine(false);
        EditText editor=new EditText(this);
        editor.setInputType(InputType.TYPE_CLASS_TEXT | InputType.TYPE_TEXT_FLAG_MULTI_LINE);
        editor.setHint("choy  →  çoy");
        editor.setTextColor(INK);
        editor.setHintTextColor(0xff59796f);
        editor.setGravity(Gravity.TOP | Gravity.START);
        editor.setPadding(pad,pad,pad,pad);
        editor.setSaveEnabled(false);
        editor.setContentDescription("Sinov maydoni");
        background(editor,WHITE,16);
        panel.addView(editor,new LinearLayout.LayoutParams(-1,dp(this,106)));
        line("Oflayn ishlaydi  ·  Matn saqlanmaydi",13,GREEN,36,8);
        status();
    }
    @Override protected void onResume() { super.onResume(); status(); }
    @Override public void onWindowFocusChanged(boolean focus) { super.onWindowFocusChanged(focus); if (focus) status(); }
    /** The next unfinished step is the filled button; finished steps say so. */
    private void status() {
        boolean on = false;
        for (InputMethodInfo i : getSystemService(InputMethodManager.class).getEnabledInputMethodList())
            on |= i.getPackageName().equals(getPackageName());
        String id = Settings.Secure.getString(getContentResolver(),Settings.Secure.DEFAULT_INPUT_METHOD);
        boolean chosen = id != null && id.startsWith(getPackageName() + "/");
        step(enable,on ? "1    Klaviatura yoqilgan" : "1    Klaviaturani yoqish",!on);
        step(choose,chosen ? "2    AlifboX tanlangan" : "2    AlifboX’ni tanlash",on && !chosen);
    }
    private void step(TextView v,String s,boolean next) {
        v.setText(s);
        v.setTextColor(next ? WHITE : GREEN);
        background(v,next ? GREEN : 0xffd5eadf,14);
    }
}
