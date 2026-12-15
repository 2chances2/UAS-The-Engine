package org.evoxtv.app;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.app.job.JobScheduler;
public final class StartupCheckReceiver extends BroadcastReceiver {
 @Override public void onReceive(Context c,Intent i){
  if(i==null||!Intent.ACTION_BOOT_COMPLETED.equals(i.getAction()))return;
  String result="MONITOR_DISABLED";
  if(SampleJob.enabled(c)){
   JobScheduler scheduler=c.getSystemService(JobScheduler.class);
   if(scheduler!=null&&scheduler.getPendingJob(SampleJob.JOB_ID)!=null)result="PERSISTED_JOB_PRESENT";
   else result=SampleJob.enable(c)?"MONITOR_RESTORED":"RESTORE_FAILED";
  }
  c.getSharedPreferences("local-settings",0).edit().putLong("startup_boot_observed_ms",System.currentTimeMillis()).putString("startup_boot_monitor_result",result).apply();
 }
}
