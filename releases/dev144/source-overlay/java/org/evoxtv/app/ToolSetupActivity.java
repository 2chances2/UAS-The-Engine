package org.evoxtv.app;
import android.app.*;
import android.content.*;
import android.content.pm.*;
import android.graphics.Color;
import android.net.Uri;
import android.os.*;
import android.provider.Settings;
import android.text.InputType;
import android.widget.*;
import java.io.*;
import java.net.*;
import java.security.*;
import java.util.*;
import java.util.concurrent.*;
import org.json.*;

public final class ToolSetupActivity extends FullscreenActivity {
 static final String API="https://api.github.com/repos/2chances2/UAS-The-Engine/";
 static final String MIME="application/vnd.android.package-archive";
 static final long MAX=768L*1024*1024;
 final ExecutorService worker=Executors.newSingleThreadExecutor();
 TextView status; Button install; File staged; boolean busy;
 int dp(int n){return Math.round(n*getResources().getDisplayMetrics().density);}
 TextView text(String s,int size){TextView t=new TextView(this);t.setText(s);t.setTextSize(size);t.setTextColor(0xfff4f6ff);t.setPadding(0,dp(6),0,dp(6));return t;}
 Button btn(String s,Runnable r){Button b=new Button(this);b.setAllCaps(false);b.setText(s);b.setMinHeight(dp(48));b.setOnClickListener(v->r.run());return b;}
 @Override public void onCreate(Bundle b){super.onCreate(b);LinearLayout l=new LinearLayout(this);l.setOrientation(1);l.setPadding(dp(20),dp(10),dp(20),dp(10));l.setBackgroundColor(0xff080b19);l.addView(text("EvoXTV / Installation & setup",25));l.addView(text("Verify source, package and signature before Android installation. No silent installs.",15));
 l.addView(btn("Check and download EvoXTV update",()->savedUpdate()));
 l.addView(btn("GitHub release access · save / revoke",()->token()));
 l.addView(btn("Prepare TV Bro 3.2.0 (verified upstream)",()->job(()->stage("https://github.com/truefedex/tv-bro/releases/download/v3.2.0/tvbro-3.2.0-generic-geckoExcluded.apk","","4e610697825f57b468c5da13a66b9473411d0a39282d2cf4759ca475613de510","com.phlox.tvwebbrowser",false))));
 l.addView(btn("Prepare APK from HTTPS + SHA-256",()->custom()));
 l.addView(btn("Prepare local EvoXTV update (USB / files)",()->localPicker()));
 l.addView(btn("Review installed tools and settings",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));
 l.addView(btn("Allow installs from EvoXTV (Android settings)",()->open(new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,Uri.parse("package:"+getPackageName())))));
 install=btn("Review installation in Android",()->install());install.setEnabled(false);l.addView(install);
 l.addView(btn("Back",()->finish()));status=text("Choose a source. Verified downloads are staged in private app storage.",16);l.addView(status);ScrollView s=new ScrollView(this);s.addView(l);setContentView(s);if(getIntent().getBooleanExtra("check_saved",false))l.post(()->savedUpdate());}
 interface Work {String run()throws Exception;}
 void job(Work w){if(busy)return;busy=true;staged=null;install.setEnabled(false);status.setText("Checking source and APK integrity…");worker.execute(()->{String result;try{result=w.run();}catch(Exception e){result="Not prepared: "+e.getMessage();staged=null;}final String s=result;runOnUiThread(()->{if(isDestroyed())return;busy=false;status.setText(s);install.setEnabled(staged!=null);});});}
 void open(Intent i){try{startActivity(i);}catch(Exception e){status.setText("Android activity unavailable: "+e.getClass().getSimpleName());}}
 void savedUpdate(){try{String token=new CredentialVault(this).get("github_read");if(token.isEmpty()){token();return;}job(()->update(token));}catch(Exception e){status.setText("Saved credential unavailable; use one-time access.");}}
 void token(){EditText x=new EditText(this);x.setSingleLine(true);x.setInputType(InputType.TYPE_CLASS_TEXT|InputType.TYPE_TEXT_VARIATION_PASSWORD);x.setHint("Repository-scoped read token");CheckBox remember=new CheckBox(this);remember.setText("Remember encrypted on this TV");remember.setChecked(true);LinearLayout l=new LinearLayout(this);l.setOrientation(1);l.addView(x);l.addView(remember);CredentialVault v=new CredentialVault(this);AlertDialog d=new AlertDialog.Builder(this).setTitle("GitHub release access").setMessage((v.has("github_read")?"Saved credential present. ":"No saved credential in this edition. ")+"Only use a read-only token scoped to UAS-The-Engine. Never included in logs.").setView(l).setNegativeButton("Cancel",null).setNeutralButton("Revoke saved",(a,b)->{v.clear("github_read");status.setText("Saved release credential revoked locally.");}).setPositiveButton("Check",(a,b)->{String t=x.getText().toString().trim();x.setText("");if(!t.matches("[A-Za-z0-9_-]{10,512}")){status.setText("Invalid credential format.");return;}boolean save=remember.isChecked();job(()->{String result=update(t);if(save)v.put("github_read",t);return result+(save?"\nEncrypted release credential saved.":"");});}).create();d.setOnShowListener(a->d.getWindow().addFlags(android.view.WindowManager.LayoutParams.FLAG_SECURE));d.show();}
 void custom(){LinearLayout l=new LinearLayout(this);l.setOrientation(1);EditText u=new EditText(this),h=new EditText(this),p=new EditText(this);u.setHint("Official HTTPS APK URL");h.setHint("Expected SHA-256 (64 hex characters)");p.setHint("Expected Android package ID");l.addView(u);l.addView(h);l.addView(p);new AlertDialog.Builder(this).setTitle("Prepare trusted APK").setMessage("Use a trusted developer source and independently obtained checksum.").setView(l).setNegativeButton("Cancel",null).setPositiveButton("Verify and download",(a,b)->{String url=u.getText().toString().trim(),hash=h.getText().toString().trim().toLowerCase(Locale.ROOT),pkg=p.getText().toString().trim();if(!hash.matches("[0-9a-f]{64}")||!pkg.matches("[A-Za-z][A-Za-z0-9_]*(\\.[A-Za-z][A-Za-z0-9_]*)+")){status.setText("A valid SHA-256 and package ID are required.");return;}job(()->stage(url,"",hash,pkg,false));}).show();}
 HttpURLConnection connection(String address,String token,String accept)throws Exception{URL u=new URL(address);for(int i=0;i<6;i++){if(!"https".equals(u.getProtocol())||u.getUserInfo()!=null)throw new IOException("HTTPS source required");HttpURLConnection c=(HttpURLConnection)u.openConnection();c.setInstanceFollowRedirects(false);c.setConnectTimeout(12000);c.setReadTimeout(20000);c.setRequestProperty("User-Agent","EvoXTV");c.setRequestProperty("Accept",accept);if(i==0&&u.getHost().equals("api.github.com")&&!token.isEmpty())c.setRequestProperty("Authorization","Bearer "+token);int code=c.getResponseCode();if(code==200)return c;if(code>=300&&code<400){String next=c.getHeaderField("Location");c.disconnect();if(next==null)throw new IOException("Missing redirect");u=new URL(u,next);continue;}c.disconnect();throw new IOException("HTTP "+code+(code==404?" (private or unavailable source)":""));}throw new IOException("Redirect limit");}
 byte[] read(String address,String token)throws Exception{HttpURLConnection c=connection(address,token,"application/vnd.github+json");try(InputStream in=c.getInputStream();ByteArrayOutputStream out=new ByteArrayOutputStream()){byte[] b=new byte[8192];int n;while((n=in.read(b))!=-1){if(out.size()+n>2000000)throw new IOException("Metadata size limit");out.write(b,0,n);}return out.toByteArray();}finally{c.disconnect();}}
 String update(String token)throws Exception{JSONArray a=new JSONArray(new String(read(API+"releases?per_page=30",token),java.nio.charset.StandardCharsets.UTF_8));int[] local=ReleaseCheckActivity.version(BuildConfig.VERSION_NAME),best=local;JSONObject asset=null;String tag="";String edition=BuildConfig.FULL?"full":"light";for(int i=0;i<a.length();i++){JSONObject r=a.getJSONObject(i);String t=r.optString("tag_name");int[] v=ReleaseCheckActivity.version(t);if(v==null||r.optBoolean("draft")||!r.optBoolean("prerelease")||ReleaseCheckActivity.cmp(v,best)<=0)continue;JSONArray z=r.optJSONArray("assets");if(z==null)continue;for(int j=0;j<z.length();j++){JSONObject f=z.getJSONObject(j);String name=f.optString("name"),hash=f.optString("digest");if(name.contains("-"+edition+"-")&&name.endsWith(".apk")&&hash.matches("sha256:[0-9a-f]{64}")){asset=f;best=v;tag=t;break;}}}if(asset==null)return "No newer eligible alpha APK with a verified release digest was found.";return stage(API+"releases/assets/"+asset.getLong("id"),token,asset.getString("digest").substring(7),getPackageName(),true);}
 String stage(String url,String token,String expected,String pkg,boolean update)throws Exception{File dir=new File(getCacheDir(),"verified");if(!dir.exists()&&!dir.mkdirs())throw new IOException("Cache unavailable");if(dir.getUsableSpace()<MAX+512L*1024*1024)throw new IOException("Insufficient free storage; preserve system reserve");File f=new File(dir,"pending.apk");MessageDigest hash=MessageDigest.getInstance("SHA-256");HttpURLConnection c=connection(url,token,"application/octet-stream");try(InputStream in=c.getInputStream();FileOutputStream out=new FileOutputStream(f)){byte[] b=new byte[32768];long size=0;int n;while((n=in.read(b))!=-1){size+=n;if(size>MAX)throw new IOException("APK exceeds 768 MiB safety limit");hash.update(b,0,n);out.write(b,0,n);}out.getFD().sync();}catch(Exception e){f.delete();throw e;}finally{c.disconnect();}
 StringBuilder hex=new StringBuilder();for(byte b:hash.digest())hex.append(String.format(Locale.ROOT,"%02x",b&255));if(!expected.equals(hex.toString())){f.delete();throw new IOException("SHA-256 mismatch");}PackageManager pm=getPackageManager();PackageInfo a=pm.getPackageArchiveInfo(f.getAbsolutePath(),PackageManager.GET_SIGNATURES);if(a==null||!pkg.equals(a.packageName)||a.signatures==null||a.signatures.length==0){f.delete();throw new IOException("Package identity or signature unavailable");}String comparison="New package; Android will validate signature.";try{PackageInfo old=pm.getPackageInfo(pkg,PackageManager.GET_SIGNATURES);Set<android.content.pm.Signature> one=new HashSet<>(Arrays.asList(old.signatures)),two=new HashSet<>(Arrays.asList(a.signatures));if(!one.equals(two))throw new IOException("Installed signing certificate differs");if(a.versionCode<old.versionCode||update&&a.versionCode<=old.versionCode)throw new IOException("Not an eligible upgrade");comparison="Installed certificate matches; installed version "+old.versionName;}catch(PackageManager.NameNotFoundException e){if(update)throw new IOException("Installed edition not found");}
 File dest=new File(dir,"staged.apk");if(dest.exists()&&!dest.delete())throw new IOException("Cannot clear old stage");if(!f.renameTo(dest))throw new IOException("Cannot finalize stage");staged=dest;return "Verified APK ready for review\n"+a.packageName+" · "+a.versionName+"\nSHA-256 "+expected+"\n"+comparison+"\nAndroid confirmation required.";}
 void localPicker(){
  if(busy)return;
  try{startActivityForResult(new Intent(Intent.ACTION_OPEN_DOCUMENT).addCategory(Intent.CATEGORY_OPENABLE).setType("*/*").addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),1441);}
  catch(Exception e){status.setText("Android file picker unavailable on this TV");}
 }
 @Override protected void onActivityResult(int request,int result,Intent data){
  super.onActivityResult(request,result,data);
  if(request!=1441||result!=RESULT_OK||data==null||data.getData()==null)return;
  Uri selected=data.getData();if(!"content".equals(selected.getScheme())){status.setText("Select an APK using the Android file picker");return;}
  EditText hash=new EditText(this);hash.setSingleLine(true);hash.setHint("Expected release SHA-256");
  new AlertDialog.Builder(this).setTitle("Verify local EvoXTV update").setMessage("Use the checksum from a trusted EvoXTV release. Only the same edition, matching signer and a newer version will be accepted. Android installation approval is still required.").setView(hash).setNegativeButton("Cancel",null).setPositiveButton("Verify",(a,b)->{
   String expected=hash.getText().toString().trim().toLowerCase(Locale.ROOT);if(!expected.matches("[0-9a-f]{64}")){status.setText("Valid release SHA-256 required");return;}job(()->stageLocal(selected,expected));
  }).show();
 }
 String stageLocal(Uri uri,String expected)throws Exception{
  File dir=new File(getCacheDir(),"verified");if(!dir.isDirectory()&&!dir.mkdirs())throw new IOException("Cache unavailable");
  if(dir.getUsableSpace()<MAX+512L*1024*1024)throw new IOException("Insufficient free storage; preserve system reserve");
  File f=new File(dir,"pending-local.apk");MessageDigest hash=MessageDigest.getInstance("SHA-256");
  try{
   try(InputStream in=getContentResolver().openInputStream(uri);FileOutputStream out=new FileOutputStream(f)){
    if(in==null)throw new IOException("Selected file unavailable");byte[] block=new byte[131072];int n;long size=0;
    while((n=in.read(block))!=-1){if(Thread.currentThread().isInterrupted())throw new IOException("Cancelled");size+=n;if(size>MAX)throw new IOException("APK exceeds safety limit");hash.update(block,0,n);out.write(block,0,n);}out.getFD().sync();
   }
   StringBuilder hex=new StringBuilder();for(byte x:hash.digest())hex.append(String.format(Locale.ROOT,"%02x",x&255));if(!expected.equals(hex.toString()))throw new IOException("SHA-256 mismatch");
   PackageManager pm=getPackageManager();PackageInfo incoming=pm.getPackageArchiveInfo(f.getAbsolutePath(),PackageManager.GET_SIGNATURES);PackageInfo current=pm.getPackageInfo(getPackageName(),PackageManager.GET_SIGNATURES);
   if(incoming==null||!getPackageName().equals(incoming.packageName)||incoming.signatures==null||current.signatures==null||incoming.signatures.length==0||!new HashSet<>(Arrays.asList(incoming.signatures)).equals(new HashSet<>(Arrays.asList(current.signatures))))throw new IOException("Edition or signing certificate mismatch");
   long incomingCode=Build.VERSION.SDK_INT>=28?incoming.getLongVersionCode():incoming.versionCode;long currentCode=Build.VERSION.SDK_INT>=28?current.getLongVersionCode():current.versionCode;
   if(incomingCode<=currentCode)throw new IOException("Selected APK is not a newer version");
   File dest=new File(dir,"staged.apk");if(dest.exists()&&!dest.delete())throw new IOException("Cannot clear prior stage");if(!f.renameTo(dest))throw new IOException("Cannot finalize stage");staged=dest;
   return "Local update verified · "+incoming.versionName+"\nSHA-256 "+expected+"\nMatching edition and signer. Android confirmation required.";
  }finally{if(f.exists())f.delete();}
 }
 void install(){if(staged==null||!staged.isFile())return;if(!getPackageManager().canRequestPackageInstalls()){status.setText("Enable installs from EvoXTV in Android settings, then return and select Review installation.");return;}Uri u=Uri.parse("content://"+getPackageName()+".verified/staged.apk");Intent i=new Intent(Intent.ACTION_VIEW).setDataAndType(u,MIME).addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);i.setClipData(ClipData.newRawUri("Verified APK",u));open(i);}
 @Override protected void onDestroy(){worker.shutdownNow();super.onDestroy();}
}

