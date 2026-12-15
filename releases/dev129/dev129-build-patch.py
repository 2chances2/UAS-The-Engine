from pathlib import Path
import shutil,re
b=Path.home()/'.tcl-system/evoxtv-android-build';d=Path.home()/'EvoXTV/DEV/dev129';s=b/'source-alpha10'
assert not s.exists()
shutil.copytree(b/'source-alpha9',s)
j=s/'java/org/evoxtv/app'
for n in ['DeviceIntelligenceActivity.java','ReleaseCheckActivity.java','RailIcon.java']:shutil.copy2(d/n,j/n)
p=s/'AndroidManifest.xml';t=p.read_text().replace('<queries>','<queries>\n        <intent><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.HOME"/></intent>\n        <intent><action android:name="android.intent.action.MAIN"/><category android:name="android.intent.category.LEANBACK_LAUNCHER"/></intent>\n        <package android:name="com.lonelycatgames.Xplore"/>\n        <package android:name="de.cyberdream.androidtv.notifications.google"/>\n        <package android:name="github.daisukikaffuchino.rebootnya"/>')
t=t.replace('<activity android:name="org.evoxtv.app.MissionActivity"', '<activity android:name="org.evoxtv.app.DeviceIntelligenceActivity" android:exported="false"/>\n        <activity android:name="org.evoxtv.app.ReleaseCheckActivity" android:exported="false"/>\n        <activity android:name="org.evoxtv.app.MissionActivity"')
p.write_text(t)
p=j/'MainActivity.java';t=p.read_text()
t=t.replace('private boolean advanced;','private boolean advanced;\n    private ScrollView sideRail; private LinearLayout navColumn; private boolean compactRail; private int headerCount;')
t=t.replace('nav.addView(label(BuildConfig.FULL?"UAS TV Full":"UAS TV Light",15,muted,false));','nav.addView(label(BuildConfig.FULL?"UAS TV Full":"UAS TV Light",15,muted,false));\n            headerCount=3;')
t=t.replace('btn.setId(View.generateViewId());','btn.setId(View.generateViewId());\n            btn.setContentDescription(p);')
t=t.replace('root.addView(rail,new LinearLayout.LayoutParams(dp(layout.rail),-1));','root.addView(rail,new LinearLayout.LayoutParams(dp(layout.rail),-1));\n            sideRail=rail;navColumn=nav;')
t=t.replace('setContentView(root);','setContentView(root);\n        if(sideRail!=null)root.getViewTreeObserver().addOnGlobalFocusChangeListener((oldFocus,newFocus)->{if(newFocus==null)return;boolean onRail=false;android.view.ViewParent parent=newFocus.getParent();while(parent!=null){if(parent==sideRail){onRail=true;break;}parent=parent.getParent();}if(newFocus==sideRail)onRail=true;setRailCompact(!onRail);});')
t=t.replace('private int dp(int n)', '''private void setRailCompact(boolean compact){
        if(sideRail==null||compact==compactRail)return;compactRail=compact;
        android.view.ViewGroup.LayoutParams lp=sideRail.getLayoutParams();lp.width=dp(compact?60:layout.rail);sideRail.setLayoutParams(lp);
        for(int i=0;i<headerCount;i++)navColumn.getChildAt(i).setVisibility(compact?View.GONE:View.VISIBLE);
        for(java.util.Map.Entry<String,Button> e:navButtons.entrySet()){Button b=e.getValue();b.setText(compact?"":e.getKey());RailIcon icon=new RailIcon(e.getKey());icon.setBounds(0,0,dp(24),dp(24));if(compact){b.setPadding(dp(12),0,dp(12),0);b.setCompoundDrawables(icon,null,null,null);}else{b.setPadding(dp(12),dp(5),dp(12),dp(5));b.setCompoundDrawables(null,null,null,null);}}
    }
    private int dp(int n)''')
t=t.replace('private void dashboard(){','private void dashboard(){\n        body.addView(button("Scan device and recommend tools",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));\n        body.addView(button("Check for EvoXTV updates",()->startActivity(new Intent(this,ReleaseCheckActivity.class))));')
t=t.replace('case "Device":\n','case "Device":\n                body.addView(button("Live device scan and recommendations",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));\n')
t=t.replace('case "Packages":\n','case "Packages":\n                body.addView(button("Scan installed tools and recommended combinations",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));\n')
a=t.index('            case "Updates":\n');z=t.index('            case "Notifications":\n',a)
t=t[:a]+'''            case "Updates":
                item("Installed version",BuildConfig.VERSION_NAME+" · private alpha channel");
                body.addView(button("Check GitHub releases",()->startActivity(new Intent(this,ReleaseCheckActivity.class))));
                item("Update policy","Live HTTPS check on request; private repository requires separate authorization. No automatic install.");
                break;
'''+t[z:]
t=t.replace('Only the explicit local test sends a notification; remote alerts are not connected.','Local tests and verified newer-release checks can send notifications. No background network polling.')
t=t.replace('No Internet permission, analytics, advertising ID, device serial, MAC address, IP collection, raw logs, account access, backup or export.','Internet permission supports local MCP and explicitly requested GitHub HTTPS release checks. No analytics, unique device identifiers, raw logs or account collection.')
t=t.replace('body.addView(button("Update channels",','body.addView(button("Check for updates",()->startActivity(new Intent(this,ReleaseCheckActivity.class))));\n                body.addView(button("Update channels",')
# preserve navigation and add explicit scan in Tools
t=t.replace('case "Tools":\n','case "Tools":\n                body.addView(button("Scan and recommend device tools",()->startActivity(new Intent(this,DeviceIntelligenceActivity.class))));\n')
t=t.replace('\\\n','\n') if False else t
# Above replacements use Python escaped newlines; normalize only literal backslash-n inserted outside Java strings.
t=t.replace(';\n            headerCount',';\n            headerCount').replace(';\n            btn.setContentDescription',';\n            btn.setContentDescription')
p.write_text(t)
p=s/'assets/mission-control.html';t=p.read_text().replace('DEV128','DEV129')
t=t.replace('</style>','''body.rail-compact .layout{grid-template-columns:60px minmax(0,1fr)}body.rail-compact .rail{padding:8px 4px}body.rail-compact .rail .logo{font-size:16px;overflow:hidden;width:48px;padding:4px}body.rail-compact .rail .sub,body.rail-compact .rail-foot,body.rail-compact .nav span{display:none}body.rail-compact .nav{justify-content:center;padding:9px 4px;min-height:44px}body.rail-compact .nav .ico{width:24px;height:24px}body.rail-compact .nav[aria-current=page]{border:1px solid #45e3eb}@media(max-width:700px){body.rail-compact .layout{display:block}body.rail-compact .rail .logo{display:none}}</style>''')
t=t.replace("b.id='nav-'+id;","b.id='nav-'+id;b.setAttribute('aria-label',label);b.title=label;")
t=t.replace("show('overview');","show('overview');if(isTV){document.addEventListener('focusin',e=>{document.body.classList.toggle('rail-compact',!$('rail').contains(e.target))});document.querySelector('main').addEventListener('pointerdown',()=>document.body.classList.add('rail-compact'));$('rail').addEventListener('pointerdown',()=>document.body.classList.remove('rail-compact'));}")
p.write_text(t)
p=b/'build-alpha10.py';t=(b/'build-alpha9.py').read_text().replace('alpha.9','alpha.10').replace("'--version-code','9'","'--version-code','10'").replace('latest-alpha9-build','latest-alpha10-build');p.write_text(t)
print('DEV129 source ready')

