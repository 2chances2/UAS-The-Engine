#!/usr/bin/env python3
"""Isolated development APK build. Requires previously verified SDK and R8.
Does not install dependencies, deploy APKs, read device identity or upload keys."""
import argparse, hashlib, json, os, pathlib, secrets, shutil, subprocess, time, zipfile

def sha256(path):
    h=hashlib.sha256()
    with path.open('rb') as f:
        for chunk in iter(lambda:f.read(1024*1024),b''):h.update(chunk)
    return h.hexdigest()

def main():
    p=argparse.ArgumentParser()
    p.add_argument('--source',type=pathlib.Path,required=True)
    p.add_argument('--sdk',type=pathlib.Path,required=True)
    p.add_argument('--r8',type=pathlib.Path,required=True)
    p.add_argument('--workspace',type=pathlib.Path,required=True)
    p.add_argument('--source-revision',required=True)
    p.add_argument('--sdk-sha256',required=True)
    p.add_argument('--r8-sha256',required=True)
    args=p.parse_args()
    src=args.source.resolve();base=args.workspace.resolve()
    base.mkdir(mode=0o700,parents=True,exist_ok=True)
    if sha256(args.sdk)!=args.sdk_sha256 or sha256(args.r8)!=args.r8_sha256:raise SystemExit('HOLD toolchain hash mismatch')
    if shutil.disk_usage(base).free<6*1024**3:raise SystemExit('HOLD storage reserve')
    if 'android:name="org.evoxtv.app.MainActivity"' not in (src/'AndroidManifest.xml').read_text():raise SystemExit('HOLD activity name')
    work=base/('build-'+str(time.time_ns()));work.mkdir(mode=0o700)
    def run(cmd,env=None,timeout=120):
        r=subprocess.run([str(x) for x in cmd],capture_output=True,text=True,env=env,timeout=timeout)
        if r.returncode:raise RuntimeError(pathlib.Path(str(cmd[0])).name+' failed: '+str(r.returncode)+' '+r.stderr[:2500])
        return r.stdout
    keys=base/'development-signing';keys.mkdir(mode=0o700,exist_ok=True)
    ks=keys/'development.p12';pf=keys/'local-pass'
    if ks.exists()!=pf.exists():raise SystemExit('HOLD incomplete local signing material')
    if not ks.exists():
        fd=os.open(pf,os.O_CREAT|os.O_EXCL|os.O_WRONLY,0o600)
        with os.fdopen(fd,'w') as f:f.write(secrets.token_hex(24))
    env=os.environ.copy();env['UAS_BUILD_KS_PASS']=pf.read_text().strip()
    if not ks.exists():run(['keytool','-genkeypair','-alias','evoxtv-development','-keystore',ks,'-storetype','PKCS12','-storepass:env','UAS_BUILD_KS_PASS','-keyalg','RSA','-keysize','2048','-validity','3650','-dname','CN=EvoXTV Development'],env)
    os.chmod(ks,0o600)
    results=[]
    for edition in ('light','full'):
        d=work/edition;d.mkdir();shutil.copytree(src/'res',d/'res')
        (d/'res/values/name.xml').write_text('<resources><string name="app_name">EvoXTV '+('Lite' if edition=='light' else 'Full')+'</string></resources>')
        (d/'AndroidManifest.xml').write_text((src/'AndroidManifest.xml').read_text().replace('<manifest ','<manifest package="org.evoxtv.app.'+edition+'" ',1).replace('EVOXTV_PACKAGE','org.evoxtv.app.'+edition))
        (d/'classes').mkdir();(d/'dex').mkdir()
        (d/'BuildConfig.java').write_text('package org.evoxtv.app; public final class BuildConfig { public static final boolean FULL='+str(edition=='full').lower()+'; public static final String VERSION_NAME="1.0.0-alpha.8"; }')
        run(['aapt','package','-f','-M',d/'AndroidManifest.xml','-S',d/'res','-A',src/'assets','-I',args.sdk,'-F',d/'base.apk','--min-sdk-version','26','--target-sdk-version','35','--version-code','23','--version-name','1.0.0-alpha.8'])
        sdkjars=sorted((base/'toolchain/shizuku-13.1.5').glob('*.jar'))
        assert len(sdkjars)==5
        run(['javac','--release','8','-cp',str(args.sdk)+':'+':'.join(map(str,sdkjars)),'-d',d/'classes',d/'BuildConfig.java',*list((src/'java').rglob('*.java'))])
        with zipfile.ZipFile(d/'classes.jar','w',zipfile.ZIP_DEFLATED) as z:
            for f in (d/'classes').rglob('*.class'):z.write(f,f.relative_to(d/'classes'))
        run(['java','-Xmx512m','-cp',args.r8,'com.android.tools.r8.D8','--release','--min-api','26','--lib',args.sdk,'--output',d/'dex',d/'classes.jar',*sdkjars])
        with zipfile.ZipFile(d/'base.apk','a',zipfile.ZIP_STORED) as z:
            for f in (d/'dex').glob('classes*.dex'):z.write(f,f.name)
        run(['zipalign','-f','4',d/'base.apk',d/'aligned.apk'])
        apk=work/('dev144-evoxtv-v1.0.0-alpha.8-'+edition+'-universal.apk')
        run(['apksigner','sign','--ks',ks,'--ks-key-alias','evoxtv-development','--ks-pass','env:UAS_BUILD_KS_PASS','--key-pass','env:UAS_BUILD_KS_PASS','--out',apk,d/'aligned.apk'],env)
        run(['apksigner','verify','--verbose',apk]);run(['zipalign','-c','4',apk])
        badging=run(['aapt','dump','badging',apk])
        if "package: name='org.evoxtv.app."+edition+"'" not in badging:raise RuntimeError('package mismatch')
        xml=run(['aapt','dump','xmltree',apk,'AndroidManifest.xml'])
        if 'org.evoxtv.app.MainActivity' not in xml or 'android.intent.category.LAUNCHER' not in xml or 'android.intent.category.LEANBACK_LAUNCHER' not in xml:raise RuntimeError('activity or launcher mismatch')
        permissions=run(['aapt','dump','permissions',apk])
        declared=[l for l in permissions.splitlines() if 'uses-permission:' in l]
        expected=['android.permission.ACCESS_NETWORK_STATE', 'android.permission.FOREGROUND_SERVICE', 'android.permission.INTERNET', 'android.permission.PACKAGE_USAGE_STATS', 'android.permission.POST_NOTIFICATIONS', 'android.permission.RECEIVE_BOOT_COMPLETED', 'android.permission.REQUEST_INSTALL_PACKAGES', 'android.permission.SYSTEM_ALERT_WINDOW', 'android.permission.WAKE_LOCK', 'android.permission.WRITE_SETTINGS']
        actual=[l.split("name='",1)[1].split("'",1)[0] for l in declared]
        expected=sorted(expected+['moe.shizuku.manager.permission.API_V23'])
        if sorted(actual)!=expected:raise RuntimeError('unexpected permission set: '+repr(actual))
        with zipfile.ZipFile(apk) as z:
            if z.testzip() or 'classes.dex' not in z.namelist():raise RuntimeError('APK structure')
            if any(n.startswith('lib/') or n.endswith('.sh') or n.endswith('.apk') for n in z.namelist()):raise RuntimeError('unexpected payload')
        result={'edition':edition,'filename':apk.name,'bytes':apk.stat().st_size,'sha256':sha256(apk),'signature_verified':True,'alignment_verified':True,'permissions':len(expected),'activity':'org.evoxtv.app.MainActivity'}
        results.append(result);print(json.dumps(result),flush=True);shutil.rmtree(d)
    receipt={'source_revision':args.source_revision,'build':'PASS','artifacts':results,'signing':'local development only','physical':'NOT_RUN'}
    (work/'receipt.json').write_text(json.dumps(receipt,indent=2))
    (base/'latest-major-alpha8-build').write_text(work.name)
    print(json.dumps(receipt),flush=True)
if __name__=='__main__':main()
