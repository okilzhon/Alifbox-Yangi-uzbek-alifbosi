package uz.alifbox.probe;
import android.app.Activity;
import android.os.Bundle;
import android.text.*;
import android.widget.*;
import static android.text.InputType.*;

// Standalone test client. No dependency on IME code.
public final class Probe extends Activity {
    private final EditText[] fields = new EditText[6];
    private final String[] expected = {"çoy şahar Ğişt choy choy ", "choy ", "1234", "choy ", "şahar çoy ", "çoy çoy✓"};
    @Override public void onCreate(Bundle b) {
        super.onCreate(b);
        LinearLayout panel = new LinearLayout(this);
        panel.setOrientation(LinearLayout.VERTICAL);
        int[] types = {TYPE_CLASS_TEXT, TYPE_CLASS_TEXT | TYPE_TEXT_VARIATION_PASSWORD,
            TYPE_CLASS_NUMBER | TYPE_NUMBER_VARIATION_PASSWORD, TYPE_CLASS_TEXT | TYPE_TEXT_VARIATION_EMAIL_ADDRESS, TYPE_CLASS_TEXT, TYPE_CLASS_TEXT};
        String[] labels = {"Text","Dummy password","Dummy PIN","Email","Slow text","Send"};
        TextView result = new TextView(this);
        for (int i=0;i<types.length;i++) {
            EditText e = fields[i] = new EditText(this);
            e.setInputType(types[i]);
            e.setHint(labels[i]);
            e.setSaveEnabled(false);
            panel.addView(e,new LinearLayout.LayoutParams(-1,160));
            // A slow app: its selection updates reach the keyboard after the next keys.
            if (i == 4) e.addTextChangedListener(new TextWatcher() {
                public void beforeTextChanged(CharSequence s,int a,int n,int k) {}
                public void onTextChanged(CharSequence s,int a,int n,int k) {}
                public void afterTextChanged(Editable s) { android.os.SystemClock.sleep(400); }
            });
            // A chat field: Send marks what it sent. A late conversion would land after the mark.
            if (i == 5) {
                e.setImeOptions(android.view.inputmethod.EditorInfo.IME_ACTION_SEND);
                e.setOnEditorActionListener((v,action,event) -> { v.setText(v.getText() + "✓"); return true; });
            }
            e.addTextChangedListener(new TextWatcher() {
                public void beforeTextChanged(CharSequence s,int a,int n,int k) {}
                public void onTextChanged(CharSequence s,int a,int n,int k) {}
                public void afterTextChanged(Editable s) {
                    String status = "";
                    for (int j=0;j<fields.length;j++) {
                        status += fields[j]!=null && expected[j].contentEquals(fields[j].getText()) ? "Y" : "N";
                    }
                    result.setText("Result " + status);
                }
            });
        }
        panel.addView(result);
        setContentView(panel);
    }
}
