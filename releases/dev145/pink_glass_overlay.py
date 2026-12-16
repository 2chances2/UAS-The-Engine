"""Additive visual overlay; refuses unknown source anchors. Never modifies input."""
from pathlib import Path
import sys
def transform(s):
    pairs=[
    ("bg=Color.rgb(8,11,25), card=Color.rgb(25,35,58), ink=Color.rgb(237,243,255)", "bg=Color.rgb(23,15,38), card=Color.rgb(75,35,66), ink=Color.rgb(255,240,250)"),
    ("muted=Color.rgb(165,181,212), blue=Color.rgb(69,227,235)", "muted=Color.rgb(224,190,215), blue=Color.rgb(237,134,201)"),
    ("GradientDrawable d=new GradientDrawable();d.setColor(color);d.setCornerRadius(dp(14));", "GradientDrawable d=new GradientDrawable(GradientDrawable.Orientation.TL_BR,new int[]{Color.argb(128,Color.red(color),Color.green(color),Color.blue(color)),Color.argb(128,55,25,58)});d.setCornerRadius(dp(14));"),
    ("focused?blue:Color.rgb(57,65,76)", "focused?blue:Color.rgb(122,70,110)"),
    ("shape(Color.rgb(44,65,94),true)", "shape(Color.rgb(156,65,122),true)"),
    ("shape(Color.rgb(29,45,71),false)", "shape(Color.rgb(105,47,91),false)")]
    for a,b in pairs:
        if s.count(a)!=1: raise ValueError("unexpected source anchor: "+a)
        s=s.replace(a,b,1)
    return s
if __name__=="__main__":
    src,dst=map(Path,sys.argv[1:])
    result=transform(src.read_text(encoding="utf-8"))
    with dst.open("x",encoding="utf-8") as f: f.write(result)
