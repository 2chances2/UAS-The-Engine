package org.evoxtv.app;
import android.app.*;
import android.app.usage.UsageStatsManager;
import android.content.*;
import android.content.pm.PackageManager;
import android.net.Uri;
import android.os.*;
import android.provider.Settings;
import android.graphics.Color;
import android.widget.*;
import android.view.*;
public final class AuthorizationActivity extends Activity {
 LinearLayout root; ScrollView scroll;
 int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
 TextView label(String s,int size,int color){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(color);t.setPadding(0,dp(6),0,dp(6));return t;}
 void route(String action,boolean pkg){try{Intent i=new Intent(action);if(pkg)i.setData(Uri.parse("package:"+getPackageName()));startActivity(i);}catch(Exception e){Toast.makeText(this,"This TV does not expose that settings screen. Open Settings > Apps > Special app access.",Toast.LENGTH_LONG).show();}}
 void row(String name,String state,String detail,Runnable action){
 LinearLayout box=new LinearLayout(this);box.setOrientation(1);box.setPadding(dp(12),dp(6),dp(12),dp(8));box.setBackgroundColor(0xff151b30);
 box.addView(label(name+" | "+state,19,0xff45e3eb));box.addView(label(detail,15,0xffaab8d1));
 if(action!=null){Button b=new Button(this);b.setText("Manage "+name);b.setOnClickListener(v->action.run());box.addView(b);}
 LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-1,-2);lp.setMargins(0,dp(4),0,dp(4));root.addView(box,lp);}
 String state(boolean b){return b?"GRANTED":"NOT GRANTED";}
 boolean usage(){try{AppOpsManager a=(AppOpsManager)getSystemService(APP_OPS_SERVICE);return a.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS,android.os.Process.myUid(),getPackageName())==AppOpsManager.MODE_ALLOWED;}catch(Exception e){return false;}}
 boolean installed(String p){try{getPackageManager().getPackageInfo(p,0);return true;}catch(Exception e){return false;}}
 @Override public void onCreate(Bundle b){super.onCreate(b);render();}
 @Override protected void onResume(){super.onResume();render();}
 void render(){
 int y=scroll==null?0:scroll.getScrollY();
 scroll=new ScrollView(this);root=new LinearLayout(this);root.setOrientation(1);root.setPadding(dp(18),dp(12),dp(18),dp(20));root.setBackgroundColor(0xff080b19);
 root.addView(label("EvoXTV | Authorization center",26,0xff45e3eb));root.addView(label("Access is optional, individually approved and revocable. A granted permission is not proof of a working feature.",16,0xfff4f6ff));
 PowerManager pm=(PowerManager)getSystemService(POWER_SERVICE);
 row("Energy optimization",state(pm.isIgnoringBatteryOptimizations(getPackageName())),"Background monitoring; Android controls exemption.",()->route(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS,false));
 row("Usage access",state(usage()),"Optional application usage statistics. No usage collection enabled by this screen.",()->route(Settings.ACTION_USAGE_ACCESS_SETTINGS,false));
 row("Notification access","NOT IMPLEMENTED","No notification listener registered; other applications' notifications are not collected.",()->route(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS,false));
 row("Display over other apps",state(Settings.canDrawOverlays(this)),"Overlay authorization only; floating controls are not implemented.",()->route(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,true));
 row("Modify system settings",state(Settings.System.canWrite(this)),"Supported public system settings only. No automatic modification.",()->route(Settings.ACTION_MANAGE_WRITE_SETTINGS,true));
 row("Turn screen on","OEM CONTROL","Android 11 TV-specific setting; inspect special app access in system settings.",()->route(Settings.ACTION_SETTINGS,false));
 row("Accessibility","NOT IMPLEMENTED","No accessibility service registered; no screen or input observation.",()->route(Settings.ACTION_ACCESSIBILITY_SETTINGS,false));
 row("Storage and USB","SCOPED","Use the system document picker for selected files; no broad storage grant.",()->{try{startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE),110);}catch(Exception e){Toast.makeText(this,"Document picker unavailable",Toast.LENGTH_LONG).show();}});
 row("Install APKs",state(getPackageManager().canRequestPackageInstalls()),"Android still requires confirmation for installation.",()->route(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,true));
 row("Shizuku",installed("moe.shizuku.privileged.api")?"MANAGER PRESENT":"NOT INSTALLED","Native SDK authorization is not integrated in this build.",()->{Intent i=getPackageManager().getLaunchIntentForPackage("moe.shizuku.privileged.api");if(i!=null)startActivity(i);else Toast.makeText(this,"Shizuku manager unavailable",Toast.LENGTH_LONG).show();});
 row("ADB","EXTERNAL TRANSPORT","Use developer settings and approve only trusted hosts. Embedded transport not implemented.",()->route(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS,false));
 row("Hardware and software","READ ONLY","Public Android device and resource diagnostics.",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class)));
 row("Background monitoring",SampleJob.enabled(this)?"ENABLED":"DISABLED","Existing scheduled monitoring; check engineering console for records.",()->startActivity(new Intent(this,EngineeringConsole.class)));
 row("App permissions","ANDROID SETTINGS","Review or revoke granted access.",()->route(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,true));
 Button back=new Button(this);back.setText("Back");back.setOnClickListener(v->finish());root.addView(back);scroll.addView(root);setContentView(scroll);scroll.post(()->scroll.scrollTo(0,y));
 }
}