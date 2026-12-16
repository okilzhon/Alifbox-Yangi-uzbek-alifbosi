package uz.alifbox.ime;
import android.content.Context;
import android.graphics.Typeface;
import android.graphics.drawable.*;
import android.content.res.ColorStateList;
import android.view.Gravity;
import android.view.View;
import android.widget.TextView;

final class Ui {
    static final int GREEN=0xff11594d, INK=0xff132d29, MINT=0xffbdcfca, WHITE=0xffffffff;
    static int dp(Context c, int n) { return Math.round(c.getResources().getDisplayMetrics().density*n); }
    static void background(TextView v, int color, int radius) { background(v,color,radius,0); }
    /** shade draws a 1 dp keycap edge under the face; 0 leaves it flat. */
    static void background(View v, int color, int radius, int shade) {
        GradientDrawable under = new GradientDrawable(), face = new GradientDrawable();
        under.setColor(shade);
        under.setCornerRadius(dp(v.getContext(),radius));
        face.setColor(color);
        face.setCornerRadius(dp(v.getContext(),radius));
        LayerDrawable bg = new LayerDrawable(new Drawable[]{under,face});
        bg.setLayerInset(1,0,0,0,shade == 0 ? 0 : dp(v.getContext(),1));
        v.setBackground(new RippleDrawable(ColorStateList.valueOf(0x38008770),bg,null));
    }
    static TextView label(Context c, String s, int size, int color) {
        TextView v = new TextView(c);
        v.setText(s);
        v.setGravity(Gravity.CENTER);
        v.setTextSize(size);
        v.setTextColor(color);
        v.setSingleLine();
        v.setTypeface(Typeface.create("sans-serif-medium",Typeface.NORMAL));
        return v;
    }
}
