package org.evoxtv.app;
import android.app.ActivityManager;
import android.content.Context;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.PowerManager;
import android.os.StatFs;
import android.os.Process;
import java.io.File;
import java.util.Locale;
final class Diagnostics {
    static long[] memory(Context c) {
        ActivityManager a=(ActivityManager)c.getSystemService(Context.ACTIVITY_SERVICE);
        if(a==null)return new long[]{-1,-1};
        ActivityManager.MemoryInfo m=new ActivityManager.MemoryInfo();a.getMemoryInfo(m);
        return new long[]{m.totalMem/1048576L,m.availMem/1048576L};
    }
    static long freeMiB(Context c){return new StatFs(c.getFilesDir().getPath()).getAvailableBytes()/1048576L;}
    static int thermal(Context c){
        PowerManager p=(PowerManager)c.getSystemService(Context.POWER_SERVICE);
        return Build.VERSION.SDK_INT>=29&&p!=null?p.getCurrentThermalStatus():-1;
    }
    static String installed(Context c,String p){
        try{c.getPackageManager().getPackageInfo(p,0);return "Installed; privilege or service not verified";}
        catch(PackageManager.NameNotFoundException e){return "Not visible or absent";}
    }
    static String rootCandidate(){
        for(String s:new String[]{"/system/bin/su","/system/xbin/su","/sbin/su"})if(new File(s).exists())return "Path observed; no superuser execution or grant";
        return "No su found at checked paths; not proof of root absence";
    }
    static String command(Context c,String request){
        if(request==null||request.length()>80)return "Unsupported command";
        switch(request.trim().toLowerCase(Locale.ROOT)){
            case "help":return "help | status | memory | storage | cpu | thermal | adb | root | shizuku | kernel";
            case "status":return "App sandbox UID (local only): "+Process.myUid()+"; Android API "+Build.VERSION.SDK_INT;
            case "memory":long[] m=memory(c);return m[0]+" MiB total / "+m[1]+" MiB available";
            case "storage":return freeMiB(c)+" MiB available";
            case "cpu":return Runtime.getRuntime().availableProcessors()+" available cores; own process CPU "+Process.getElapsedCpuTime()+" ms; system utilization not measured";
            case "thermal":int t=thermal(c);return t<0?"Unavailable":"Android thermal severity "+t+" (not degrees)";
            case "adb":return "App has no ADB transport or shell grant. Authorized host session is separate.";
            case "root":return rootCandidate();
            case "shizuku":return installed(c,"moe.shizuku.privileged.api")+"; SDK binder adapter not enabled";
            case "kernel":java.util.regex.Matcher k=java.util.regex.Pattern.compile("^\\d+\\.\\d+(?:\\.\\d+)?").matcher(System.getProperty("os.version",""));return k.find()?k.group():"Unknown";
            default:return "Unsupported. Type help. No arbitrary shell execution.";
        }
    }
}
