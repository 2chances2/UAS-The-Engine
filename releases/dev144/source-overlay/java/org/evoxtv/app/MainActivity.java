package org.evoxtv.app;

import android.app.Activity;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.graphics.drawable.StateListDrawable;
import android.os.Build;
import android.app.ActivityManager;
import android.os.StatFs;
import android.hardware.display.DisplayManager;
import android.view.Display;
import android.content.Context;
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

public final class MainActivity extends FullscreenActivity {
    private final int bg=Color.rgb(8,11,25), card=Color.rgb(25,35,58), ink=Color.rgb(237,243,255),
            muted=Color.rgb(165,181,212), blue=Color.rgb(69,227,235);
    private LinearLayout body;
    private ScrollView scroll;
    private JSONObject snapshot;
    private String page="Overview";
    private AdaptiveLayout layout;
    private final java.util.Map<String,Button> navButtons=new java.util.LinkedHashMap<>();
    private boolean advanced;
    private String parentOf(String p){
        if(!advanced){switch(p){case "Packages":case "Firmware":case "Capabilities":return "Device";case "Memory":case "Automation":case "Resources":case "Manufacturers":return "Tasks";case "Privacy":case "Updates":case "Notifications":return "Settings";default:return p;}}
        switch(p){case "Capabilities":return "Device";case "Terminal":case "Firmware":return "Tools";case "Packages":return "Applications";case "Memory":case "Resources":case "Manufacturers":return "Automation";case "Updates":case "Privacy":case "Notifications":return "Settings";default:return p;}
    }

    @Override public void onCreate(Bundle state) {
        super.onCreate(state);
        if(!getIntent().getBooleanExtra("legacy",false)){
            boolean setup=getSharedPreferences("local-settings",MODE_PRIVATE).getBoolean("startup_setup_reviewed_v1",false);
            if(!setup)startActivity(new Intent(this,AuthorizationActivity.class).putExtra("startup_setup",true));
            else startActivity(new Intent(this,BuildConfig.FULL?MissionGraphActivity.class:EngineeringConsole.class));
            finish();return;}
        HostNotifications.initialize(this);
        try (InputStream in=getAssets().open("research-summary.json"); ByteArrayOutputStream bytes=new ByteArrayOutputStream()) {
            byte[] block=new byte[4096]; int n;
            while((n=in.read(block))!=-1) {
                if(bytes.size()+n>512*1024) throw new IllegalStateException("Asset too large");
                bytes.write(block,0,n);
            }
            snapshot=new JSONObject(new String(bytes.toByteArray(),StandardCharsets.UTF_8));
        } catch(Exception e) { snapshot=new JSONObject(); }
        android.content.res.Configuration config=getResources().getConfiguration();
        boolean tv=(config.uiMode & android.content.res.Configuration.UI_MODE_TYPE_MASK)==android.content.res.Configuration.UI_MODE_TYPE_TELEVISION || getPackageManager().hasSystemFeature(PackageManager.FEATURE_LEANBACK);
        android.util.DisplayMetrics metrics=getResources().getDisplayMetrics();
        int w=config.screenWidthDp>0?config.screenWidthDp:Math.round(metrics.widthPixels/Math.max(0.1f,metrics.density));
        int h=config.screenHeightDp>0?config.screenHeightDp:Math.round(metrics.heightPixels/Math.max(0.1f,metrics.density));
        layout=AdaptiveLayout.of(w,h,config.fontScale,tv);
        LinearLayout root=new LinearLayout(this);
        root.setOrientation(layout.stacked?LinearLayout.VERTICAL:LinearLayout.HORIZONTAL);
        root.setPadding(dp(layout.marginX),dp(layout.marginY),dp(layout.marginX),dp(layout.marginY));
        root.setBackgroundColor(bg);
        LinearLayout nav=new LinearLayout(this);
        nav.setOrientation(layout.stacked?LinearLayout.HORIZONTAL:LinearLayout.VERTICAL);
        if(!layout.stacked){
            nav.addView(label("EvoXTV",27,blue,true));
            nav.addView(label("PRESERVE · EVOLVE",12,Color.rgb(251,118,195),true));
            nav.addView(label(BuildConfig.FULL?"UAS TV Full":"UAS TV Light",15,muted,false));
        }else{
            root.addView(label("EvoXTV  •  "+(BuildConfig.FULL?"Full":"Light"),layout.title,blue,true));
        }
        advanced=GuidedPolicy.advanced(BuildConfig.FULL,getPreferences(MODE_PRIVATE).getBoolean("advanced",false));
        String[] pages=GuidedPolicy.menus(advanced);
        Button first=null;
        for(String p:pages){
            Button btn=button(p,()->show(p));
            btn.setId(View.generateViewId());
            if(layout.stacked){
                LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(-2,-2);
                lp.rightMargin=dp(8);btn.setLayoutParams(lp);btn.setSingleLine(true);btn.setPadding(dp(14),dp(8),dp(14),dp(8));
            }
            nav.addView(btn);navButtons.put(p,btn);
            if(first==null)first=btn;
        }
        if(layout.stacked){
            android.widget.HorizontalScrollView rail=new android.widget.HorizontalScrollView(this);
            rail.setFillViewport(false);rail.setHorizontalScrollBarEnabled(false);rail.addView(nav);
            root.addView(rail,new LinearLayout.LayoutParams(-1,-2));
        }else{
            ScrollView rail=new ScrollView(this);rail.setFillViewport(true);rail.addView(nav);
            root.addView(rail,new LinearLayout.LayoutParams(dp(layout.rail),-1));
        }
        scroll=new ScrollView(this);scroll.setFillViewport(true);scroll.setFocusable(true);
        scroll.setDescendantFocusability(ViewGroup.FOCUS_AFTER_DESCENDANTS);
        body=new LinearLayout(this);body.setOrientation(LinearLayout.VERTICAL);
        body.setPadding(dp(layout.stacked?0:layout.gap),dp(layout.stacked?8:0),0,0);
        scroll.addView(body);
        root.addView(scroll,layout.stacked?new LinearLayout.LayoutParams(-1,0,1f):new LinearLayout.LayoutParams(0,-1,1f));
        setContentView(root);
        String requested=getIntent().getStringExtra("page");if(requested!=null)root.post(()->show(requested));
        String restored=state==null?"Overview":state.getString("page","Overview");
        if(!advanced && !java.util.Arrays.asList("Overview","Device","Tasks","Settings","Packages","Memory","Updates","Privacy","Notifications","Resources").contains(restored))restored="Overview";
        show(restored);
        Button selected=navButtons.get(parentOf(restored));
        if(selected!=null)selected.requestFocus();else if(first!=null)first.requestFocus();
    }
    @Override protected void onSaveInstanceState(Bundle out){out.putString("page",page);super.onSaveInstanceState(out);}
    private int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
    private TextView label(String s,int size,int color,boolean bold){
        TextView t=new TextView(this);t.setText(s);t.setTextSize(size>=28?layout.title:size>=15?Math.max(size,layout.body):size);t.setTextColor(color);
        if(bold)t.setTypeface(Typeface.DEFAULT,Typeface.BOLD); t.setPadding(0,dp(5),0,dp(7));return t;
    }
    private GradientDrawable shape(int color, boolean focused){
        GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(dp(14));
        d.setStroke(dp(focused?3:1),focused?blue:Color.rgb(57,65,76));return d;
    }
    private Button button(String title,Runnable action){
        Button b=new Button(this);b.setText(title);b.setAllCaps(false);b.setTextColor(ink);
        b.setFocusable(true);b.setMinHeight(dp(layout.touch));b.setTextSize(layout.nav);
        StateListDrawable states=new StateListDrawable();
        states.addState(new int[]{android.R.attr.state_focused},shape(Color.rgb(44,65,94),true));
        states.addState(new int[]{android.R.attr.state_selected},shape(Color.rgb(29,45,71),false));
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
    private void openIntent(Intent intent){
        try { startActivity(intent); }
        catch (Exception e) { Toast.makeText(this,"Unavailable on this TV",Toast.LENGTH_LONG).show(); }
    }
    private void launchPackage(String pkg){
        Intent i=getPackageManager().getLeanbackLaunchIntentForPackage(pkg);
        if(i==null)i=getPackageManager().getLaunchIntentForPackage(pkg);
        if(i!=null)openIntent(i);else Toast.makeText(this,"App not installed or unavailable",Toast.LENGTH_LONG).show();
    }
    private void tileRow(String[] names, String[] details, Runnable[] actions){
        LinearLayout row=new LinearLayout(this);row.setOrientation(LinearLayout.HORIZONTAL);
        for(int i=0;i<names.length;i++){
            final int k=i; Button tile=button(names[i]+"\n"+details[i],actions[k]);
            tile.setGravity(android.view.Gravity.START|android.view.Gravity.CENTER_VERTICAL);
            tile.setPadding(dp(16),dp(10),dp(12),dp(10));tile.setTextSize(layout.body);
            tile.setMinHeight(dp(94));tile.setMaxLines(3);
            LinearLayout.LayoutParams lp=new LinearLayout.LayoutParams(0,-2,1f);lp.rightMargin=dp(i==names.length-1?0:10);lp.bottomMargin=dp(10);row.addView(tile,lp);
        }
        body.addView(row,new LinearLayout.LayoutParams(-1,-2));
    }
    private void dashboard(){
        body.addView(button("Mission Control  /  Engine & command center",()->startActivity(new Intent(this,MissionActivity.class))));
        body.addView(button("3D engineering memory",()->startActivity(new Intent(this,MissionGraphActivity.class).putExtra("memory3d",true))));
        body.addView(button("Install / update tools and APKs",()->startActivity(new Intent(this,ToolSetupActivity.class))));
        body.addView(button("Resource hub / local runtimes",()->show("Resources")));
        long[] ram=Diagnostics.memory(this);
        item("Device status", "Android "+Build.VERSION.RELEASE+"  •  "+ram[1]+" MiB available RAM  •  "+Diagnostics.freeMiB(this)+" MiB free storage");
        body.addView(label("Home & notifications",18,ink,true));
        tileRow(new String[]{"Google Home","Notifications"},new String[]{"Smart-home panel","Google TV dashboard"},new Runnable[]{()->openIntent(new Intent("com.google.android.libraries.tv.smarthome.intent.action.OPEN_SMART_HOME").setPackage("com.google.android.apps.tv.dreamx")),()->openIntent(new Intent("android.app.action.OPEN_NOTIFICATION_HANDLER_PANEL").setPackage("com.google.android.apps.tv.launcherx"))});
        tileRow(new String[]{"TV Assist","Remote controls"},new String[]{"Local alerts & overlay","tvQuickActions Pro"},new Runnable[]{()->launchPackage("com.tvassist"),()->launchPackage("dev.vodik7.tvquickactions")});
        body.addView(label("Entertainment",18,ink,true));
        tileRow(new String[]{"SmartTube","VLC"},new String[]{"Open installed player","Open local media player"},new Runnable[]{()->launchPackage("org.smarttube.beta"),()->launchPackage("org.videolan.vlc")});
        tileRow(new String[]{"Koolest","TV settings"},new String[]{"Return to launcher","Android settings"},new Runnable[]{()->launchPackage("dev.koolest"),()->openIntent(new Intent(android.provider.Settings.ACTION_SETTINGS))});
        body.addView(label("System workspace",18,ink,true));
        tileRow(new String[]{"Diagnostics","Monitoring"},new String[]{"Live device metrics","Local evidence & jobs"},new Runnable[]{()->show("Device"),()->show("Memory")});
        body.addView(button("Scan device and recommend tools",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));
        body.addView(button("Check for EvoXTV updates",()->startActivity(new Intent(this,ReleaseCheckActivity.class))));
        body.addView(button("Web browser",()->launchPackage("com.phlox.tvwebbrowser")));
        body.addView(button("Review recommended tasks",()->show(advanced?"Automation":"Tasks")));
        item("AI assistant", "Native Google Assistant remains active. Gemini system integration is not available on this Android version.");
    }
    private JSONObject obj(String key){JSONObject o=snapshot.optJSONObject(key);return o==null?new JSONObject():o;}
    private JSONArray arr(String key){JSONArray a=snapshot.optJSONArray(key);return a==null?new JSONArray():a;}
    private void show(String selected){
        page=selected;for(java.util.Map.Entry<String,Button> e:navButtons.entrySet())e.getValue().setSelected(e.getKey().equals(parentOf(selected)));body.animate().cancel();body.removeAllViews();scroll.scrollTo(0,0);body.setAlpha(0.88f);body.animate().alpha(1f).setDuration(140).start();
        body.addView(label(selected,30,ink,true));
        switch(selected){
            case "Overview":
            case "Home":
                dashboard();
                break;
            case "Tools":
                body.addView(button("Scan and recommend device tools",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));
                item("Device detection","Live Android API and local resource observations; no privilege assumed.");
                item("Host control plane","Offline. Signed plan policy candidate exists; no provisioned trust key or GitHub transport.");
                body.addView(button("Device and display metrics",()->show("Device")));
                item("Firmware changes",GuidedPolicy.firmware());
                body.addView(button("Firmware catalog",()->show("Firmware")));
                if(BuildConfig.FULL){
                    body.addView(button("Capabilities",()->show("Capabilities")));
                    body.addView(button("Diagnostic terminal",()->show("Terminal")));
                }
                break;
            case "Applications":
                body.addView(button("Optional packages",()->show("Packages")));
                if(BuildConfig.FULL){
                    body.addView(button("Firmware catalog",()->show("Firmware")));
                    body.addView(button("Manufacturers",()->show("Manufacturers")));
                }
                break;
            case "Tasks":
                item("Control connection","Offline — GitHub instructions are not connected yet.");
                item("Recommended monitoring",GuidedPolicy.sampling(Build.VERSION.SDK_INT,Diagnostics.thermal(this),Diagnostics.memory(this)[1],Diagnostics.freeMiB(this),SampleJob.enabled(this)));
                item("Firmware changes",GuidedPolicy.firmware());
                item("Background host",SampleJob.state(this));
                item("Last job",SampleJob.lastResult(this));
                body.addView(button("Local memory and schedule",()->show("Memory")));
                if(advanced){
                    body.addView(button("AI workflows and rigs",()->show("Automation")));
                    body.addView(button("Resources",()->show("Resources")));
                }
                break;
            case "Settings":
                item("Workspace",advanced?"Advanced — tools visible":"Guided — technical tools hidden");
                if(BuildConfig.FULL)body.addView(button(advanced?"Return to guided mode":"Show advanced workspace",()->{getPreferences(MODE_PRIVATE).edit().putBoolean("advanced",!advanced).apply();recreate();}));
                body.addView(button("Background monitoring",()->show("Memory")));
                item("Adaptive display",getResources().getConfiguration().screenWidthDp+" × "+getResources().getConfiguration().screenHeightDp+" dp; "+getResources().getDisplayMetrics().densityDpi+" logical DPI · "+layout.mode+" · font scale "+getResources().getConfiguration().fontScale);
                body.addView(button("Update channels",()->show("Updates")));
                body.addView(button("Notifications",()->show("Notifications")));
                body.addView(button("Privacy",()->show("Privacy")));
                break;
            case "Device":
                body.addView(button("Live device scan and recommendations",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));
                if(!advanced)body.addView(button("Review compatible applications",()->show("Packages")));
                PackageManager pm=getPackageManager();
                item("Android","Version "+Build.VERSION.RELEASE+" • API "+Build.VERSION.SDK_INT);
                item("Application ABI",Arrays.toString(Build.SUPPORTED_ABIS));
                item("TV interface",pm.hasSystemFeature(PackageManager.FEATURE_LEANBACK)?"Declared":"Not declared");
                item("USB host",pm.hasSystemFeature(PackageManager.FEATURE_USB_HOST)?"Declared; operation not tested":"Not declared");
                item("Picture-in-picture",pm.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE)?"Declared; operation not tested":"Not declared");
                ActivityManager am=(ActivityManager)getSystemService(Context.ACTIVITY_SERVICE);
                if(am!=null){
                    ActivityManager.MemoryInfo info=new ActivityManager.MemoryInfo();am.getMemoryInfo(info);
                    item("RAM", (info.totalMem/1048576L)+" MiB total • "+(info.availMem/1048576L)+" MiB available");
                    item("Graphics API",am.getDeviceConfigurationInfo().getGlEsVersion()+" GLES configuration");
                }
                StatFs storage=new StatFs(getFilesDir().getPath());
                item("Application data volume",(storage.getAvailableBytes()/1048576L)+" MiB available");
                String kernel=System.getProperty("os.version","");
                java.util.regex.Matcher km=java.util.regex.Pattern.compile("^\\d+\\.\\d+(?:\\.\\d+)?").matcher(kernel);
                item("Kernel",km.find()?km.group():"Unknown");
                DisplayManager dm=(DisplayManager)getSystemService(Context.DISPLAY_SERVICE);
                Display display=dm==null?null:dm.getDisplay(Display.DEFAULT_DISPLAY);
                if(display!=null){
                    Display.Mode mode=display.getMode();
                    item("Current display mode",mode.getPhysicalWidth()+" × "+mode.getPhysicalHeight()+" • "+Math.round(mode.getRefreshRate())+" Hz; not proof of native panel or media pipeline");
                    item("HDR capabilities","Declared type count: "+display.getHdrCapabilities().getSupportedHdrTypes().length+"; actual playback not tested");
                }
                item("CPU cores","Runtime available processors: "+Runtime.getRuntime().availableProcessors());
                item("Thermal state",Diagnostics.command(this,"thermal"));
                item("Own process CPU",Diagnostics.command(this,"cpu"));
                item("GPU utilization / sensor temperatures","Unavailable through qualified public APIs; GLES declaration and thermal severity are not utilization or degrees.");
                body.addView(button("Refresh hardware sample",()->show("Device")));
                if(Build.VERSION.SDK_INT>=31)item("SoC",Build.SOC_MANUFACTURER+" / "+Build.SOC_MODEL);
                item("Hardware identity","Exact PCB, panel and firmware qualification require independent evidence. No unique ID or raw log collection.");
                break;
            case "Capabilities":
                if(advanced) showRecords("capabilities");break;
            case "Firmware":
                if(BuildConfig.FULL){
                    JSONArray fw=arr("firmware");
                    for(int i=0;i<fw.length();i++){JSONObject f=fw.optJSONObject(i);if(f!=null)item(f.optString("version"),f.optString("archive_state")+" • "+f.optString("compatibility"));}
                    item("Preservation gate","Catalog metadata only. No firmware downloads, installation or extraction.");
                }break;
            case "Terminal":
                if(BuildConfig.FULL){
                    item("Local diagnostic console","Typed allowlisted commands only. No root, arbitrary shell, ADB connection or privileged requests.");
                    android.widget.EditText cmd=new android.widget.EditText(this);cmd.setSingleLine(true);cmd.setHint("help");cmd.setTextColor(ink);cmd.setHintTextColor(muted);
                    body.addView(cmd,new LinearLayout.LayoutParams(-1,-2));
                    TextView result=label(Diagnostics.command(this,"help"),15,muted,false);
                    body.addView(button("Run command",()->result.setText(Diagnostics.command(this,cmd.getText().toString()))));
                    body.addView(result);
                    for(String key:new String[]{"memory","storage","cpu","thermal","adb","root","shizuku","kernel"})body.addView(button(key,()->result.setText(Diagnostics.command(this,key))));
                }break;
            case "Memory":
                item("Local evidence memory","Only available RAM, app-volume free storage, thermal severity and timestamp; retention 168 samples. No device IDs or raw logs.");
                try(EvidenceStore db=new EvidenceStore(this)){item("Stored samples",db.summary());}catch(Exception ex){item("Memory","Unavailable");}
                body.addView(button("Record local sample",()->{try(EvidenceStore db=new EvidenceStore(this)){db.record(this);}catch(Exception e){Toast.makeText(this,"Sample unavailable",Toast.LENGTH_SHORT).show();}show("Memory");}));
                body.addView(button("Clear sample history",()->new android.app.AlertDialog.Builder(this).setTitle("Delete local samples?").setNegativeButton("Cancel",null).setPositiveButton("Delete",(d,w)->{try(EvidenceStore db=new EvidenceStore(this)){db.clear();}show("Memory");}).show()));
                item("Background worker",SampleJob.state(this));
                item("Last scheduled run",SampleJob.lastResult(this));
                body.addView(button("Enable hourly samples",()->{boolean ok=SampleJob.enable(this);Toast.makeText(this,ok?"Background sampling enabled":"Unable to schedule",Toast.LENGTH_SHORT).show();show("Memory");}));
                body.addView(button("Stop background samples",()->{SampleJob.disable(this);show("Memory");}));
                item("Scheduling limits","Android may defer work, especially during standby or force-stop. No continuous CPU loop, network or automatic elevated commands.");
                break;
            case "Automation":
                if(advanced){
                    item("Control connection","Offline — GitHub workflow transport not connected.");
                    item("Background monitoring",SampleJob.state(this));
                    body.addView(button("Memory and scheduler",()->show("Memory")));
                    body.addView(button("Manufacturer intelligence",()->show("Manufacturers")));
                    body.addView(button("Engineering resources",()->show("Resources")));
                    JSONArray modules=arr("agent_modules");
                    for(int i=0;i<modules.length();i++){
                        JSONObject m=modules.optJSONObject(i);if(m==null)continue;
                        item(m.optString("title"),ModuleGate.evaluate(m.optString("kind"),m.optJSONArray("requires"),new String[]{"privacy_review"})+" • "+m.optString("status"));
                    }
                    item("Hermes","External integration remains a candidate. No external model, shell or privileged tool execution. Local sampling is separate.");
                    item("Memory","Local bounded SQLite sample history and opt-in hourly scheduling. No external AI uploads.");
                    item("Rigs","Offline/physical/cloud qualifications are separate.");showRecords("rigs");
                }break;
            case "Resources":
                body.addView(button("Local runtimes and npm diagnostic",()->startActivity(new Intent(this,MissionActivity.class).putExtra("runtime",true))));
                body.addView(button("Install / update APKs",()->startActivity(new Intent(this,ToolSetupActivity.class))));
                body.addView(button("Open Termux",()->launchPackage("com.termux")));
                try(InputStream in=getAssets().open("resource-catalog.json");ByteArrayOutputStream out=new ByteArrayOutputStream()){
                    byte[] buf=new byte[4096];int n;while((n=in.read(buf))!=-1){if(out.size()+n>131072)throw new java.io.IOException("Catalog limit");out.write(buf,0,n);}
                    JSONArray list=new JSONObject(new String(out.toByteArray(),StandardCharsets.UTF_8)).getJSONArray("resources");
                    for(int k=0;k<list.length();k++){
                        JSONObject x=list.getJSONObject(k);String name=x.getString("name"),pkg=x.optString("pkg"),url=x.getString("url");
                        String state="Research candidate / not installed by EvoXTV";
                        if(!pkg.isEmpty()&&!pkg.startsWith("com.google.")&&!pkg.contains("notifications.google"))try{android.content.pm.PackageInfo pi=getPackageManager().getPackageInfo(pkg,0);state=(pi.applicationInfo.enabled?"Installed / enabled":"Installed / disabled")+" · "+pi.versionName;}catch(PackageManager.NameNotFoundException e){state="Absent or not visible";}
                        item(name,x.getString("scope")+" · "+state+"\n"+x.getString("note"));
                        if(!pkg.isEmpty() && !pkg.startsWith("com.google.") && !pkg.contains("notifications.google") && (getPackageManager().getLeanbackLaunchIntentForPackage(pkg)!=null||getPackageManager().getLaunchIntentForPackage(pkg)!=null))body.addView(button("Open "+name,()->launchPackage(pkg)));
                        body.addView(button("Upstream: "+name,()->openIntent(new Intent(Intent.ACTION_VIEW,android.net.Uri.parse(url)))));
                    }
                }catch(Exception e){item("Resource catalog","Unavailable: "+e.getClass().getSimpleName());}
                break;
            case "Manufacturers":
                if(BuildConfig.FULL){
                    JSONObject m=obj("manufacturer_summary");
                    item("Historical outreach",m.optString("contacted","Unknown")+" organizations • "+m.optString("sent","Unknown")+" sent • "+m.optString("replies","Unknown")+" observed replies");
                    item("Snapshot",m.optString("snapshot","Unknown")+" — no live mailbox access.");
                }break;
            case "Packages":
                body.addView(button("Scan installed tools and recommended combinations",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));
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
                item("Package policy","Only the explicitly declared external packages are queried. No APKs bundled, downloaded, installed, removed or configured.");
                break;
            case "Updates":
                body.addView(button("Download and verify update",()->startActivity(new Intent(this,ToolSetupActivity.class))));
                item("Installed version",BuildConfig.VERSION_NAME+" · private alpha channel");
                body.addView(button("Check GitHub releases",()->startActivity(new Intent(this,ReleaseCheckActivity.class))));
                item("Update policy","Live HTTPS check on request; private repository requires separate authorization. No automatic install.");
                break;
            case "Notifications":
                item("Android notifications",HostNotifications.status(this));
                item("Notification categories","Device status · Task progress · Updates. Local tests and verified newer-release checks can send notifications. No background network polling.");
                body.addView(button("Open Android notification settings",()->{try{startActivity(HostNotifications.settings(this));}catch(Exception e){Toast.makeText(this,"Settings unavailable on this device",Toast.LENGTH_SHORT).show();}}));
                if(Build.VERSION.SDK_INT>=33 && checkSelfPermission("android.permission.POST_NOTIFICATIONS")!=PackageManager.PERMISSION_GRANTED)body.addView(button("Allow notifications",()->requestPermissions(new String[]{"android.permission.POST_NOTIFICATIONS"},4501)));
                body.addView(button("Send local test notification",()->{boolean ok=HostNotifications.test(this);Toast.makeText(this,ok?"Test submitted to Android":"Notifications disabled or unavailable",Toast.LENGTH_SHORT).show();}));
                break;
            case "Privacy":
                item("Local by design","Internet permission supports local MCP and explicitly requested GitHub HTTPS release checks. No analytics, unique device identifiers, raw logs or account collection.");
                item("Permissions","RECEIVE_BOOT_COMPLETED restores an enabled periodic job. POST_NOTIFICATIONS is requested only by user action on Android 13+. No elevated access.");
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
    @Override public void onRequestPermissionsResult(int requestCode,String[] permissions,int[] results){super.onRequestPermissionsResult(requestCode,permissions,results);if(requestCode==4501&&"Notifications".equals(page))show("Notifications");}
    @Override public void onBackPressed(){if(!"Overview".equals(page)){String parent=parentOf(page);show(parent.equals(page)?"Overview":parent);Button b=navButtons.get(parentOf(page));if(b!=null)b.requestFocus();}else super.onBackPressed();}
}
