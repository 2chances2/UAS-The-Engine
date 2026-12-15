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
import rikka.shizuku.Shizuku;
public final class AuthorizationActivity extends Activity {
 LinearLayout root; ScrollView scroll;
 boolean startup;
 String setting(String key){try{int value=Settings.Global.getInt(getContentResolver(),key,-1);return value==1?"ON":value==0?"OFF":"UNKNOWN / OEM";}catch(Exception e){return "UNKNOWN / RESTRICTED";}}
 void finishSetup(String profile){
  getSharedPreferences("local-settings",MODE_PRIVATE).edit().putBoolean("startup_setup_reviewed_v1",true).putString("startup_setup_profile",profile).apply();
  if(startup){startActivity(new Intent(this,BuildConfig.FULL?MissionGraphActivity.class:EngineeringConsole.class));}
  finish();
 }
 @Override public void onBackPressed(){if(startup)finishSetup("stock");else super.onBackPressed();}
 void refreshButton(String text,Runnable action){Button b=new Button(this);b.setText(text);b.setAllCaps(false);b.setOnClickListener(v->action.run());root.addView(b);}
 void developerHelp(){
  new AlertDialog.Builder(this).setTitle("Optional engineering setup").setMessage("For supported advanced tools only: open About in Android TV Settings and select the OS build repeatedly until Developer Options is available. Then open Developer Options and enable only the debugging connection you intend to use. Approve only a trusted host. Menus and wireless support vary by TV. Stock EvoXTV does not require debugging.").setNegativeButton("Keep stock access",null).setPositiveButton("Open About",(a,b)->route(Settings.ACTION_DEVICE_INFO_SETTINGS,false)).show();
 }
 void recordSetup(){
  getSharedPreferences("local-settings",MODE_PRIVATE).edit().putLong("setup_last_checked_ms",System.currentTimeMillis()).putString("setup_developer_observed",setting(Settings.Global.DEVELOPMENT_SETTINGS_ENABLED)).putString("setup_adb_observed",setting(Settings.Global.ADB_ENABLED)).putString("setup_wireless_observed",setting("adb_wifi_enabled")).putString("setup_shizuku_observed",shizukuState()).apply();
 }

 private final Shizuku.OnBinderReceivedListener binderReceived=()->runOnUiThread(()->{if(!isFinishing())render();});
 private final Shizuku.OnBinderDeadListener binderDead=()->runOnUiThread(()->{if(!isFinishing())render();});
 private final Shizuku.OnRequestPermissionResultListener permissionResult=(code,result)->{if(code==143)runOnUiThread(()->{if(!isFinishing()){Toast.makeText(this,result==PackageManager.PERMISSION_GRANTED?"Shizuku authorization granted":"Shizuku authorization not granted",Toast.LENGTH_LONG).show();render();}});};
 String shizukuState(){try{if(!Shizuku.pingBinder())return "SERVICE NOT CONNECTED";if(Shizuku.isPreV11())return "UNSUPPORTED SERVER";return Shizuku.checkSelfPermission()==PackageManager.PERMISSION_GRANTED?"AUTHORIZED | UID "+Shizuku.getUid()+" | API "+Shizuku.getVersion():"CONNECTED | NOT AUTHORIZED";}catch(Exception e){return "UNAVAILABLE";}}
 void requestShizuku(){try{if(!Shizuku.pingBinder()){Toast.makeText(this,"Start Shizuku using its manager first",Toast.LENGTH_LONG).show();return;}if(Shizuku.isPreV11()){Toast.makeText(this,"Shizuku server update required",Toast.LENGTH_LONG).show();return;}if(Shizuku.checkSelfPermission()==PackageManager.PERMISSION_GRANTED){render();return;}if(Shizuku.shouldShowRequestPermissionRationale()){Toast.makeText(this,"Review denied permission in Shizuku manager",Toast.LENGTH_LONG).show();return;}Shizuku.requestPermission(143);}catch(Exception e){Toast.makeText(this,"Shizuku request failed: "+e.getClass().getSimpleName(),Toast.LENGTH_LONG).show();}}
 void openShizuku(){Intent i=getPackageManager().getLaunchIntentForPackage("moe.shizuku.privileged.api");if(i!=null)startActivity(i);else Toast.makeText(this,"Shizuku manager unavailable",Toast.LENGTH_LONG).show();}
 @Override protected void onDestroy(){Shizuku.removeBinderReceivedListener(binderReceived);Shizuku.removeBinderDeadListener(binderDead);Shizuku.removeRequestPermissionResultListener(permissionResult);super.onDestroy();}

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
 @Override public void onCreate(Bundle b){super.onCreate(b);startup=getIntent().getBooleanExtra("startup_setup",false);HostNotifications.initialize(this);Shizuku.addBinderReceivedListenerSticky(binderReceived);Shizuku.addBinderDeadListener(binderDead);Shizuku.addRequestPermissionResultListener(permissionResult);render();}
 @Override protected void onResume(){super.onResume();render();}
 void render(){
 int y=scroll==null?0:scroll.getScrollY();
 scroll=new ScrollView(this);root=new LinearLayout(this);root.setOrientation(1);root.setPadding(dp(18),dp(12),dp(18),dp(20));root.setBackgroundColor(0xff080b19);
 root.addView(label(startup?"EvoXTV | First launch setup":"EvoXTV | Authorization center",26,0xff45e3eb));
 root.addView(label("Stock mode works without debugging. Advanced features require individual Android approvals. Settings are rechecked when you return; an ON setting is not proof of a connection.",16,0xfff4f6ff));
 recordSetup();
 if(startup){refreshButton("Continue with stock access",()->finishSetup("stock"));refreshButton("Continue after reviewing optional setup",()->finishSetup("reviewed"));}
 refreshButton("Recheck current access",()->render());
 row("Developer Options",setting(Settings.Global.DEVELOPMENT_SETTINGS_ENABLED),"Optional for advanced engineering. Open About for supported setup instructions.",()->developerHelp());
 row("ADB debugging setting",setting(Settings.Global.ADB_ENABLED),"Setting observation only, not proof of an authorized connection. Enable only on trusted devices if needed.",()->route(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS,false));
 row("Wireless debugging setting",setting("adb_wifi_enabled"),"OEM-dependent setting. Unknown is not OFF; connection/pairing must be independently verified.",()->route(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS,false));
 row("App notifications",HostNotifications.status(this),"EvoXTV status notifications only; no access to other apps' notifications.",()->{if(Build.VERSION.SDK_INT>=33&&checkSelfPermission("android.permission.POST_NOTIFICATIONS")!=PackageManager.PERMISSION_GRANTED)requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"},144);else startActivity(HostNotifications.settings(this));});
 row("Termux runtime",installed("com.termux")?"PRESENT":"NOT PRESENT","Optional existing external runtime; presence is not an AI inference test. Native AI integration is not qualified.",null);
 PowerManager pm=(PowerManager)getSystemService(POWER_SERVICE);
 row("Energy optimization",pm==null?"UNAVAILABLE":state(pm.isIgnoringBatteryOptimizations(getPackageName())),"Background monitoring; Android controls exemption.",()->route(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS,false));
 row("Usage access",state(usage()),"Optional application usage statistics. No usage collection enabled by this screen.",()->route(Settings.ACTION_USAGE_ACCESS_SETTINGS,false));
 row("Notification access","NOT IMPLEMENTED","No notification listener registered; other applications' notifications are not collected.",()->route(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS,false));
 row("Display over other apps",state(Settings.canDrawOverlays(this)),"Overlay authorization only; floating controls are not implemented.",()->route(Settings.ACTION_MANAGE_OVERLAY_PERMISSION,true));
 row("Modify system settings",state(Settings.System.canWrite(this)),"Supported public system settings only. No automatic modification.",()->route(Settings.ACTION_MANAGE_WRITE_SETTINGS,true));
 row("Turn screen on","OEM CONTROL","Android 11 TV-specific setting; inspect special app access in system settings.",()->route(Settings.ACTION_SETTINGS,false));
 row("Accessibility","NOT IMPLEMENTED","No accessibility service registered; no screen or input observation.",()->route(Settings.ACTION_ACCESSIBILITY_SETTINGS,false));
 row("Storage and USB",getContentResolver().getPersistedUriPermissions().isEmpty()?"NO PERSISTED SELECTION":"PERSISTED SELECTION","Select a folder for scoped read access. No broad storage grant.",()->{try{startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION|Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION),110);}catch(Exception e){Toast.makeText(this,"Document picker unavailable",Toast.LENGTH_LONG).show();}});
 row("Install APKs",state(getPackageManager().canRequestPackageInstalls()),"Android still requires confirmation for installation.",()->route(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,true));
 row("Shizuku",shizukuState(),"Official SDK 13.1.5. User-approved connection and identity verification only.",()->requestShizuku());
 row("Shizuku manager",installed("moe.shizuku.privileged.api")?"INSTALLED":"NOT INSTALLED","Start service or revoke this application's authorization in the manager.",()->openShizuku());
 row("ADB","EXTERNAL TRANSPORT","Use developer settings and approve only trusted hosts. Embedded transport not implemented.",()->route(Settings.ACTION_APPLICATION_DEVELOPMENT_SETTINGS,false));
 row("Hardware and software","READ ONLY","Public Android device and resource diagnostics.",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class)));
 row("Boot recovery",getSharedPreferences("local-settings",0).getString("startup_boot_monitor_result","NO BOOT RECEIPT"),"Only previously enabled monitoring is restored; no forced settings screens or permission grants at boot.",null);
 row("Background monitoring",SampleJob.enabled(this)?"ENABLED":"DISABLED","Existing scheduled monitoring; check engineering console for records.",()->startActivity(new Intent(this,EngineeringConsole.class)));
 row("App permissions","ANDROID SETTINGS","Review or revoke granted access.",()->route(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,true));
 Button back=new Button(this);back.setText(startup?"Continue to EvoXTV":"Back");back.setOnClickListener(v->{if(startup)finishSetup("reviewed");else finish();});root.addView(back);scroll.addView(root);setContentView(scroll);scroll.post(()->scroll.scrollTo(0,y));
 }
 @Override protected void onActivityResult(int req,int result,Intent data){
  super.onActivityResult(req,result,data);
  if(req==110&&result==RESULT_OK&&data!=null&&data.getData()!=null){
   try{int flags=data.getFlags()&Intent.FLAG_GRANT_READ_URI_PERMISSION;if(flags!=0)getContentResolver().takePersistableUriPermission(data.getData(),flags);}catch(Exception e){Toast.makeText(this,"Folder access not persisted",Toast.LENGTH_LONG).show();}
   render();
  }
 }
 @Override public void onRequestPermissionsResult(int req,String[] permissions,int[] grants){super.onRequestPermissionsResult(req,permissions,grants);if(req==144)render();}
}
