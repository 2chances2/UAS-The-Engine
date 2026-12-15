from pathlib import Path
import shutil
b=Path.home()/'.tcl-system/evoxtv-android-build'
D=Path.home()/'EvoXTV/DEV/dev126'
s=b/'source-alpha7'
assert not s.exists()
shutil.copytree(b/'source-alpha6',s)
java=s/'java/org/evoxtv/app'
for n in ['MissionActivity.java','MissionGraphActivity.java']:
    shutil.copy2(D/n,java/n)
p=java/'MainActivity.java'
t=p.read_text()
t=t.replace('body.addView(label("Your TV. Your controls.",22,muted,false));','body.addView(button("Mission Control  /  Live engine + memory map",()->startActivity(new Intent(this,MissionActivity.class))));')
p.write_text(t)
m=s/'AndroidManifest.xml';x=m.read_text()
x=x.replace('<queries>','<uses-permission android:name="android.permission.INTERNET"/>\n    <queries>')
x=x.replace('android:usesCleartextTraffic="false"','android:usesCleartextTraffic="false" android:networkSecurityConfig="@xml/dev126_network_security"')
x=x.replace('<service android:name="org.evoxtv.app.SampleJob"','<activity android:name="org.evoxtv.app.MissionActivity" android:exported="false"/>\n        <activity android:name="org.evoxtv.app.MissionGraphActivity" android:exported="false"/>\n        <service android:name="org.evoxtv.app.SampleJob"')
m.write_text(x)
(s/'res/xml').mkdir(exist_ok=True)
(s/'res/xml/dev126_network_security.xml').write_text('<network-security-config><base-config cleartextTrafficPermitted="false"/><domain-config cleartextTrafficPermitted="true"><domain includeSubdomains="false">127.0.0.1</domain></domain-config></network-security-config>')
a=s/'assets';shutil.copy2(D/'dev126-mission-control.html',a/'mission-control.html')
p=a/'mission-control.html';p.write_text(p.read_text().replace('href="index.html"','href="https://github.com/2chances2/UAS-The-Engine/blob/main/docs/site/index.html"'))
(a/'vendor').mkdir(exist_ok=True)
for n in ['three.module.js','three.core.js','three-LICENSE.txt']:shutil.copy2(D/'vendor'/n,a/'vendor'/n)
p=b/'build-alpha7.py';t=(b/'build-alpha6.py').read_text().replace('alpha.6','alpha.7').replace("'--version-code','6'","'--version-code','7'").replace('latest-alpha6-build','latest-alpha7-build').replace('len(declared)!=2','len(declared)!=3').replace("'android.permission.POST_NOTIFICATIONS'))","'android.permission.POST_NOTIFICATIONS','android.permission.INTERNET'))").replace("'permissions':2","'permissions':3")
p.write_text(t)
print('Source alpha.7 ready; native bridge client + local graph assets; prior pages retained.')
