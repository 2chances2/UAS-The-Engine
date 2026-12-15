package org.evoxtv.app;
import java.io.File;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.Executor;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicBoolean;

public final class NativeAiController implements AutoCloseable {
 public interface Callback { void complete(String text, String error); }
 private final ExecutorService worker=Executors.newSingleThreadExecutor();
 private final Executor delivery;
 private final AtomicBoolean busy=new AtomicBoolean();
 private final AtomicBoolean closed=new AtomicBoolean();
 public NativeAiController(Executor delivery){this.delivery=delivery;}
 public boolean submit(File model,String prompt,Callback callback){
  if(model==null||prompt==null||callback==null||prompt.trim().isEmpty()||
     prompt.getBytes(StandardCharsets.UTF_8).length>2048||closed.get()||!busy.compareAndSet(false,true))return false;
  try {
   worker.execute(()->{
    String result=null,error=null;
    try {
     if(!model.isFile()||!model.canRead())throw new IllegalArgumentException("Model unavailable");
     NativeAi.load();
     if(NativeAi.probe()!=145)throw new IllegalStateException("Native revision mismatch");
     byte[] bytes=NativeAi.infer(model.getAbsolutePath(),prompt);
     if(bytes==null||bytes.length==0)error="Inference unavailable";
     else result=new String(bytes,StandardCharsets.UTF_8);
    } catch(RuntimeException|LinkageError e){error=e.getClass().getSimpleName();}
    finally {busy.set(false);}
    final String r=result,err=error;
    if(!closed.get())delivery.execute(()->{if(!closed.get())callback.complete(r,err);});
   });
   return true;
  } catch(java.util.concurrent.RejectedExecutionException e){busy.set(false);return false;}
 }
 public boolean isBusy(){return busy.get();}
 public void close(){closed.set(true);worker.shutdown();}
}
