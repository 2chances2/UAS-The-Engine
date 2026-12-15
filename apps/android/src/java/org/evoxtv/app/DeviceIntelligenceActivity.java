package org.evoxtv.app;

import android.app.ActivityManager;
import android.content.*;
import android.content.pm.*;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.hardware.display.DisplayManager;
import android.net.Uri;
import android.os.*;
import android.provider.Settings;
import android.view.*;
import android.widget.*;
import java.util.*;
import java.util.concurrent.*;

public final class DeviceIntelligenceActivity extends FullscreenActivity {
    private final int ink=0xfff4f6ff,muted=0xffaab8d1,cyan=0xff45e3eb,green=0xff4ade80,amber=0xfffbbf24;
    private final ExecutorService executor=Executors.newSingleThreadExecutor();
    private LinearLayout result; private Button scan; private TextView status;
    private static final String[][] CATALOG={
        {"dev.koolest","Koolest","Launcher"},
        {"com.phlox.tvwebbrowser","TV Bro","TV web browser"},
        {"dev.vodik7.tvquickactions","tvQuickActions","Remote and shortcuts"},
        {"com.tvassist","TV Assist","Smart-home interface"},
        {"com.termux","Termux","Terminal"},
        {"com.termux.boot","Termux:Boot","Opt-in boot tasks"},
        {"moe.shizuku.privileged.api","Shizuku","User-authorized service"},
        {"org.videolan.vlc","VLC","Media player"},
        {"org.smarttube.beta","SmartTube","Video application"},
        {"org.xbmc.kodi","Kodi","Media library"},
        {"org.jellyfin.androidtv","Jellyfin","Media server client"},
        {"org.fdroid.fdroid","F-Droid","Open-source app catalog"},
        {"dev.imranr.obtainium","Obtainium","Upstream app updates"},
        {"com.google.android.apps.tv.dreamx","Google TV smart home","System smart-home panel"},
        {"com.google.android.apps.tv.launcherx","Google TV Home","System launcher and notifications"},
        {"com.lonelycatgames.Xplore","X-plore","File manager"},
        {"de.cyberdream.androidtv.notifications.google","Notifications for Android TV","Notification receiver"},
        {"github.daisukikaffuchino.rebootnya","RebootNya","Recovery utility"}};
    private static final class App {String pkg,name,role,version,state;boolean installed,enabled,launchable;App(String[] a){pkg=a[0];name=a[1];role=a[2];}}
    private static final class Reading {long total,avail,free;int thermal,cores,visible;String home,display,gles;boolean tv,usb,pip;final Map<String,App> apps=new LinkedHashMap<>();}
    private int dp(int x){return Math.round(x*getResources().getDisplayMetrics().density);}
    private TextView label(String s,int size,int color){TextView v=new TextView(this);v.setText(s);v.setTextSize(size);v.setTextColor(color);v.setPadding(0,dp(3),0,dp(4));return v;}
    private GradientDrawable bg(int c,int border){GradientDrawable g=new GradientDrawable();g.setColor(c);g.setCornerRadius(dp(12));g.setStroke(dp(2),border);return g;}
    private Button button(String text,Runnable r){Button b=new Button(this);b.setAllCaps(false);b.setText(text);b.setTextColor(ink);b.setTextSize(15);b.setMinHeight(dp(48));StateListDrawable d=new StateListDrawable();d.addState(new int[]{android.R.attr.state_focused},bg(0xff27435d,cyan));d.addState(new int[]{},bg(0xff19233a,0xff40506f));b.setBackground(d);b.setOnClickListener(v->r.run());LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.bottomMargin=dp(5);b.setLayoutParams(lp);return b;}
    private void open(Intent i){try{startActivity(i);}catch(Exception e){Toast.makeText(this,"No compatible activity",Toast.LENGTH_LONG).show();}}
    private void openApp(App a){Intent i=getPackageManager().getLeanbackLaunchIntentForPackage(a.pkg);if(i==null)i=getPackageManager().getLaunchIntentForPackage(a.pkg);if(i!=null)open(i);else appDetails(a);}
    private void appDetails(App a){open(new Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,Uri.parse("package:"+a.pkg)));}
    private void card(String title,String detail,int c){LinearLayout panel=new LinearLayout(this);panel.setOrientation(1);panel.setPadding(dp(12),dp(7),dp(12),dp(7));panel.setBackground(bg(0xff151e33,0xff34415a));TextView h=label(title,18,c);h.setTypeface(Typeface.DEFAULT,Typeface.BOLD);panel.addView(h);panel.addView(label(detail,15,muted));LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.bottomMargin=dp(8);result.addView(panel,lp);}
    private void heading(String s){TextView t=label(s,22,cyan);t.setTypeface(Typeface.DEFAULT,Typeface.BOLD);result.addView(t);}
    @Override public void onCreate(Bundle state){super.onCreate(state);LinearLayout root=new LinearLayout(this);root.setOrientation(1);root.setPadding(dp(18),dp(10),dp(18),dp(10));root.setBackgroundColor(0xff080b19);LinearLayout header=new LinearLayout(this);TextView title=label("Device intelligence",25,cyan);title.setTypeface(Typeface.DEFAULT,Typeface.BOLD);header.addView(title,new LinearLayout.LayoutParams(0,-2,1));Button back=button("Back",()->finish());header.addView(back,new LinearLayout.LayoutParams(dp(100),-2));root.addView(header);scan=button("Scan device now",()->scan());root.addView(scan);status=label("Waiting for live scan",14,muted);root.addView(status);ScrollView sc=new ScrollView(this);result=new LinearLayout(this);result.setOrientation(1);sc.addView(result);root.addView(sc,new LinearLayout.LayoutParams(-1,0,1));setContentView(root);scan.requestFocus();scan();}
    private void scan(){scan.setEnabled(false);status.setText("Reading Android hardware and visible packages…");executor.execute(()->{try{Reading r=read();runOnUiThread(()->{if(isDestroyed())return;render(r);scan.setEnabled(true);});}catch(Exception e){runOnUiThread(()->{if(isDestroyed())return;status.setText("Scan failed: "+e.getClass().getSimpleName());scan.setEnabled(true);});}});}
    private Reading read(){Reading r=new Reading();PackageManager p=getPackageManager();long[] m=Diagnostics.memory(this);r.total=m[0];r.avail=m[1];r.free=Diagnostics.freeMiB(this);r.thermal=Diagnostics.thermal(this);r.cores=Runtime.getRuntime().availableProcessors();r.tv=p.hasSystemFeature(PackageManager.FEATURE_LEANBACK);r.usb=p.hasSystemFeature(PackageManager.FEATURE_USB_HOST);r.pip=p.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE);ResolveInfo home=p.resolveActivity(new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME),PackageManager.MATCH_DEFAULT_ONLY);r.home=home==null||home.activityInfo==null?"Unresolved":home.activityInfo.packageName;Set<String> visible=new HashSet<>();for(ResolveInfo x:p.queryIntentActivities(new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LEANBACK_LAUNCHER),0))if(x.activityInfo!=null)visible.add(x.activityInfo.packageName);r.visible=visible.size();DisplayManager dm=getSystemService(DisplayManager.class);Display dis=dm==null?null:dm.getDisplay(Display.DEFAULT_DISPLAY);r.display="Unavailable";if(dis!=null){Display.Mode v=dis.getMode();r.display=v.getPhysicalWidth()+" × "+v.getPhysicalHeight()+" @ "+Math.round(v.getRefreshRate())+" Hz";}ActivityManager am=getSystemService(ActivityManager.class);r.gles=am==null?"Unavailable":am.getDeviceConfigurationInfo().getGlEsVersion();for(String[] a:CATALOG){App x=new App(a);try{PackageInfo i=p.getPackageInfo(x.pkg,0);x.installed=true;x.version=i.versionName==null?"unknown":i.versionName;x.enabled=i.applicationInfo!=null&&i.applicationInfo.enabled;x.launchable=p.getLeanbackLaunchIntentForPackage(x.pkg)!=null||p.getLaunchIntentForPackage(x.pkg)!=null;x.state=x.enabled?"Installed":"Disabled";}catch(PackageManager.NameNotFoundException e){x.state="Absent or not visible";x.version="";}r.apps.put(x.pkg,x);}return r;}
    private boolean active(Reading r,String p){App a=r.apps.get(p);return a!=null&&a.installed&&a.enabled;}
    private void combo(Reading r,String title,String why,String[] pkgs){int n=0;StringBuilder states=new StringBuilder();for(String k:pkgs){App a=r.apps.get(k);if(active(r,k))n++;if(states.length()>0)states.append(" · ");states.append(a.name).append(": ").append(a.state);}card(title+"   "+n+"/"+pkgs.length+" enabled",why+"\n"+states, n==pkgs.length?green:amber);for(String k:pkgs){App a=r.apps.get(k);if(a.installed)result.addView(button((a.launchable?"Open ":"Inspect ")+a.name,()->openApp(a)));}}
    private void render(Reading r){result.removeAllViews();int known=0;for(App a:r.apps.values())if(a.installed)known++;status.setText("Live scan • "+known+"/"+CATALOG.length+" targeted packages detected • "+r.visible+" visible TV launcher apps • "+java.text.DateFormat.getTimeInstance().format(new Date()));
        heading("Device and resources");card(Build.MANUFACTURER+" / "+Build.MODEL,"Android "+Build.VERSION.RELEASE+" · API "+Build.VERSION.SDK_INT+" · "+Arrays.toString(Build.SUPPORTED_ABIS)+" · "+r.cores+" cores\nRAM "+r.avail+" / "+r.total+" MiB · free storage "+r.free+" MiB · thermal severity "+(r.thermal<0?"unknown":r.thermal)+"\nDisplay "+r.display+" · GLES "+r.gles+" · TV "+r.tv+" · USB host declared "+r.usb+" · PiP declared "+r.pip,green);
        heading("Recommended next steps");if(r.free<1024||r.avail>=0&&r.avail<256||r.thermal>2){card("Resource protection","Low available resources or elevated thermal severity detected. Review storage/apps and defer background tools until recovered.",amber);result.addView(button("Open storage settings",()->open(new Intent(Settings.ACTION_INTERNAL_STORAGE_SETTINGS))));}else card("Resource headroom","This scan did not trigger the conservative storage, memory or thermal warning thresholds. It does not certify performance.",green);
        if(!"dev.koolest".equals(r.home)&&active(r,"dev.koolest")){card("Launcher choice needs review","Android HOME resolver reports "+r.home+". Koolest is installed. This does not identify every remapped remote shortcut. Review launcher selection; do not disable the stock launcher.",amber);result.addView(button("Review home-app settings",()->open(new Intent(Settings.ACTION_HOME_SETTINGS))));}else card("Home resolver",r.home+" · no launcher replacement performed.",cyan);
        combo(r,"1 · Interface and remote","Keep stock recovery path; review remote shortcuts independently.",new String[]{"dev.koolest","dev.vodik7.tvquickactions"});
        combo(r,"2 · Local engineering","Terminal and boot-task tools can complement an explicitly authorized Shizuku service. Installation is not proof of permission or running service.",new String[]{"com.termux","com.termux.boot","moe.shizuku.privileged.api"});
        combo(r,"3 · Smart-home and notifications","Review Google TV panels and TV Assist; account linking and event delivery need separate functional tests.",new String[]{"com.tvassist","com.google.android.apps.tv.dreamx","com.google.android.apps.tv.launcherx"});
        combo(r,"4 · Media and file management","Use existing media tools rather than duplicate installations; preserve native playback and DRM.",new String[]{"org.videolan.vlc","com.lonelycatgames.Xplore"});
        combo(r,"5 · Application updates","Optional catalog/update clients; install only from verified upstream sources. No automatic sideload.",new String[]{"org.fdroid.fdroid","dev.imranr.obtainium"});
        heading("Targeted package inventory");for(App a:r.apps.values()){card(a.name,a.pkg+" · "+a.role+" · "+a.state+(a.installed?" · version "+a.version:""),a.installed&&a.enabled?green:amber);if(a.installed)result.addView(button("Application settings: "+a.name,()->appDetails(a)));}
        card("Scan boundary","Android package visibility is limited to declared packages and visible TV launcher activities. No blanket package permission, accounts, raw logs, firmware writes or automatic package removals. Recommendations are deterministic and based on this scan; not a claim that the tools are configured.",muted);
    }
    @Override protected void onDestroy(){executor.shutdownNow();super.onDestroy();}
}

