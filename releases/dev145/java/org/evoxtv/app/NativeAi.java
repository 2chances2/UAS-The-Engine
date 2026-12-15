package org.evoxtv.app;
public final class NativeAi {
 private NativeAi(){}
 public static native int probe();
 public static native byte[] infer(String path,String prompt);
 public static void load(){System.loadLibrary("evoxtv_ai");}
}
