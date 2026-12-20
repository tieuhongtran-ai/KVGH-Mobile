package com.chipop.kiemvongoffline;

import android.app.Activity;
import android.content.ClipData;
import android.content.ClipboardManager;
import android.content.Context;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.view.Gravity;
import android.view.MotionEvent;
import android.view.View;
import android.widget.FrameLayout;
import android.widget.LinearLayout;
import android.widget.TextView;
import android.widget.Button;

/** In-app UI only, no system overlay permission. Requires an authorized offline
 * resource service. Does not alter the game, its saves, entitlements or updates. */
public final class ResourceMenuOverlay {
    public enum Currency {
        COPPER("Tiền đồng",100_000_000L,"/gm money 100000000"),
        GOLD_BOUND("Vàng khóa",100_000_000L,"/gm bindgold 100000000"),
        FORTUNE("Khí vận",1_000L,"/gm khivan 1000");
        final String label, command;
        final long amount;
        Currency(String label,long amount,String command) {
            this.label=label; this.amount=amount; this.command=command;
        }
        String caption(){return label+(this==FORTUNE?" +1.000/ngày":" +100 triệu");}
    }
    public interface OfflineResourceService {
        boolean available();
        /** Implement using the supported local game API, not direct live save
         * mutation. Confirm local-only mode, target character and valid caps;
         * never change paid privileges, LAN or online balances. */
        String grant(Currency[] currencies, long amount) throws Exception;
    }
    private static final String TAG = "HKGH_RESOURCE_MENU";
    private final Activity activity;
    private final OfflineResourceService service;
    private final FrameLayout root;
    private final TextView bubble, status;
    private final LinearLayout panel;
    private final Button[] grants = new Button[Currency.values().length];
    private boolean busy = false;
    private ResourceMenuOverlay(Activity a, OfflineResourceService backend) {
        activity = a; service = backend;
        root = (FrameLayout)a.findViewById(android.R.id.content);
        bubble = new TextView(a);
        bubble.setTag(TAG); bubble.setText("V"); bubble.setTextSize(17);
        bubble.setTypeface(Typeface.DEFAULT, Typeface.BOLD); bubble.setTextColor(0xFFFFE6AD);
        bubble.setGravity(Gravity.CENTER); bubble.setBackground(shape(0xE6313B2D,0xFFBDA465,19));
        bubble.setContentDescription("Mở menu tài nguyên offline");
        FrameLayout.LayoutParams bp = new FrameLayout.LayoutParams(dp(38),dp(38),Gravity.TOP|Gravity.RIGHT);
        bp.topMargin=dp(24); bp.rightMargin=dp(10);
        root.addView(bubble,bp);
        panel = new LinearLayout(a); panel.setOrientation(LinearLayout.VERTICAL);
        panel.setPadding(dp(12),dp(8),dp(12),dp(10));
        panel.setBackground(shape(0xF51D2820,0xFFBDA465,12));
        FrameLayout.LayoutParams pp = new FrameLayout.LayoutParams(dp(250),FrameLayout.LayoutParams.WRAP_CONTENT,Gravity.TOP|Gravity.RIGHT);
        pp.topMargin=dp(68); pp.rightMargin=dp(10); root.addView(panel,pp);
        panel.addOnLayoutChangeListener((v,l,t,right,bottom,ol,ot,oright,obottom)->positionPanel());
        root.addOnLayoutChangeListener((v,l,t,right,bottom,ol,ot,oright,obottom)->{
            if (right-l != oright-ol || bottom-t != obottom-ot) {
                clampBubble(); positionPanel();
            }
        });
        TextView title=label("HIỆP KHÁCH • MOD",16); title.setTypeface(Typeface.DEFAULT,Typeface.BOLD);
        panel.addView(title);
        status=label("",11); panel.addView(status);
        Currency[] c=Currency.values();
        for (int i=0;i<c.length;i++) {
            final Currency currency=c[i];
            grants[i]=button(currency.caption(),()->grantOrCopy(currency));
        }
        button("Thu gọn / Ẩn menu",()->setOpen(false));
        TextView credit=label("Mod by Lưu Vũ",11); credit.setGravity(Gravity.CENTER);panel.addView(credit);
        setOpen(false);
        bubble.setOnClickListener(v->setOpen(panel.getVisibility()!=View.VISIBLE));
        bubble.setOnTouchListener(new View.OnTouchListener(){
            float x,y,downX,downY; boolean moved;
            public boolean onTouch(View v, MotionEvent e) {
                switch(e.getActionMasked()){
                    case MotionEvent.ACTION_DOWN:
                        x=e.getRawX();y=e.getRawY();downX=v.getX();downY=v.getY();moved=false;return true;
                    case MotionEvent.ACTION_MOVE:
                        float dx=e.getRawX()-x,dy=e.getRawY()-y;
                        if(Math.abs(dx)+Math.abs(dy)>dp(6)) moved=true;
                        if(moved){
                            v.setX(downX+dx);
                            v.setY(downY+dy);
                            clampBubble();
                            setOpen(false);
                        }
                        return true;
                    case MotionEvent.ACTION_UP:
                        if(!moved)v.performClick();return true;
                    case MotionEvent.ACTION_CANCEL:return true;
                    default:return true;
                }
            }
        });
    }
    public static void install(Activity a, OfflineResourceService service) {
        a.runOnUiThread(()->{
            if(a.isFinishing() || a.findViewById(android.R.id.content)==null ||
               a.findViewById(android.R.id.content).findViewWithTag(TAG)!=null)return;
            new ResourceMenuOverlay(a,service);
        });
    }
    private int dp(int n){return Math.round(n*activity.getResources().getDisplayMetrics().density);}
    private GradientDrawable shape(int fill,int stroke,int radius){
        GradientDrawable d=new GradientDrawable();d.setColor(fill);d.setCornerRadius(dp(radius));d.setStroke(dp(1),stroke);return d;
    }
    private TextView label(String s,int size){
        TextView t=new TextView(activity);t.setText(s);t.setTextSize(size);t.setTextColor(0xFFFFE6AD);t.setPadding(0,dp(3),0,dp(3));return t;
    }
    private Button button(String s,Runnable action){
        Button b=new Button(activity);b.setText(s);b.setAllCaps(false);b.setTextSize(12);
        b.setTextColor(Color.WHITE);b.setBackground(shape(0xFF3C5036,0xFF807447,6));
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,dp(34));lp.topMargin=dp(5);
        panel.addView(b,lp);b.setOnClickListener(v->action.run());return b;
    }
    private boolean available(){try{return service!=null&&service.available();}catch(RuntimeException e){return false;}}
    private void refreshButtons(){
        boolean connected=available();
        for(Currency c:Currency.values()){
            Button b=grants[c.ordinal()];
            if(b!=null){
                b.setEnabled(!busy);
                b.setText((connected?"":"Copy: ")+c.caption());
            }
        }
        if(!busy)status.setText(connected?"Server quyết định quyền GM và hạn mức":"Sao chép lệnh GM, dán vào chat offline; cần quyền GM hợp lệ.");
    }
    private void setOpen(boolean open){
        panel.setVisibility(open?View.VISIBLE:View.GONE);
        if(open){refreshButtons();panel.post(()->positionPanel());}
    }
    private void clampBubble(){
        bubble.setX(Math.max(0,Math.min(root.getWidth()-bubble.getWidth(),bubble.getX())));
        bubble.setY(Math.max(0,Math.min(root.getHeight()-bubble.getHeight(),bubble.getY())));
    }
    private void positionPanel(){
        if(panel.getVisibility()!=View.VISIBLE||panel.getWidth()==0||panel.getHeight()==0)return;
        float x=bubble.getX()+bubble.getWidth()-panel.getWidth();
        float y=bubble.getY()+bubble.getHeight()+dp(6);
        if(y+panel.getHeight()>root.getHeight())y=bubble.getY()-panel.getHeight()-dp(6);
        panel.setX(Math.max(0,Math.min(root.getWidth()-panel.getWidth(),x)));
        panel.setY(Math.max(0,Math.min(root.getHeight()-panel.getHeight(),y)));
    }
    private void grantOrCopy(Currency currency){
        if(busy)return;
        if(!available()){
            // User submits the normal game chat command manually. No direct server
            // request, no balance edit, and no claim that resources were granted.
            ClipboardManager clipboard=(ClipboardManager)activity.getSystemService(Context.CLIPBOARD_SERVICE);
            if(clipboard==null){status.setText("Không thể sao chép lệnh");return;}
            clipboard.setPrimaryClip(ClipData.newPlainText("Lệnh GM",currency.command));
            setOpen(false);
            android.widget.Toast.makeText(activity,"Đã sao chép lệnh. Dán vào chat offline.",android.widget.Toast.LENGTH_SHORT).show();
            return;
        }
        busy=true;refreshButtons();status.setText("Đang xử lý…");
        new Thread(()->{
            String result;
            try{
                if(!available())throw new IllegalStateException("Offline service unavailable");
                result=service.grant(new Currency[]{currency},currency.amount);
                if(result==null||result.isEmpty())result="Dịch vụ chưa xác nhận kết quả";
            }catch(Exception e){result="Không thể cộng tài nguyên";}
            final String message=result;
            activity.runOnUiThread(()->{busy=false;refreshButtons();status.setText(message);});
        },"hkgh-offline-menu").start();
    }
}
