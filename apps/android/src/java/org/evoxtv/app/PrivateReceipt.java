package org.evoxtv.app;

import android.content.*;
import android.content.pm.PackageInfo;
import android.os.Build;
import android.database.Cursor;
import android.net.Uri;
import android.util.Base64;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.text.SimpleDateFormat;
import java.util.*;
import org.json.*;

final class PrivateReceipt {
 static final String API="https://api.github.com/repos/2chances2/UAS-The-Engine/contents/";
 static final Set<String> OPS=new HashSet<>(Arrays.asList("native_scan","native_fingerprint","workflow_scan","workflow_catalog","workflow_access","workflow_fingerprint","workflow_storage","workflow_complete","monitor_catalog"));
 static final Set<String> STATES=new HashSet<>(Arrays.asList("PASS","FAILED","PARTIAL","RECORDED","UNKNOWN"));
 static byte[] read(InputStream in,int max)throws Exception{try(InputStream i=in;ByteArrayOutputStream b=new ByteArrayOutputStream()){byte[] a=new byte[8192];int n;while((n=i.read(a))!=-1){if(b.size()+n>max)throw new IOException("Size limit");b.write(a,0,n);}return b.toByteArray();}}
 static String hex(byte[] a)throws Exception{StringBuilder s=new StringBuilder();for(byte b:MessageDigest.getInstance("SHA-256").digest(a))s.append(String.format(Locale.ROOT,"%02x",b&255));return s.toString();}
 static JSONObject bundle(Context c)throws Exception{return new JSONObject(new String(read(c.getAssets().open("offline-runtime-manifest.json"),131072),StandardCharsets.UTF_8));}
 static String verifyRuntime(Context c)throws Exception{
  JSONObject m=bundle(c);MessageDigest md=MessageDigest.getInstance("SHA-256");long total=0;try(InputStream in=c.getAssets().open("offline-runtime-arm.zip")){byte[] b=new byte[131072];int n;while((n=in.read(b))!=-1){md.update(b,0,n);total+=n;}}
  StringBuilder h=new StringBuilder();for(byte v:md.digest())h.append(String.format(Locale.ROOT,"%02x",v&255));
  if(total!=m.getLong("archive_bytes")||!h.toString().equals(m.getString("archive_sha256")))throw new IOException("Runtime checksum mismatch");
  return "PASS · "+m.getJSONArray("packages").length()+" ARM/all package archives · "+total+" bytes · verified offline. Execution requires a compatible, authorized Termux installation; no silent install.";
 }
 static void exportRuntime(Context c,Uri u)throws Exception{
  verifyRuntime(c);
  try(InputStream in=c.getAssets().open("offline-runtime-arm.zip");OutputStream out=c.getContentResolver().openOutputStream(u,"w")){if(out==null)throw new IOException("Destination unavailable");byte[] b=new byte[131072];int n;while((n=in.read(b))!=-1)out.write(b,0,n);}
 }
 static JSONObject select(JSONObject from,String... names)throws Exception{JSONObject out=new JSONObject();for(String k:names)if(from.has(k))out.put(k,from.get(k));return out;}
 static JSONObject create(Context c)throws Exception{
  JSONObject scan,cat,fp,history;
  try(OfflineEngine db=new OfflineEngine(c)){scan=db.scan();cat=EngineeringCatalog.match(c);fp=db.fingerprint();history=db.history();}
  PackageInfo pkg=c.getPackageManager().getPackageInfo(c.getPackageName(),0);
  JSONObject receipt=new JSONObject().put("schema","evoxtv.engineering.v1").put("observed_utc_ms",System.currentTimeMillis()).put("edition",BuildConfig.FULL?"full":"lite").put("package",c.getPackageName()).put("version",BuildConfig.VERSION_NAME).put("version_code",Build.VERSION.SDK_INT>=28?pkg.getLongVersionCode():pkg.versionCode);
  receipt.put("device",select(scan,"device","android","abi","cores","ram_available_mib","ram_total_mib","free_storage_mib","thermal_severity","TV","USB_host_declared","PiP_declared","display","kernel","security_patch","build_id","build_type","bootloader_version"));
  receipt.put("catalog",select(cat,"source_commit","catalog_devices","catalog_documents","catalog_sha256","reference_candidates","brand_catalog_count","manufacturer","model","device","board","hardware","sdk"));
  receipt.put("installed_apk",select(fp,"bytes","sha256","version"));
  receipt.put("access",AccessInventory.scan(c).getJSONArray("permissions"));
  receipt.put("configuration",new JSONObject().put("monitor_enabled",SampleJob.enabled(c)).put("monitor_status",SampleJob.state(c)).put("local_only_default",true).put("data_bytes",EngineeringConsole.size(c.getFilesDir(),0)).put("cache_bytes",EngineeringConsole.size(c.getCacheDir(),0)));
  JSONObject runtime=bundle(c);receipt.put("runtime",new JSONObject().put("package_count",runtime.getJSONArray("packages").length()).put("archive_sha256",runtime.getString("archive_sha256")).put("archive_bytes",runtime.getLong("archive_bytes")).put("execution",runtime.getString("execution")));
  JSONArray out=new JSONArray();JSONArray records=history.getJSONArray("receipts");for(int i=0;i<records.length();i++){JSONObject r=records.getJSONObject(i);String op=r.optString("operation"),state=r.optString("status");if(OPS.contains(op)&&STATES.contains(state))out.put(new JSONObject().put("operation",op).put("status",state).put("observed",r.optLong("observed")));}
  receipt.put("app_operation_log",out).put("privacy","No account data, personal app list, notifications, raw logcat, network identifiers, device serials, credentials, or arbitrary log messages. Historical raw payloads are never exported.");
  return receipt;
 }
 static synchronized File enqueue(Context c,JSONObject receipt)throws Exception{
  byte[] data=receipt.toString(2).getBytes(StandardCharsets.UTF_8);if(data.length>65536)throw new IOException("Receipt too large");
  File dir=new File(c.getFilesDir(),"review-outbox");if(!dir.isDirectory()&&!dir.mkdirs())throw new IOException("Outbox unavailable");
  File f=new File(dir,hex(data)+".json");if(f.exists())return f;
  File[] pending=dir.listFiles((x,n)->n.endsWith(".json"));if(pending!=null&&pending.length>=100)throw new IOException("Outbox full; review pending receipts");
  File tmp=File.createTempFile("receipt-",".tmp",dir);try{try(FileOutputStream o=new FileOutputStream(tmp)){o.write(data);o.getFD().sync();}if(!tmp.renameTo(f))throw new IOException("Outbox write failed");return f;}finally{tmp.delete();}
 }
 static String path(File f)throws Exception{
  byte[] data=read(new FileInputStream(f),65536);if(!f.getName().equals(hex(data)+".json"))throw new IOException("Receipt integrity mismatch");JSONObject j=new JSONObject(new String(data,StandardCharsets.UTF_8));
  if(!"evoxtv.engineering.v1".equals(j.optString("schema")))throw new IOException("Invalid schema");
  SimpleDateFormat d=new SimpleDateFormat("yyyy-MM-dd",Locale.ROOT);d.setTimeZone(TimeZone.getTimeZone("UTC"));return "telemetry/v1/"+d.format(new Date(j.getLong("observed_utc_ms")))+"/"+f.getName();
 }
 static HttpURLConnection request(String method,String path,String token)throws Exception{
  if(!path.matches("telemetry/v1/[0-9]{4}-[0-9]{2}-[0-9]{2}/[a-f0-9]{64}\\.json"))throw new IOException("Invalid sync path");
  HttpURLConnection c=(HttpURLConnection)new URL(API+path).openConnection();c.setInstanceFollowRedirects(false);c.setConnectTimeout(10000);c.setReadTimeout(15000);c.setRequestMethod(method);c.setRequestProperty("Accept","application/vnd.github+json");c.setRequestProperty("Authorization","Bearer "+token);c.setRequestProperty("User-Agent","EvoXTV-Engineering");return c;
 }
 static String sync(Context c,File f,String token)throws Exception{
  byte[] data=read(new FileInputStream(f),65536);String path=path(f);HttpURLConnection conn=request("PUT",path,token);int code;
  try{conn.setDoOutput(true);conn.setRequestProperty("Content-Type","application/json");byte[] payload=new JSONObject().put("message","Record privacy-reviewed EvoXTV engineering receipt").put("branch","main").put("content",Base64.encodeToString(data,Base64.NO_WRAP)).toString().getBytes(StandardCharsets.UTF_8);try(OutputStream o=conn.getOutputStream()){o.write(payload);}code=conn.getResponseCode();}finally{conn.disconnect();}
  if(code!=201){
   if(code!=422&&code!=409)throw new IOException("GitHub HTTP "+code+"; receipt retained");
   conn=request("GET",path+"",token);try{if(conn.getResponseCode()!=200)throw new IOException("GitHub conflict; receipt retained");JSONObject obj=new JSONObject(new String(read(conn.getInputStream(),131072),StandardCharsets.UTF_8));byte[] prior=Base64.decode(obj.getString("content"),Base64.DEFAULT);if(!Arrays.equals(data,prior))throw new IOException("Remote content differs; receipt retained");}finally{conn.disconnect();}
  }
  File done=new File(c.getFilesDir(),"synced-receipts");if(!done.isDirectory()&&!done.mkdirs())throw new IOException("Local receipt state unavailable");File target=new File(done,f.getName());if(!f.renameTo(target)&&!target.isFile())throw new IOException("Remote verified; local state not updated");
  return "SYNCED · "+path;
 }
}
