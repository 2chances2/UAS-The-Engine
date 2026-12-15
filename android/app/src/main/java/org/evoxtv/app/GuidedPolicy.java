package org.evoxtv.app;
/** Local guided recommendations only; no remote instructions or execution. */
public final class GuidedPolicy {
    public static String sampling(int api,int thermal,long ram,long storage,boolean consent){
        if(api<26)return "Unsupported Android version";
        if(!consent)return "Optional — enable in settings";
        if(thermal<0||ram<0||storage<0)return "Waiting for device measurements";
        if(thermal>2||ram<128||storage<512)return "Deferred — device needs resources";
        return "Eligible — Android schedules samples";
    }
    public static boolean canSample(int api,int thermal,long ram,long storage,boolean consent){
        return api>=26 && consent && thermal>=0 && thermal<=2 && ram>=128 && storage>=512;
    }
    public static boolean advanced(boolean full,boolean preference){return full&&preference;}
    public static String firmware(){return "HOLD — exact hardware, recovery and owner review required";}
    public static String[] menus(boolean advanced){
        return advanced?new String[]{"Overview","Device","Applications","Tools","Automation","Settings"}:new String[]{"Overview","Device","Tasks","Settings"};
    }
}
