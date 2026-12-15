package org.evoxtv.app;
import android.app.*;
import android.content.*;
import android.content.pm.*;
import android.os.*;
import android.provider.Settings;
import org.json.*;
final class AccessInventory {
 static JSONObject row(String name,String state,String action)throws Exception{return new JSONObject().put("name",name).put("state",state).put("action",action);}
 static JSONObject scan(Context c)throws Exception{
  JSONArray a=new JSONArray();PackageManager pm=c.getPackageManager();PackageInfo p=pm.getPackageInfo(c.getPackageName(),PackageManager.GET_PERMISSIONS);
  if(p.requestedPermissions!=null)for(String n:p.requestedPermissions)a.put(row(n,n.equals("android.permission.POST_NOTIFICATIONS")&&Build.VERSION.SDK_INT<33?"NOT_APPLICABLE_ON_THIS_API":n.equals("android.permission.REQUEST_INSTALL_PACKAGES")?(pm.canRequestPackageInstalls()?"APPROVED_IN_SETTINGS":"USER_APPROVAL_REQUIRED"):c.checkSelfPermission(n)==PackageManager.PERMISSION_GRANTED?"GRANTED":"NOT_GRANTED","Android manifest permission"));
  a.put(row("Install APKs",pm.canRequestPackageInstalls()?"GRANTED":"USER_APPROVAL_REQUIRED","Android install unknown apps settings"));
  a.put(row("Notifications",HostNotifications.status(c),"Android notification settings"));
  a.put(row("ADB debugging",Settings.Global.getInt(c.getContentResolver(),Settings.Global.ADB_ENABLED,0)==1?"SETTING_ENABLED; HOST AUTHORIZATION UNVERIFIED":"SETTING_DISABLED_OR_UNAVAILABLE","Developer options and physical host confirmation"));
  boolean shizuku;try{pm.getPackageInfo("moe.shizuku.privileged.api",0);shizuku=true;}catch(Exception e){shizuku=false;}
  a.put(row("Shizuku",shizuku?"INSTALLED; SERVICE GRANT UNVERIFIED":"NOT_DETECTED","Open Shizuku and approve supported access"));
  a.put(row("Accessibility", "NOT_REQUESTED","Only enable a service when its function requires it"));
  a.put(row("Screen overlay",Settings.canDrawOverlays(c)?"GRANTED":"NOT_GRANTED","Not required for local diagnostics"));
  a.put(row("Shared files","USER_SELECTION_REQUIRED","Android file picker; scoped storage"));
  a.put(row("Root / signature permissions","UNAVAILABLE_TO_NORMAL_APK","No bypass or blanket grants"));
  a.put(row("Firmware / bootloader","NOT_AUTHORIZED","No protected partition writes"));
  return new JSONObject().put("status","PASS").put("permissions",a);
 }
}

