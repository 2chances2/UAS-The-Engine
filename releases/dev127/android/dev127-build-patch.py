from pathlib import Path
import shutil
b=Path.home()/'.tcl-system/evoxtv-android-build'
d=Path.home()/'EvoXTV/DEV/dev127'
s=b/'source-alpha8'
assert not s.exists()
shutil.copytree(b/'source-alpha7',s)
# Preserve native MCP and all earlier device actions. Replace only the visual workspace and style.
shutil.copy2(d/'dev127-command-center.html',s/'assets/mission-control.html')
p=s/'java/org/evoxtv/app/MissionGraphActivity.java'
t=p.read_text().replace('/assets/mission-control.html");','/assets/mission-control.html?tv=1");')
p.write_text(t)
p=s/'java/org/evoxtv/app/MissionActivity.java'
t=p.read_text().replace('bg=0xff0a0e14,panel=0xff111a25,ink=0xffe7f1f4,muted=0xff91a8b6,accent=0xff65e0ce','bg=0xff080b19,panel=0xff19233a,ink=0xfff4f6ff,muted=0xffaab8d1,accent=0xff45e3eb')
t=t.replace('actions.addView(button("Connect local engine"','actions.addView(button("Command center / visual",()->startActivity(new Intent(this,MissionGraphActivity.class))));\n        actions.addView(button("Connect local engine"').replace('        actions.addView(button("Visual memory map",()->startActivity(new Intent(this,MissionGraphActivity.class))));\n','').replace('actions.getChildAt(1).requestFocus()','actions.getChildAt(2).requestFocus()')
p.write_text(t)
p=s/'java/org/evoxtv/app/MainActivity.java'
t=p.read_text().replace('Color.rgb(15,18,23), card=Color.rgb(31,37,46)','Color.rgb(8,11,25), card=Color.rgb(25,35,58)').replace('Color.rgb(101,169,255)','Color.rgb(69,227,235)').replace('Mission Control  /  Live engine + memory map','Mission Control  /  Engine & command center')
p.write_text(t)
p=b/'build-alpha8.py'
t=(b/'build-alpha7.py').read_text().replace('alpha.7','alpha.8').replace("'--version-code','7'","'--version-code','8'").replace('latest-alpha7-build','latest-alpha8-build')
p.write_text(t)
print('Alpha.8 source prepared. Earlier MCP and native action implementations retained.')
