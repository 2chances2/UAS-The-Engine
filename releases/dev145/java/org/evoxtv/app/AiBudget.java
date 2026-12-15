package org.evoxtv.app;
/** Conservative policy; caller supplies observed available memory and thermal status. */
public final class AiBudget {
 public final int threads, context, output;
 private AiBudget(int t,int c,int o){threads=t;context=c;output=o;}
 public static AiBudget choose(long availableMiB,int thermalStatus,int cores){
  if(availableMiB<384 || thermalStatus>=4 || cores<1) return new AiBudget(0,0,0);
  if(availableMiB<768 || thermalStatus<0 || thermalStatus>=2 || cores<2)
   return new AiBudget(1,256,32);
  return new AiBudget(2,512,32);
 }
 public boolean allowed(){return threads>0;}
}
