from pathlib import Path
import os,sys,hashlib,subprocess,tempfile,json,re,time
H=Path.home(); D=H/'dev120-qualification'; D.mkdir(exist_ok=True)
src=(H/'dev119-stage/dev119-startup.sh').read_text()
original=Path(os.environ['PREFIX'])/'bin/tcl'
assert hashlib.sha256(original.read_bytes()).hexdigest()=='c93dcaee7891bc7de783603df669b4277db7bc16480ad041593c9dbf13f77512'
def call(args,**kw):
 return subprocess.run(args,text=True,capture_output=True,timeout=kw.pop('timeout',40),**kw)
def report(name,ok,**kw): 
 r=dict(test=name,passed=ok,**kw); results.append(r); print(json.dumps(r),flush=True)
results=[]
# Extract only exact pure release functions, not the main controller.
lines=original.read_text().splitlines(keepends=True)
ledger=''.join(lines[3444:3520])
# End at exact next function definition.
ledger=ledger.split('\nrelease_history(){')[0]+'\n'
assert 'release_ledger(){' in ledger and 'release_compare(){' in ledger
f=D/'ledger-isolated.sh';f.write_text('set -uo pipefail\nSELF='+str(original)+'\nVERSION=0.0.100\n'+ledger+'\nrelease_compare\n')
for i in range(3):
 p=call(['bash',str(f)]);(D/f'ledger-run{i+1}.txt').write_text(p.stdout+p.stderr)
 report('isolated ledger run '+str(i+1),p.returncode==0,rc=p.returncode,bytes=len(p.stdout),sha256=hashlib.sha256(p.stdout.encode()).hexdigest())
# Fixture ADB never touches device. Keep production logic unchanged except HOME/PREFIX/PATH.
mock=r'''#!/data/data/com.termux/files/usr/bin/python
import sys,os,json
from pathlib import Path
d=Path(os.environ['FIXTURE']);p=d/'state.json';s=json.loads(p.read_text());a=sys.argv[1:]
if a[:2]==['-s','127.0.0.1:5555']:a=a[2:]
s['calls'].append(a)
def done(out='',rc=0):
 p.write_text(json.dumps(s)); print(out) if out else None;sys.exit(rc)
if a==['get-state']:
 s['states']+=1
 if s['scenario']=='offline':done('',1)
 if s['scenario']=='unauthorized':done('unauthorized')
 done('device')
if a[:1]==['connect']:done('fixture only')
if a[:2]==['shell','getprop']:
 k=a[2];values={'ro.product.device':'G05','ro.build.version.incremental':'AR71','ro.build.version.sdk':'30','ro.product.board':'C05','ro.board.platform':'mt5889','ro.product.name':'G05_4K_US','ro.software.version_id':'V8-T615T02-LF1V305','sys.boot_completed':'1'}
 if k=='sys.boot_completed':
  s['readiness']+=1
  if s['scenario']=='delay' and s['readiness']<3:done('0')
  if s['scenario']=='never_ready':done('0')
 if k=='ro.product.device' and s['scenario']=='wrong_device':done('OTHER')
 done(values.get(k,''))
if a==['shell','id','-u']:done('2000')
if a==['shell','pidof','shizuku_server']:done('5321' if s['server'] else '',0 if s['server'] else 1)
if len(a)==2 and a[0]=='shell' and 'libshizuku.so' in a[1]:
 s['starter']+=1;s['server']=s['scenario']!='starter_fail';done('',0 if s['server'] else 1)
if a[:1]==['push']:
 if s['scenario']=='export_fail':done('',1)
 s['exports']+=1;done()
if a[:2]==['shell','sha256sum']:done('fixture hash only')
done('',91)
'''
with tempfile.TemporaryDirectory(prefix='uas120-fixture-',dir=D) as tmp:
 t=Path(tmp);bin=t/'bin';bin.mkdir(); (t/'.android').mkdir();(t/'.tcl-system').mkdir();(t/'dev119-stage').mkdir()
 key=t/'.android/adbkey.pub';key.write_text('synthetic public key only\n'); (t/'.tcl-system/adb87-public.sha256').write_text(hashlib.sha256(key.read_bytes()).hexdigest()+'\n')
 a=bin/'adb';a.write_text(mock);a.chmod(0o700)
 sl=bin/'sleep';sl.write_text('#!/data/data/com.termux/files/usr/bin/bash\nexit 0\n');sl.chmod(0o700)
 fixture=src.replace('export HOME=/data/data/com.termux/files/home PREFIX=/data/data/com.termux/files/usr','export HOME='+str(t)+' PREFIX='+os.environ['PREFIX']).replace('export PATH="$PREFIX/bin:/system/bin"','export PATH="'+str(bin)+':$PREFIX/bin:/system/bin"')
 assert fixture!=src
 f=t/'startup.sh';f.write_text(fixture)
 env=dict(os.environ,FIXTURE=str(t));[env.pop(k,None) for k in ('ADB_VENDOR_KEYS','ADB_SERVER_SOCKET','ANDROID_ADB_SERVER_PORT','ANDROID_ADB_SERVER_ADDRESS')]
 for scenario,mode,expected,attempts,starter in [('delay','test',0,3,0),('offline','boot',2,3,0),('never_ready','test',2,3,0),('unauthorized','boot',2,1,0),('wrong_device','boot',2,1,0),('restore','boot',0,1,1),('starter_fail','boot',2,1,1),('export_fail','boot',0,1,0)]:
  state=dict(scenario=scenario,states=0,readiness=0,starter=0,exports=0,server=scenario not in ('restore','starter_fail'),calls=[])
  (t/'state.json').write_text(json.dumps(state))
  p=call(['bash',str(f),mode],env=env);s=json.loads((t/'state.json').read_text());n=p.stdout.count('ATTEMPT=')
  ok=p.returncode==expected and n==attempts and s['starter']==starter
  report('fixture '+scenario,ok,rc=p.returncode,attempts=n,starter_calls=s['starter'],export_pending='EXPORT pending' in p.stdout,adb_calls=len(s['calls']))
 # lock held by independent process.
 import fcntl
 with (t/'dev119-stage/startup.lock').open('w') as lock:
  fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
  p=call(['bash',str(f),'test'],env=env)
  report('fixture duplicate lock',p.returncode==2 and 'HOLD duplicate' in p.stdout,rc=p.returncode)
 # wrong synthetic public key must stop before ADB.
 key.write_text('mismatch')
 p=call(['bash',str(f),'test'],env=env)
 report('fixture key mismatch',p.returncode==2 and 'HOLD key continuity' in p.stdout,rc=p.returncode)
(D/'regression-results.json').write_text(json.dumps(results,indent=2)+'\n')
print('SUMMARY',sum(x['passed'] for x in results),'/',len(results),'isolated checks')
