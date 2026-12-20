package com.chipop.kiemvongoffline;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.graphics.Color;
import android.os.Build;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.FrameLayout;
import android.widget.Toast;
import java.io.*;
import java.security.MessageDigest;
import java.util.Locale;

/** Test-only corner control. Copies only explicitly whitelisted diagnostic fields. */
public final class TestLogOverlay {
    private static final String TAG = "HKGH_R4_COPY_LOG";
    private TestLogOverlay() {}
    private static int dp(Activity a, int v) {
        return Math.round(v*a.getResources().getDisplayMetrics().density);
    }
    private static String hash(InputStream in) throws Exception {
        try (InputStream src=in) {
            MessageDigest d=MessageDigest.getInstance("SHA-256");
            byte[] buf=new byte[32768];
            for(int n;(n=src.read(buf))!=-1;) d.update(buf,0,n);
            StringBuilder s=new StringBuilder();
            for(byte b:d.digest()) s.append(String.format(Locale.ROOT,"%02x",b&255));
            return s.toString();
        }
    }
    private static String fileHash(File f) {
        if(!f.isFile()) return "MISSING";
        try { return hash(new FileInputStream(f)); }
        catch(Exception e) { return "READ_ERROR"; }
    }
    private static void tail(StringBuilder out, File f, String pattern, String label) {
        out.append(label).append(":\n");
        if(!f.isFile()) {out.append("NO_EVENTS\n"); return;}
        int count=0;
        try(RandomAccessFile r=new RandomAccessFile(f,"r")) {
            long start=Math.max(0,r.length()-65536);
            r.seek(start);
            if(start>0) r.readLine();
            for(String line;(line=r.readLine())!=null;) {
                if(line.length()<=200 && line.matches(pattern)) {
                    out.append(line).append('\n'); count++;
                }
            }
        } catch(IOException e) {out.append("READ_ERROR\n");}
        if(count==0) out.append("NO_VALID_EVENTS\n");
    }
    private static String report(Activity a) {
        StringBuilder s=new StringBuilder("HKGH R6 TEST DIAGNOSTICS\n");
        s.append("Android SDK=").append(Build.VERSION.SDK_INT).append('\n');
        File root=a.getFilesDir(), py=new File(root,"kvgh_py_env");
        File chain=new File(root,"kvgh_chain");
        try {s.append("APK_PY_ZIP_SHA256=").append(hash(a.getAssets().open("kvgh_py_env.zip"))).append('\n');}
        catch(Exception e){s.append("APK_PY_ZIP_SHA256=READ_ERROR\n");}
        s.append("INSTALLED_DATABASE_SHA256=").append(fileHash(new File(py,"Server/database.py"))).append('\n');
        s.append("INSTALLED_BOOT_SHA256=").append(fileHash(new File(py,"Server/mobile_server_boot.py"))).append('\n');
        s.append("PY_BOOT_FAILED=").append(new File(py,"python_boot_failed.flag").isFile()?1:0).append('\n');
        s.append("PROTECTED_RUNTIME_SCRIPT_PRESENT=").append(new File(root,"kvgh_runtime/script.bdd").isFile()?1:0).append('\n');
        tail(s,new File(py,"hkgh_r4_events.log"),"BOOT profile=(offline|other) public=[01] mobile=1 dev=[01]|DB_LOADED revision=(R4|stock)|CREATE_RESULT applied=[01] money=[0-9]{1,12} gold=[0-9]{1,12} gold_bind=[0-9]{1,12} khi_van=[0-9]{1,12}","PY_EVENTS");
        tail(s,new File(chain,"hkgh_r4_data.log"),"BEGIN|BASE_OK|AUDIO_OK|DELTA_REQUIRED|DELTA_OK|STAGE_OK|COMMIT_OK|ERROR_(IOException|SecurityException|RuntimeException)","DATA_EVENTS");
        s.append("MOD01=protected_UI_not_replaced\n");
        return s.toString();
    }
    public static void install(final Activity a) {
        try {
            if(a.getWindow().getDecorView().findViewWithTag(TAG)!=null) return;
            final Button b=new Button(a);
            b.setTag(TAG); b.setText("Copy log"); b.setTextSize(10);
            b.setAllCaps(false); b.setTextColor(Color.WHITE); b.setBackgroundColor(0xAA282828);
            b.setMinimumWidth(0); b.setMinimumHeight(0); b.setPadding(dp(a,5),0,dp(a,5),0);
            b.setFocusable(false);
            FrameLayout.LayoutParams lp=new FrameLayout.LayoutParams(dp(a,68),dp(a,25),Gravity.TOP|Gravity.LEFT);
            lp.leftMargin=dp(a,4); lp.topMargin=dp(a,21);
            b.setOnClickListener(new View.OnClickListener(){
                public void onClick(View v) {
                    b.setEnabled(false);
                    new Thread(new Runnable(){public void run(){
                        final String log=report(a);
                        a.runOnUiThread(new Runnable(){public void run(){
                            try {
                                ClipboardManager c=(ClipboardManager)a.getSystemService(Context.CLIPBOARD_SERVICE);
                                if(c!=null) {
                                    c.setPrimaryClip(ClipData.newPlainText("HKGH test log",log));
                                    Toast.makeText(a,"Đã sao chép log kiểm thử",Toast.LENGTH_SHORT).show();
                                }
                            } finally {b.setEnabled(true);}
                        }});
                    }},"hkgh-test-log").start();
                }
            });
            a.addContentView(b,lp);
        } catch(RuntimeException ignored) { /* Diagnostics must not block gameplay. */ }
    }
}
