package org.evoxtv.app;
import android.app.*;
import android.os.*;
import android.content.*;
import android.content.pm.*;
import android.net.Uri;
import android.provider.Settings;
import android.webkit.*;
import android.widget.*;
import android.text.InputType;
import android.view.WindowManager;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.util.*;
import java.util.concurrent.*;
import org.json.*;
public final class MissionGraphActivity extends FullscreenActivity {
 WebView web; CredentialVault vault; final ExecutorService worker=Executors.newSingleThreadExecutor(); boolean busy=false; String session="";
 static final Set<String> TOOLS=new HashSet<>(Arrays.asList("device_status","project_status","memory_graph","hardware_capabilities","rig_registry","resource_registry","github_head","runtime_inventory","npm_diagnostic","offline_media","offline_release","offline_history","offline_packages"));
 static final Set<String> APPS=new HashSet<>(Arrays.asList("com.termux","com.phlox.tvwebbrowser","org.smarttube.beta","org.videolan.vlc","dev.koolest","com.tvassist","dev.vodik7.tvquickactions","moe.shizuku.privileged.api","com.termux.boot","org.xbmc.kodi","org.jellyfin.androidtv","org.fdroid.fdroid","dev.imranr.obtainium"));
 @Override public void onCreate(Bundle b){super.onCreate(b);HostNotifications.initialize(this);vault=new CredentialVault(this);web=new WebView(this);web.setBackgroundColor(0xff080b19);WebSettings s=web.getSettings();s.setJavaScriptEnabled(true);s.setAllowFileAccess(false);s.setAllowContentAccess(false);s.setDomStorageEnabled(false);s.setMixedContentMode(WebSettings.MIXED_CONTENT_NEVER_ALLOW);s.setJavaScriptCanOpenWindowsAutomatically(false);s.setSupportMultipleWindows(false);
 web.addJavascriptInterface(new Bridge(),"EvoNative");
 web.setWebViewClient(new WebViewClient(){
 @Override public WebResourceResponse shouldInterceptRequest(WebView v,WebResourceRequest request){Uri u=request.getUrl();String p=u.getPath();if("https".equals(u.getScheme())&&"appassets.androidplatform.net".equals(u.getHost())&&p!=null&&Arrays.asList("/assets/mission-control.html","/assets/vendor/three.module.js","/assets/vendor/three.core.js").contains(p)){try{return new WebResourceResponse(p.endsWith(".js")?"text/javascript":"text/html","UTF-8",getAssets().open(p.substring(8)));}catch(Exception ignored){}}return new WebResourceResponse("text/plain","UTF-8",403,"Blocked",Collections.emptyMap(),new ByteArrayInputStream(new byte[0]));}
 @Override public boolean shouldOverrideUrlLoading(WebView v,WebResourceRequest r){Uri u=r.getUrl();if(r.isForMainFrame()&&"https".equals(u.getScheme())&&"github.com".equals(u.getHost()))open(new Intent(Intent.ACTION_VIEW,u));return true;}
 });setContentView(web);web.loadUrl("https://appassets.androidplatform.net/assets/mission-control.html?tv=1&memory3d=1"+(BuildConfig.FULL?"":"&lite=1"));}
 @Override protected void onResume(){super.onResume();if(web!=null)send("identity",identity());}
 void open(Intent i){try{startActivity(i);}catch(Exception e){toast("No compatible Android activity");}}
 void toast(String x){Toast.makeText(this,x,Toast.LENGTH_SHORT).show();}
 JSONObject identity(){JSONObject j=new JSONObject();try{long[] m=Diagnostics.memory(this);j.put("version",BuildConfig.VERSION_NAME).put("edition",BuildConfig.FULL?"Full":"Light").put("model",Build.MODEL).put("android",Build.VERSION.RELEASE).put("abi",Arrays.toString(Build.SUPPORTED_ABIS)).put("ram",m[1]).put("ramTotal",m[0]).put("storage",Diagnostics.freeMiB(this)).put("thermal",Diagnostics.thermal(this)).put("credential",vault!=null&&vault.has("github_read")).put("session",vault!=null&&vault.has("bridge_session"));JSONArray a=new JSONArray();for(String p:APPS){JSONObject x=new JSONObject().put("package",p);try{PackageInfo pi=getPackageManager().getPackageInfo(p,0);x.put("installed",true).put("enabled",pi.applicationInfo!=null&&pi.applicationInfo.enabled).put("version",pi.versionName);}catch(PackageManager.NameNotFoundException e){x.put("installed",false);}a.put(x);}j.put("apps",a);}catch(Exception ignored){}return j;}
 void send(String type,JSONObject j){if(web==null||isDestroyed())return;web.evaluateJavascript("window.evoReceive&&window.evoReceive("+JSONObject.quote(type)+","+JSONObject.quote(j.toString())+")",null);}
 void error(String type,String s){try{send(type,new JSONObject().put("error",s));}catch(Exception ignored){}}
 void launch(Class<?> cls){open(new Intent(this,cls));}
 void legacy(String page){open(new Intent(this,MainActivity.class).putExtra("legacy",true).putExtra("page",page));}
 class Bridge {
 @JavascriptInterface public void ready(){runOnUiThread(()->send("identity",identity()));}
 @JavascriptInterface public void action(String key){runOnUiThread(()->{switch(key){
 case "native_scan":case "native_fingerprint":case "native_history":nativeOp(key);break;case "engineering_console":launch(EngineeringConsole.class);break;case "pair":pairDialog();break;case "credential":credentialDialog();break;
 case "forget":new AlertDialog.Builder(MissionGraphActivity.this).setTitle("Clear saved GitHub credential?").setNegativeButton("Cancel",null).setPositiveButton("Clear",(a,b)->{vault.clear("github_read");send("identity",identity());}).show();break;
 case "disconnect":vault.clear("bridge_session");session="";send("identity",identity());break;
 case "scan":launch(DeviceIntelligenceActivity.class);break;
 case "installer":launch(ToolSetupActivity.class);break;
 case "update":open(new Intent(MissionGraphActivity.this,ToolSetupActivity.class).putExtra("check_saved",true));break;
 case "check":open(new Intent(MissionGraphActivity.this,ReleaseCheckActivity.class).putExtra("check_saved",true));break;
 case "home":open(new Intent("com.google.android.libraries.tv.smarthome.intent.action.OPEN_SMART_HOME").setPackage("com.google.android.apps.tv.dreamx"));break;
 case "notifications":open(new Intent("android.app.action.OPEN_NOTIFICATION_HANDLER_PANEL").setPackage("com.google.android.apps.tv.launcherx"));break;
 case "settings":open(new Intent(Settings.ACTION_SETTINGS));break;
 case "notification_settings":open(HostNotifications.settings(MissionGraphActivity.this));break;
 case "sample":legacy("Memory");break;case "terminal":legacy("Terminal");break;case "privacy":legacy("Privacy");break;case "legacy":legacy("Overview");break;
 default:if(key.startsWith("app:")&&APPS.contains(key.substring(4))){String p=key.substring(4);Intent i=getPackageManager().getLeanbackLaunchIntentForPackage(p);if(i==null)i=getPackageManager().getLaunchIntentForPackage(p);if(i!=null)open(i);else toast("Application not available");}break;
 }});}
 @JavascriptInterface public void tool(String name){if(TOOLS.contains(name))runOnUiThread(()->call(name));}
 }
 EditText secret(String hint,boolean numeric){EditText e=new EditText(this);e.setSingleLine(true);e.setHint(hint);e.setInputType(numeric?InputType.TYPE_CLASS_NUMBER|InputType.TYPE_NUMBER_VARIATION_PASSWORD:InputType.TYPE_CLASS_TEXT|InputType.TYPE_TEXT_VARIATION_PASSWORD);return e;}
 void credentialDialog(){EditText e=secret("Repository read token",false);AlertDialog dialog=new AlertDialog.Builder(this).setTitle("GitHub access vault").setMessage("Use a fine-grained token for this repository, Contents: Read-only. Encrypted locally with Android Keystore. No account password or signing key. Revoke at GitHub when needed.").setView(e).setNegativeButton("Cancel",null).setPositiveButton("Save",(a,b)->{String t=e.getText().toString().trim();e.setText("");if(!t.matches("[A-Za-z0-9_-]{10,512}")){toast("Invalid token format");return;}try{vault.put("github_read",t);send("identity",identity());toast("Credential encrypted; access not yet verified");}catch(Exception x){toast("Vault unavailable; credential not saved");}}).create();dialog.getWindow();dialog.setOnShowListener(x->{dialog.getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);});dialog.show();}
 void pairDialog(){EditText e=secret("Eight-digit local code",true);e.setFilters(new android.text.InputFilter[]{new android.text.InputFilter.LengthFilter(8)});AlertDialog dialog=new AlertDialog.Builder(this).setTitle("Connect local engine").setMessage("Generate a one-time pairing code in the authorized Termux bridge. The temporary session is encrypted on this device.").setView(e).setNegativeButton("Cancel",null).setPositiveButton("Connect",(a,b)->{String t=e.getText().toString();e.setText("");if(!t.matches("[0-9]{8}")){error("pair","Eight digits required");return;}pair(t);}).create();dialog.setOnShowListener(x->{dialog.getWindow().addFlags(WindowManager.LayoutParams.FLAG_SECURE);});dialog.show();}
 JSONObject post(String path,JSONObject body,String token)throws Exception{HttpURLConnection c=(HttpURLConnection)new URL("http://127.0.0.1:8765"+path).openConnection();c.setInstanceFollowRedirects(false);c.setConnectTimeout(3000);c.setReadTimeout(40000);c.setRequestMethod("POST");c.setDoOutput(true);c.setRequestProperty("Content-Type","application/json");if(!token.isEmpty())c.setRequestProperty("Authorization","Bearer "+token);try{try(OutputStream o=c.getOutputStream()){o.write(body.toString().getBytes(StandardCharsets.UTF_8));}int rc=c.getResponseCode();if(rc!=200)throw new IOException("Local bridge HTTP "+rc);try(InputStream in=c.getInputStream();ByteArrayOutputStream b=new ByteArrayOutputStream()){byte[] a=new byte[4096];int n;while((n=in.read(a))!=-1){if(b.size()+n>2000000)throw new IOException("Response limit");b.write(a,0,n);}return new JSONObject(new String(b.toByteArray(),StandardCharsets.UTF_8));}}finally{c.disconnect();}}
 JSONObject request(String method,JSONObject p)throws Exception{return new JSONObject().put("jsonrpc","2.0").put("id",1).put("method",method).put("params",p);}
 void pair(String code){if(busy)return;busy=true;worker.execute(()->{try{JSONObject r=post("/pair",new JSONObject().put("code",code),"");String t=r.getString("token");JSONObject init=post("/mcp",request("initialize",new JSONObject().put("protocolVersion","2025-06-18")),t);if(!init.has("result"))throw new IOException("Negotiation failed");int count=post("/mcp",request("tools/list",new JSONObject()),t).getJSONObject("result").getJSONArray("tools").length();vault.put("bridge_session",new JSONObject().put("token",t).put("expires",System.currentTimeMillis()+Math.min(28800,r.optLong("expires_in",28800))*1000L).toString());session=t;JSONObject out=new JSONObject().put("connected",true).put("tools",count);runOnUiThread(()->{busy=false;send("pair",out);send("identity",identity());});}catch(Exception e){runOnUiThread(()->{busy=false;error("pair","Pairing failed; check code and local service");});}});}
 void nativeOp(String name){if(busy){error(name,"Engine busy");return;}busy=true;worker.execute(()->{try(OfflineEngine db=new OfflineEngine(this)){JSONObject data=name.equals("native_scan")?db.scan():name.equals("native_fingerprint")?db.fingerprint():db.history();runOnUiThread(()->{busy=false;send(name,data);});}catch(Exception e){runOnUiThread(()->{busy=false;error(name,"Local operation failed: "+e.getClass().getSimpleName());});}});}
 void call(String name){if(busy){error(name,"Engine busy");return;}busy=true;worker.execute(()->{try{String record=vault.get("bridge_session");if(record.isEmpty())throw new IOException("Connect local engine first");JSONObject v=new JSONObject(record);if(v.getLong("expires")<System.currentTimeMillis()){vault.clear("bridge_session");throw new IOException("Session expired; pair again");}JSONObject p=new JSONObject().put("name",name).put("arguments",new JSONObject());JSONObject r=post("/mcp",request("tools/call",p),v.getString("token")).getJSONObject("result");String raw=r.getJSONArray("content").getJSONObject(0).getString("text");JSONObject out=r.optBoolean("isError")?new JSONObject().put("error",raw):new JSONObject(raw);runOnUiThread(()->{busy=false;send(name,out);});}catch(Exception e){String msg=e instanceof IOException?e.getMessage():"Local engine response unavailable";if(msg!=null&&msg.contains("HTTP 401"))vault.clear("bridge_session");runOnUiThread(()->{busy=false;error(name,msg);send("identity",identity());});}});}
 @Override protected void onDestroy(){worker.shutdownNow();if(web!=null){web.removeJavascriptInterface("EvoNative");web.destroy();web=null;}super.onDestroy();}
}
