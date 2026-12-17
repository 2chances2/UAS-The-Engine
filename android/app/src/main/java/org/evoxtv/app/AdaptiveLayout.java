package org.evoxtv.app;

/** Pure layout decision model; inputs are Android window dp, never panel pixels. */
public final class AdaptiveLayout {
    public final int width, height, marginX, marginY, rail, gap, touch, title, body, nav;
    public final boolean stacked;
    public final String mode;
    private AdaptiveLayout(int w,int h,float font,boolean tv){
        width=Math.max(1,w);height=Math.max(1,h);
        float fs=Float.isFinite(font)&&font>0?font:1f;
        marginX=Math.min(Math.max(0,(width-200)/2),tv?Math.max(12,Math.round(width*.05f)):16);
        marginY=Math.min(Math.max(0,(height-160)/2),tv?Math.max(8,Math.round(height*.05f)):12);
        gap=width>=1000?20:12;
        int usable=width-2*marginX;
        int desiredRail=Math.max(152,Math.min(260,Math.round(usable*.25f)));
        stacked=usable<680 || height<400 || fs>=1.5f || usable-desiredRail-gap<430;
        rail=stacked?0:desiredRail;
        mode=stacked?"STACKED":usable>=1100?"WIDE_RAIL":"TV_RAIL";
        touch=tv?52:48;
        title=tv?28:24;body=tv?18:16;nav=tv?16:15;
    }
    public static AdaptiveLayout of(int widthDp,int heightDp,float fontScale,boolean television){
        return new AdaptiveLayout(widthDp,heightDp,fontScale,television);
    }
    public int contentWidth(){return width-2*marginX-rail-(stacked?0:gap);}
}
