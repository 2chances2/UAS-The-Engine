package org.evoxtv.app;
public final class GuidedPolicyTest {
    static int n;
    static void check(boolean ok){if(!ok)throw new AssertionError("case "+(n+1));n++;}
    public static void main(String[] args){
        check(GuidedPolicy.menus(false).length==4);
        check(GuidedPolicy.menus(true).length==6);
        check(!GuidedPolicy.advanced(false,true));
        check(!GuidedPolicy.advanced(true,false));
        check(GuidedPolicy.advanced(true,true));
        check(GuidedPolicy.sampling(30,0,512,1024,false).startsWith("Optional"));
        check(GuidedPolicy.sampling(30,0,512,1024,true).startsWith("Eligible"));
        check(GuidedPolicy.sampling(30,3,512,1024,true).startsWith("Deferred"));
        check(GuidedPolicy.sampling(30,0,127,1024,true).startsWith("Deferred"));
        check(GuidedPolicy.sampling(30,0,512,511,true).startsWith("Deferred"));
        check(GuidedPolicy.sampling(30,-1,512,1024,true).startsWith("Waiting"));
        check(GuidedPolicy.sampling(25,0,512,1024,true).startsWith("Unsupported"));
        check(GuidedPolicy.firmware().startsWith("HOLD"));
        check(GuidedPolicy.canSample(30,2,128,512,true));
        check(!GuidedPolicy.canSample(30,3,128,512,true));
        check(!GuidedPolicy.canSample(30,-1,128,512,true));
        check(!GuidedPolicy.canSample(30,0,128,512,false));
        check(!GuidedPolicy.canSample(30,0,127,512,true));
        check(!GuidedPolicy.canSample(30,0,128,511,true));
        System.out.println("GUIDED POLICY PASS "+n);
    }
}
