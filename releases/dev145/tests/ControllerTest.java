package org.evoxtv.app;
import java.io.File;
import java.util.concurrent.*;
public final class ControllerTest {
 public static void main(String[] args) throws Exception {
  BlockingQueue<Runnable> delivery=new LinkedBlockingQueue<>();
  NativeAiController c=new NativeAiController(delivery::add);
  if(c.submit(null,"x",(a,b)->{}))throw new AssertionError("null model");
  if(c.submit(new File("missing")," ",(a,b)->{}))throw new AssertionError("blank prompt");
  if(!c.submit(new File("missing"),"x",(a,b)->{if(b==null)throw new AssertionError("missing error");}))throw new AssertionError("submit");
  Runnable r=delivery.poll(5,TimeUnit.SECONDS);
  if(r==null)throw new AssertionError("callback timeout");
  r.run();
  if(!c.submit(new File("missing"),"x",(a,b)->{throw new AssertionError("closed callback");}))throw new AssertionError("second submit");
  r=delivery.poll(5,TimeUnit.SECONDS);
  if(r==null)throw new AssertionError("second callback timeout");
  c.close();r.run();
  if(c.submit(new File("missing"),"x",(a,b)->{}))throw new AssertionError("closed submit");
  System.out.println("CONTROLLER_LIFECYCLE_PASS");
 }
}
