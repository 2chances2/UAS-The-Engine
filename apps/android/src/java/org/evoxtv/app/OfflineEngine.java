package org.evoxtv.app;
import android.content.*;
import android.content.pm.*;
import android.database.Cursor;
import android.database.sqlite.*;
import android.os.*;
import android.hardware.display.DisplayManager;
import android.view.Display;
import java.io.*;
import java.security.MessageDigest;
import java.util.*;
import org.json.*;
final class OfflineEngine extends SQLiteOpenHelper {
 private final Context c;
 OfflineEngine(Context c){super(c.getApplicationContext(),"offline_engine.db",null,1);this.c=c.getApplicationContext();}
 @Override public void onCreate(SQLiteDatabase db){db.execSQL("CREATE TABLE receipts(id INTEGER PRIMARY KEY, observed INTEGER NOT NULL, version TEXT NOT NULL, operation TEXT NOT NULL, payload TEXT NOT NULL)");}
 @Override public void onUpgrade(SQLiteDatabase db,int old,int next){throw new IllegalStateException("Migration not defined");}
 JSONObject scan()throws Exception{
  long[] ram=Diagnostics.memory(c);JSONObject j=new JSONObject().put("status","PASS").put("source","Native Android APIs · offline").put("observed",System.currentTimeMillis()).put("version",BuildConfig.VERSION_NAME).put("device",Build.MANUFACTURER+" "+Build.MODEL).put("android",Build.VERSION.RELEASE+" / API "+Build.VERSION.SDK_INT).put("abi",Arrays.toString(Build.SUPPORTED_ABIS)).put("cores",Runtime.getRuntime().availableProcessors()).put("ram_available_mib",ram[1]).put("ram_total_mib",ram[0]).put("free_storage_mib",Diagnostics.freeMiB(c)).put("thermal_severity",Diagnostics.thermal(c));
  PackageManager p=c.getPackageManager();j.put("TV",p.hasSystemFeature(PackageManager.FEATURE_LEANBACK)).put("USB_host_declared",p.hasSystemFeature(PackageManager.FEATURE_USB_HOST)).put("PiP_declared",p.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE));
  DisplayManager dm=c.getSystemService(DisplayManager.class);Display dis=dm==null?null:dm.getDisplay(Display.DEFAULT_DISPLAY);if(dis!=null){Display.Mode m=dis.getMode();j.put("display",m.getPhysicalWidth()+" x "+m.getPhysicalHeight()+" @ "+Math.round(m.getRefreshRate())+" Hz");}
  ResolveInfo home=p.resolveActivity(new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME),PackageManager.MATCH_DEFAULT_ONLY);j.put("HOME_resolver",home==null||home.activityInfo==null?"Unresolved":home.activityInfo.packageName);
  JSONArray apps=new JSONArray();Set<String> seen=new TreeSet<>();for(ResolveInfo x:p.queryIntentActivities(new Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LEANBACK_LAUNCHER),0))if(x.activityInfo!=null)seen.add(x.activityInfo.packageName);for(String name:seen){try{PackageInfo pi=p.getPackageInfo(name,0);apps.put(new JSONObject().put("package",name).put("version",pi.versionName).put("enabled",pi.applicationInfo!=null&&pi.applicationInfo.enabled));}catch(Exception ignored){}}
  j.put("visible_TV_apps",apps.length()).put("apps",apps);
  JSONArray a=new JSONArray();if(ram[1]>=0&&ram[1]<256)a.put("Low available RAM; defer concurrent tools.");if(Diagnostics.freeMiB(c)<1024)a.put("Low storage; review downloads before installing tools.");if(Diagnostics.thermal(c)>2)a.put("Elevated thermal severity; defer workloads.");if(a.length()==0)a.put("No conservative RAM, storage or thermal threshold triggered. Performance is not certified.");if(!p.hasSystemFeature(PackageManager.FEATURE_PICTURE_IN_PICTURE))a.put("PiP not declared; avoid claiming native support.");a.put("Preserve stock launcher and recovery path; confirm app/service grants independently.");j.put("recommendations",a);
  save("native_scan",j);return j;
 }
 JSONObject fingerprint()throws Exception{
  File f=new File(c.getApplicationInfo().sourceDir);MessageDigest md=MessageDigest.getInstance("SHA-256");try(InputStream in=new FileInputStream(f)){byte[] b=new byte[65536];int n;while((n=in.read(b))!=-1)md.update(b,0,n);}
  StringBuilder hex=new StringBuilder();for(byte b:md.digest())hex.append(String.format(Locale.ROOT,"%02x",b&255));
  JSONObject j=new JSONObject().put("status","RECORDED").put("source","Installed APK bytes · offline").put("package",c.getPackageName()).put("version",BuildConfig.VERSION_NAME).put("bytes",f.length()).put("sha256",hex.toString()).put("qualification","Fingerprint only; compare against trusted release manifest.");save("native_fingerprint",j);return j;
 }
 private void save(String name,JSONObject j)throws Exception{
  ContentValues v=new ContentValues();v.put("observed",System.currentTimeMillis());v.put("version",BuildConfig.VERSION_NAME);v.put("operation",name);v.put("payload",j.toString());getWritableDatabase().insertOrThrow("receipts",null,v);
 }
 JSONObject history()throws Exception{
  JSONArray rows=new JSONArray();long n=0;SQLiteDatabase db=getReadableDatabase();try(Cursor count=db.rawQuery("SELECT COUNT(*) FROM receipts",null)){if(count.moveToFirst())n=count.getLong(0);}
  try(Cursor q=db.rawQuery("SELECT id,observed,version,operation,payload FROM receipts ORDER BY id DESC LIMIT 20",null)){while(q.moveToNext()){JSONObject p=new JSONObject(q.getString(4));rows.put(new JSONObject().put("id",q.getLong(0)).put("observed",q.getLong(1)).put("version",q.getString(2)).put("operation",q.getString(3)).put("status",p.optString("status","RECORDED")));}}
  return new JSONObject().put("status","PASS").put("source","Local SQLite evidence").put("count",n).put("receipts",rows);
 }
}

