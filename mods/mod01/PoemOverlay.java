package com.chipop.kiemvongoffline;

import android.app.Activity;
import android.app.AlertDialog;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.util.Log;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;

/** Independent cosmetic panel; never reads purchases, saves, or protected game bundles. */
public final class PoemOverlay {
    private PoemOverlay() {}
    private static int dp(Activity a, int value) {
        return Math.round(value * a.getResources().getDisplayMetrics().density);
    }
    private static TextView text(Activity a, String value, int size, int gravity) {
        TextView t = new TextView(a);
        t.setText(value);
        t.setTextSize(size);
        t.setGravity(gravity);
        t.setTextColor(Color.rgb(248,231,195));
        return t;
    }
    private static GradientDrawable bg(int color, int stroke, int radius) {
        GradientDrawable d = new GradientDrawable();
        d.setColor(color);
        d.setCornerRadius(radius);
        d.setStroke(1, stroke);
        return d;
    }
    public static void install(final Activity a) {
        try {
            Button button = new Button(a);
            button.setText("Thơ vui");
            button.setTextSize(11);
            button.setTextColor(Color.rgb(255,233,179));
            button.setAllCaps(false);
            button.setMinWidth(0);
            button.setMinHeight(0);
            button.setMinimumWidth(0);
            button.setMinimumHeight(0);
            button.setPadding(dp(a,8),0,dp(a,8),0);
            button.setFocusable(false);
            button.setBackground(bg(0xB04A3627,0xFFB99B64,dp(a,5)));
            FrameLayout.LayoutParams lp = new FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.WRAP_CONTENT, dp(a,30),
                Gravity.TOP | Gravity.CENTER_HORIZONTAL);
            lp.topMargin=dp(a,5);
            button.setOnClickListener(new View.OnClickListener() {
                @Override public void onClick(View v) {
                    try { show(a); } catch (RuntimeException e) {
                        Log.w("HKGH-MOD01","Unable to show independent poem",e);
                    }
                }
            });
            a.addContentView(button,lp);
            Log.i("HKGH-MOD01","Independent poem button installed");
        } catch (RuntimeException e) {
            Log.w("HKGH-MOD01","Poem UI unavailable; Unity remains unchanged",e);
        }
    }
    private static void show(Activity a) {
        if (a.isFinishing()) return;
        LinearLayout panel = new LinearLayout(a);
        panel.setOrientation(LinearLayout.VERTICAL);
        panel.setPadding(dp(a,20),dp(a,16),dp(a,20),dp(a,12));
        panel.setBackground(bg(Color.rgb(53,38,25),Color.rgb(183,145,83),dp(a,8)));
        TextView title=text(a,"HIỆP KHÁCH GIANG HỒ",19,Gravity.CENTER);
        title.setTypeface(null,Typeface.BOLD);
        panel.addView(title);
        TextView verse=text(a,"Thân là cao thủ khét gần xa,\nChưởng pháp tung ra sập cả nhà.\nVợ quát một câu: \"Ra rửa bát!\"\nCúi đầu vâng dạ, chẳng kêu ca.",18,Gravity.CENTER);
        verse.setPadding(0,dp(a,18),0,dp(a,12));
        panel.addView(verse,new LinearLayout.LayoutParams(-1,-2));
        TextView sign=text(a,"Mod by Lưu Vũ",14,Gravity.RIGHT);
        sign.setTypeface(null,Typeface.ITALIC);
        panel.addView(sign,new LinearLayout.LayoutParams(-1,-2));
        TextView wish=text(a,"Chúc mọi người chơi game vui vẻ!",13,Gravity.LEFT);
        wish.setPadding(0,dp(a,14),0,0);
        panel.addView(wish,new LinearLayout.LayoutParams(-1,-2));
        new AlertDialog.Builder(a).setView(panel).setPositiveButton("Đóng",null).show();
    }
}
