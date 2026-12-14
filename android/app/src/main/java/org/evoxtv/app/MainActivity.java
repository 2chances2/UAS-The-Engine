package org.evoxtv.app;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.view.ViewGroup;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;
import org.json.JSONArray;
import org.json.JSONObject;
import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;

public final class MainActivity extends Activity {
    private final int bg=Color.rgb(11,16,32), card=Color.rgb(23,33,58), ink=Color.rgb(237,243,255),
            muted=Color.rgb(165,181,212), blue=Color.rgb(88,170,255);
    private LinearLayout body;
    private ScrollView scroll;
    private JSONObject snapshot;
    private String page="Home";

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        try (InputStream in=getAssets().open("research-summary.json"); ByteArrayOutputStream bytes=new ByteArrayOutputStream()) {
            byte[] block=new byte[4096]; int n;
            while((n=in.read(block))!=-1) {
                if(bytes.size()+n>512*1024) throw new IllegalStateException("Asset too large");
                bytes.write(block,0,n);
            }
            snapshot=new JSONObject(new String(bytes.toByteArray(),StandardCharsets.UTF_8));
        } catch(Exception e) { snapshot=new JSONObject(); }
        LinearLayout root=new LinearLayout(this);
        root.setOrientation(LinearLayout.HORIZONTAL);
        root.setPadding(dp(28),dp(22),dp(28),dp(22));
        root.setBackgroundColor(bg);
        ScrollView navScroll=new ScrollView(this);
        LinearLayout nav=new LinearLayout(this);
        nav.setOrientation(LinearLayout.VERTICAL);
        nav.addView(label("EvoXTV",27,blue,true));
        nav.addView(label(BuildConfig.FULL?"UAS TV Full":"UAS TV Light",14,muted,false));
        String[] pages=BuildConfig.FULL?
            new String[]{"Home","Device","Capabilities","Packages","Resources","Manufacturers","Updates","Privacy"}:
            new String[]{"Home","Device","Packages","Updates","Privacy"};
        Button first=null;
        for(String p:pages) {
            Button btn=button(p,()->show(p)); nav.addView(btn);
            if(first==null) first=btn;
        }
        navScroll.addView(nav);
        root.addView(navScroll,new LinearLayout.LayoutParams(dp(215),-1));
        scroll=new ScrollView(this);
        scroll.setFillViewport(true);
        body=new LinearLayout(this);
        body.setOrientation(LinearLayout.VERTICAL);
        body.setPadding(dp(24),0,0,0);
        scroll.addView(body);
        root.addView(scroll,new LinearLayout.LayoutParams(0,-1,1f));
        setContentView(root);
        show("Home"); if(first!=null) first.requestFocus();
    }
    private int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
    private TextView label(String s,int size,int color,boolean bold){
        TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);
        if(bold)t.setTypeface(Typeface.DEFAULT,Typeface.BOLD); t.setPadding(0,dp(5),0,dp(7));return t;
    }
    private GradientDrawable shape(int color, boolean focused){
        GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(dp(8));
        d.setStroke(dp(focused?3:1),focused?blue:Color.rgb(52,67,96));return d;
    }
    private Button button(String title,Runnable action){
        Button b=new Button(this);b.setText(title);b.setAllCaps(false);b.setTextColor(ink);
        b.setFocusable(true);b.setMinHeight(dp(48));
        StateListDrawable states=new StateListDrawable();
        states.addState(new int[]{android.R.attr.state_focused},shape(Color.rgb(37,57,91),true));
        states.addState(new int[]{},shape(card,false));b.setBackground(states);
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.bottomMargin=dp(7);b.setLayoutParams(lp);
        b.setOnClickListener(v->action.run());return b;
    }
    private void item(String title,String detail){
        LinearLayout row=new LinearLayout(this);row.setOrientation(LinearLayout.VERTICAL);
        row.setPadding(dp(14),dp(7),dp(14),dp(7));row.setBackground(shape(card,false));
        row.addView(label(title,18,ink,true));row.addView(label(detail,15,muted,false));
        LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.bottomMargin=dp(8);
        body.addView(row,lp);
    }
    private JSONObject obj(String key){JSONObject o=snapshot.optJSONObject(key);return o==null?new JSONObject():o;}
    private JSONArray arr(String key){JSONArray a=snapshot.optJSONArray(key);return a==null?new JSONArray():a;}
    private void show(String selected){
        page=selected;body.removeAllViews();scroll.scrollTo(0,0);
        body.addView(label(selected,30,ink,true));
        switch(selected){
            case "Home":
                item("EvoXTV • "+BuildConfig.VERSION_NAME,"Experimental native app. No firmware changes, external AI or automated installation.");
                JSONObject summary=obj("summary");
                item("Research catalog",summary.optString("catalog_ids","Unknown")+" catalog IDs; "+summary.optString("stable_supported_devices","Unknown")+" stable qualified devices. Historical snapshot only.");
                item("Engineering mission","Preserve native applications, vendor security, DRM, display and audio functionality.");
                break;
            case "Device":
                PackageManager pm=getPackageManager();
                item("Android","Version "+Build.VERSION.RELEASE+" • API "+Build.VERSION.SDK_INT);
                item("Application ABI",Arrays.toString(Build.SUPPORTED_ABIS));
                item("TV interface",pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK)?"Declared":"Not declared");
                item("USB host",pm.hasSystemFeature(PackageManager.FEATURE_USB_HOST)?"Declared; operation not tested":"Not declared");
                item("Picture-in-picture",pm.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)?"Declared; operation not tested":"Not declared");
                item("Hardware identity","Exact PCB, SoC, panel, firmware and kernel qualification are separate evidence gates. This app does not probe unique IDs.");
                break;
            case "Capabilities":
                if(BuildConfig.FULL) showRecords("capabilities");break;
            case "Resources":
                if(BuildConfig.FULL) showRecords("resources");break;
            case "Manufacturers":
                if(BuildConfig.FULL){
                    JSONObject m=obj("manufacturer_summary");
                    item("Historical outreach",m.optString("contacted","Unknown")+" organizations • "+m.optString("sent","Unknown")+" sent • "+m.optString("replies","Unknown")+" observed replies");
                    item("Snapshot",m.optString("snapshot","Unknown")+" — no live mailbox access.");
                }break;
            case "Packages":
                JSONArray apps=arr("optional_apps");
                for(int i=0;i<apps.length();i++){
                    JSONObject a=apps.optJSONObject(i);if(a==null)continue;
                    final String pkg=a.optString("package");String name=a.optString("name");
                    Intent launch=getPackageManager().getLeanbackLaunchIntentForPackage(pkg);
                    if(launch==null) launch=getPackageManager().getLaunchIntentForPackage(pkg);
                    final Intent target=launch;
                    item(name,a.optString("role")+" • "+(target!=null?"Launchable":"Not visible or not launchable"));
                    if(target!=null)body.addView(button("Open "+name,()->{
                        try{startActivity(target);}catch(Exception ex){Toast.makeText(this,"Unable to open app",Toast.LENGTH_SHORT).show();}
                    }));
                }
                item("Package policy","Only the four explicitly declared external packages are queried. No APKs bundled, downloaded, installed, removed or configured.");
                break;
            case "Updates":
                JSONArray updates=arr("updates");
                for(int i=0;i<updates.length();i++){
                    JSONObject a=updates.optJSONObject(i);if(a!=null)item(a.optString("name"),a.optBoolean("published")?a.optString("version","Unknown"):"No published release in bundled snapshot");
                }
                item("Update policy","Offline metadata only. Signed update verification and user-approved installation are future work.");
                break;
            case "Privacy":
                item("Local by design","No Internet permission, analytics, advertising ID, device serial, MAC address, IP collection, raw logs, account access, backup or export.");
                item("Scope","App uses Android's documented public APIs and narrowly scoped package visibility. No shell execution or privileged commands.");
                break;
            default: item("Unavailable","Unknown page");
        }
    }
    private void showRecords(String key){
        JSONArray a=arr(key);
        for(int i=0;i<a.length();i++){JSONObject o=a.optJSONObject(i);if(o!=null)item(o.optString("title"),o.optString("status").replace('_',' '));}
        if(a.length()==0)item("Unavailable","No bundled research records.");
    }
    @Override public void onBackPressed(){if(!"Home".equals(page))show("Home");else super.onBackPressed();}
}
