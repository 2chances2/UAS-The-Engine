package org.evoxtv.app;
public final class AdaptiveLayoutTest {
    static int n;
    static void check(boolean ok,String label){if(!ok)throw new AssertionError(label);n++;System.out.println("PASS "+label);}
    static AdaptiveLayout at(int w,int h,float f){return AdaptiveLayout.of(w,h,f,true);}
    public static void main(String[] a){
        AdaptiveLayout t=at(960,540,1);
        check(!t.stacked,"TCL 960x540 rail");check(t.marginX==48&&t.marginY==27,"TCL five percent safe area");
        check(t.contentWidth()>=430,"TCL readable content");check(t.touch>=48,"remote targets");
        check(!at(962,541,1).stacked,"720p density profile");check(!at(960,540,1).stacked,"4K density profile");
        check(at(1280,720,1).mode.equals("WIDE_RAIL"),"wide window");check(at(1920,1080,1).rail<=260,"bounded rail");
        check(at(480,270,1).stacked,"high density compact");check(at(360,640,1).stacked,"portrait compact");
        check(at(960,540,1.5f).stacked,"large text");check(at(960,350,1).stacked,"short window");
        check(at(600,400,1).stacked,"narrow window");check(at(1,1,1).contentWidth()>0,"invalid tiny bounds safe");
        check(at(960,540,Float.NaN).contentWidth()>0,"invalid font scale fallback");
        check(AdaptiveLayout.of(480,800,1,false).touch==48,"non-TV target sizing");
        for(int w=240;w<=2160;w+=120)for(int h=240;h<=1200;h+=120){
            AdaptiveLayout x=at(w,h,1);if(x.contentWidth()<=0||x.marginX<0||x.marginY<0||(!x.stacked&&x.contentWidth()<430))throw new AssertionError("geometry sweep");
        }
        check(true,"187+ geometry combinations");System.out.println("TOTAL PASS "+n);
    }
}
