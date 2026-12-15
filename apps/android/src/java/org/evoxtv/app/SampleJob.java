package org.evoxtv.app;
import android.app.job.JobInfo;
import android.app.job.JobScheduler;
import android.app.job.JobService;
import android.app.job.JobParameters;
import android.content.ComponentName;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
public final class SampleJob extends JobService {
    static final int JOB_ID=3103;
    private final ExecutorService executor=Executors.newSingleThreadExecutor();
    private final Handler main=new Handler(Looper.getMainLooper());
    private volatile JobParameters active;
    static String lastResult(Context c){
        android.content.SharedPreferences p=c.getSharedPreferences("local-settings",0);
        long time=p.getLong("last_sample_job_at",0);
        return time==0?"No scheduled run recorded":p.getString("last_sample_job_result","UNKNOWN")+" · "+new java.util.Date(time).toString();
    }
    private static void result(Context c,String value){
        c.getSharedPreferences("local-settings",0).edit().putLong("last_sample_job_at",System.currentTimeMillis()).putString("last_sample_job_result",value).apply();
    }
    static boolean enabled(Context c){return c.getSharedPreferences("local-settings",0).getBoolean("background",false);}
    static String state(Context c){JobScheduler s=(JobScheduler)c.getSystemService(Context.JOB_SCHEDULER_SERVICE);return enabled(c)&&s!=null&&s.getPendingJob(JOB_ID)!=null?"Enabled; OS schedules periodic samples":"Disabled or not scheduled";}
    static boolean enable(Context c){
        JobScheduler s=(JobScheduler)c.getSystemService(Context.JOB_SCHEDULER_SERVICE);
        if(s==null)return false;
        JobInfo j=new JobInfo.Builder(JOB_ID,new ComponentName(c,SampleJob.class)).setPeriodic(60L*60*1000).setPersisted(true).setRequiresStorageNotLow(true).build();
        c.getSharedPreferences("local-settings",0).edit().putBoolean("background",true).apply();
        if(s.schedule(j)!=JobScheduler.RESULT_SUCCESS){c.getSharedPreferences("local-settings",0).edit().putBoolean("background",false).apply();return false;}
        return true;
    }
    static void disable(Context c){c.getSharedPreferences("local-settings",0).edit().putBoolean("background",false).apply();JobScheduler s=(JobScheduler)c.getSystemService(Context.JOB_SCHEDULER_SERVICE);if(s!=null)s.cancel(JOB_ID);}
    @Override public boolean onStartJob(JobParameters p){
        if(!enabled(this))return false;active=p;
        executor.execute(()->{
            try{if(active==p&&enabled(this)){
                boolean safe=GuidedPolicy.canSample(android.os.Build.VERSION.SDK_INT,Diagnostics.thermal(this),Diagnostics.memory(this)[1],Diagnostics.freeMiB(this),enabled(this));
                if(!safe){if(active==p&&enabled(this))result(this,"SAMPLE_DEFERRED_RESOURCES");}
                else if(active==p&&enabled(this)){try(EvidenceStore db=new EvidenceStore(this)){db.record(this);}if(active==p&&enabled(this)){try(OfflineEngine local=new OfflineEngine(this)){local.scan();local.save("monitor_catalog",EngineeringCatalog.match(this));}result(this,"SAMPLE_RECORDED");}}
            }}
            catch(Exception ignored){if(active==p&&enabled(this))result(this,"SAMPLE_FAILED");}
            main.post(()->{if(active==p){active=null;jobFinished(p,false);}});
        });return true;
    }
    @Override public boolean onStopJob(JobParameters p){active=null;return false;}
    @Override public void onDestroy(){active=null;executor.shutdownNow();super.onDestroy();}
}
