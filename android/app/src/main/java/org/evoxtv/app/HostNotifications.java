package org.evoxtv.app;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.content.Context;
import android.content.Intent;
import android.os.Build;
import android.content.pm.PackageManager;
import android.provider.Settings;

final class HostNotifications {
    static final String TEST_CHANNEL="host_status";
    static void initialize(Context c){
        NotificationManager nm=c.getSystemService(NotificationManager.class);
        if(nm==null)return;
        String[][] defs={{TEST_CHANNEL,"Device status","Local device checks and test messages"},{"task_updates","Task progress","Approved workflow outcomes"},{"release_updates","Updates","Approved application and configuration updates"}};
        for(String[] def:defs){
            NotificationChannel ch=new NotificationChannel(def[0],def[1],NotificationManager.IMPORTANCE_LOW);
            ch.setDescription(def[2]);ch.setShowBadge(false);
            nm.createNotificationChannel(ch);
        }
    }
    static String status(Context c){
        NotificationManager nm=c.getSystemService(NotificationManager.class);
        if(nm==null)return "Unavailable";
        if(Build.VERSION.SDK_INT>=33 && c.checkSelfPermission("android.permission.POST_NOTIFICATIONS")!=PackageManager.PERMISSION_GRANTED)return "Permission not granted";
        if(!nm.areNotificationsEnabled())return "Disabled in Android settings";
        NotificationChannel ch=nm.getNotificationChannel(TEST_CHANNEL);
        return ch!=null&&ch.getImportance()!=NotificationManager.IMPORTANCE_NONE?"Available — test only on request":"Status channel disabled or unavailable";
    }
    static Intent settings(Context c){
        return new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE,c.getPackageName());
    }
    static boolean test(Context c){
        if(!status(c).startsWith("Available"))return false;
        NotificationManager nm=c.getSystemService(NotificationManager.class);
        if(nm==null)return false;
        PendingIntent pi=PendingIntent.getActivity(c,0,new Intent(c,MainActivity.class),PendingIntent.FLAG_IMMUTABLE|PendingIntent.FLAG_UPDATE_CURRENT);
        Notification note=new Notification.Builder(c,TEST_CHANNEL)
            .setSmallIcon(android.R.drawable.ic_dialog_info).setContentTitle("EvoXTV")
            .setContentText("Local notification test").setContentIntent(pi)
            .setVisibility(Notification.VISIBILITY_PRIVATE).setAutoCancel(true).build();
        try{nm.notify(4501,note);return true;}catch(SecurityException e){return false;}
    }
}
