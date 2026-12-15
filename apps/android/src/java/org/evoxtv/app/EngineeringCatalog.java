package org.evoxtv.app;
import android.content.*;
import android.database.Cursor;
import android.database.sqlite.*;
import android.os.Build;
import java.io.*;
import java.security.MessageDigest;
import java.util.*;
import org.json.*;
final class EngineeringCatalog {
 static final String HASH="e0a9c7f933f7e72c283feea6d3888d810ad84a1f564f05592a2cdf00390c1db1";
 static String sha(File f)throws Exception{MessageDigest m=MessageDigest.getInstance("SHA-256");try(InputStream in=new FileInputStream(f)){byte[] b=new byte[65536];int n;while((n=in.read(b))!=-1)m.update(b,0,n);}StringBuilder s=new StringBuilder();for(byte v:m.digest())s.append(String.format(Locale.ROOT,"%02x",v&255));return s.toString();}
 static synchronized File install(Context c)throws Exception{File f=new File(c.getFilesDir(),"engineering-catalog-"+HASH.substring(0,12)+".sqlite");if(f.isFile()&&sha(f).equals(HASH))return f;File tmp=File.createTempFile("catalog-", ".tmp",c.getFilesDir());try{try(InputStream in=c.getAssets().open("engineering-catalog.sqlite");FileOutputStream out=new FileOutputStream(tmp)){byte[] b=new byte[65536];int n;while((n=in.read(b))!=-1)out.write(b,0,n);out.getFD().sync();}if(!sha(tmp).equals(HASH))throw new IOException("Catalog integrity mismatch");if(!tmp.renameTo(f))throw new IOException("Catalog install failed");return f;}finally{if(tmp.exists())tmp.delete();}}
 static String value(SQLiteDatabase db,String q,String[] a){try(Cursor c=db.rawQuery(q,a)){return c.moveToFirst()?c.getString(0):"";}}
 static JSONObject match(Context c)throws Exception{
  File f=install(c);try(SQLiteDatabase db=SQLiteDatabase.openDatabase(f.getPath(),null,SQLiteDatabase.OPEN_READONLY)){
   JSONObject j=new JSONObject().put("status","PASS").put("source","Embedded verified SQLite catalog").put("source_commit",value(db,"SELECT value FROM metadata WHERE key='source_commit'",null)).put("catalog_devices",Integer.parseInt(value(db,"SELECT count(*) FROM devices",null))).put("catalog_documents",Integer.parseInt(value(db,"SELECT count(*) FROM documents",null))).put("catalog_sha256",HASH).put("manufacturer",Build.MANUFACTURER).put("model",Build.MODEL).put("device",Build.DEVICE).put("board",Build.BOARD).put("hardware",Build.HARDWARE).put("sdk",Build.VERSION.SDK_INT);
   JSONArray candidates=new JSONArray();try(Cursor r=db.rawQuery("SELECT id,model,device,board,platform,sdk,qualification FROM refs WHERE lower(brand)=lower(?)",new String[]{Build.MANUFACTURER})){while(r.moveToNext()){boolean dev=Build.DEVICE.equalsIgnoreCase(r.getString(2)),board=Build.BOARD.equalsIgnoreCase(r.getString(3)),platform=Build.HARDWARE.equalsIgnoreCase(r.getString(4)),sdk=Build.VERSION.SDK_INT==r.getInt(5),model=Build.MODEL.equalsIgnoreCase(r.getString(1));int score=(dev?1:0)+(board?1:0)+(platform?1:0)+(sdk?1:0)+(model?1:0);candidates.put(new JSONObject().put("id",r.getString(0)).put("reference_model",r.getString(1)).put("matches",score).put("fields",5).put("device_match",dev).put("board_match",board).put("platform_match",platform).put("sdk_match",sdk).put("commercial_model_match",model).put("qualification",dev&&board&&sdk?"REFERENCE_CANDIDATE_NOT_CERTIFIED":"UNCONFIRMED"));}}
   j.put("reference_candidates",candidates).put("brand_catalog_count",Integer.parseInt(value(db,"SELECT count(*) FROM devices WHERE lower(brand)=lower(?)",new String[]{Build.MANUFACTURER}))).put("limit","Catalog matches are not firmware, panel or hardware certification.");return j;
  }
 }
}

