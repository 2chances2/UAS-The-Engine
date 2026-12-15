from pathlib import Path
import shutil
b=Path.home()/'.tcl-system/evoxtv-android-build'
d=Path.home()/'EvoXTV/DEV/dev128'
s=b/'source-alpha9'
assert not s.exists()
shutil.copytree(b/'source-alpha8',s)
shutil.copy2(d/'dev128-command-center.html',s/'assets/mission-control.html')
j=s/'java/org/evoxtv/app'
(j/'FullscreenActivity.java').write_text('''package org.evoxtv.app;
import android.app.Activity;
import android.os.Bundle;
import android.view.View;
import android.view.WindowManager;
public abstract class FullscreenActivity extends Activity {
    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().setFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN,WindowManager.LayoutParams.FLAG_FULLSCREEN);
        applyFullscreen();
    }
    private void applyFullscreen(){
        getWindow().getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_FULLSCREEN|View.SYSTEM_UI_FLAG_HIDE_NAVIGATION|View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY|View.SYSTEM_UI_FLAG_LAYOUT_STABLE|View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN|View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
    }
    @Override public void onWindowFocusChanged(boolean hasFocus){super.onWindowFocusChanged(hasFocus);if(hasFocus)applyFullscreen();}
}
''')
for name in ['MainActivity.java','MissionActivity.java','MissionGraphActivity.java']:
    p=j/name;t=p.read_text().replace('extends Activity','extends FullscreenActivity')
    if name=='MissionActivity.java':
        t=t.replace('root.setPadding(dp(28),dp(18),dp(28),dp(18))','root.setPadding(dp(14),dp(10),dp(14),dp(10))').replace('dp(220),-1','dp(Math.max(148,Math.min(220,getResources().getConfiguration().screenWidthDp/4))),-1').replace('else code.requestFocus();','else actions.getChildAt(0).requestFocus();')
    p.write_text(t)
p=j/'AdaptiveLayout.java';t=p.read_text().replace('Math.max(12,Math.round(width*.05f))','Math.max(8,Math.round(width*.02f))').replace('Math.max(8,Math.round(height*.05f))','Math.max(6,Math.round(height*.02f))');p.write_text(t)
p=b/'build-alpha9.py';t=(b/'build-alpha8.py').read_text().replace('alpha.8','alpha.9').replace("'--version-code','8'","'--version-code','9'").replace('latest-alpha8-build','latest-alpha9-build');p.write_text(t)
print('alpha.9 source prepared; all native actions preserved')
