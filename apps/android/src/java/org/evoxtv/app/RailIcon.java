package org.evoxtv.app;
import android.graphics.*;
import android.graphics.drawable.Drawable;
final class RailIcon extends Drawable {
    final String name;final Paint p=new Paint(3);RailIcon(String n){name=n;}
    @Override public void draw(Canvas c){Rect b=getBounds();c.save();c.translate(b.left,b.top);c.scale(b.width()/24f,b.height()/24f);p.setColor(0xff45e3eb);p.setStyle(Paint.Style.STROKE);p.setStrokeWidth(1.8f);p.setStrokeCap(Paint.Cap.ROUND);p.setStrokeJoin(Paint.Join.ROUND);
        switch(name){case "Overview":c.drawRect(3,3,10,10,p);c.drawRect(14,3,21,10,p);c.drawRect(3,14,10,21,p);c.drawRect(14,14,21,21,p);break;
        case "Device":c.drawRoundRect(3,5,21,17,2,2,p);c.drawLine(8,21,16,21,p);c.drawLine(12,17,12,21,p);break;
        case "Applications":for(int x=4;x<=20;x+=8)for(int y=4;y<=20;y+=8)c.drawCircle(x,y,2,p);break;
        case "Tools":c.drawCircle(16,8,4,p);c.drawLine(13,11,4,20,p);c.drawLine(10,14,14,18,p);break;
        case "Automation":c.drawCircle(12,4,2,p);c.drawCircle(5,19,2,p);c.drawCircle(19,19,2,p);c.drawLine(11,6,6,17,p);c.drawLine(13,6,18,17,p);c.drawLine(7,19,17,19,p);break;
        case "Settings":c.drawCircle(12,12,6,p);c.drawCircle(12,12,2,p);for(int i=0;i<8;i++){double a=i*Math.PI/4;c.drawLine(12+(float)Math.cos(a)*7,12+(float)Math.sin(a)*7,12+(float)Math.cos(a)*10,12+(float)Math.sin(a)*10,p);}break;
        default:for(int y=5;y<=19;y+=7){c.drawRect(3,y-2,6,y+1,p);c.drawLine(10,y,21,y,p);}break;}c.restore();}
    @Override public void setAlpha(int a){p.setAlpha(a);} @Override public void setColorFilter(ColorFilter f){p.setColorFilter(f);} @Override public int getOpacity(){return PixelFormat.TRANSLUCENT;}
}

