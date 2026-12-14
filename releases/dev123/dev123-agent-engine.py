#!/data/data/com.termux/files/usr/bin/python
"""DEV123 read-only remote adapter and offline agent routing/memory candidate."""
from pathlib import Path
import argparse,subprocess,hashlib,json,sqlite3,socket,time
D=Path.home()/'.tcl-system/expansion123'
ADB=['adb','-s','127.0.0.1:5555']
IDENTITY={'ro.product.device':'G05','ro.product.board':'C05','ro.software.version_id':'V8-T615T02-LF1V305','ro.build.version.sdk':'30','ro.product.cpu.abilist':'armeabi-v7a,armeabi'}
def adb(*args):
 p=subprocess.run(ADB+list(args),capture_output=True,text=True,timeout=8,check=True)
 return p.stdout.strip()
def device():
 p={k:adb('shell','getprop',k) for k in IDENTITY}
 if p!=IDENTITY or adb('shell','id','-u')!='2000':raise RuntimeError('identity mismatch')
 return p
def route(task,completed):
 if task.get('mutation') or task.get('scope') not in {'research','read-only','fixture'}:return 'HOLD_POLICY'
 if not set(task.get('dependencies',[]))<=set(completed):return 'HOLD_DEPENDENCY'
 if task.get('external') and not task.get('qualified'):return 'HOLD_EXTERNAL'
 return {'architecture':'architecture-review','hardware':'hardware-audit','qa':'qa-evidence'}.get(task.get('sector'),'HOLD_UNKNOWN')
def memory(db,key,evidence,status):
 if status not in {'PASS','PARTIAL','HOLD'} or not evidence:raise ValueError('evidence required')
 h=hashlib.sha256(evidence.encode()).hexdigest()
 db.execute('insert or ignore into evidence values(?,?,?,?)',(key,h,status,evidence))
 return h
def schema(db):
 db.execute('create table if not exists evidence(task text,sha256 text,status text,content text,primary key(task,sha256))')
def selftest():
 cases=[({'scope':'fixture','sector':'qa'},[],'qa-evidence'),({'scope':'read-only','sector':'hardware'},[],'hardware-audit'),({'scope':'research','sector':'architecture'},[],'architecture-review'),({'scope':'fixture','sector':'qa','mutation':True},[],'HOLD_POLICY'),({'scope':'fixture','sector':'qa','dependencies':['A']},[],'HOLD_DEPENDENCY'),({'scope':'fixture','sector':'qa','dependencies':['A']},['A'],'qa-evidence'),({'scope':'research','sector':'qa','external':True},[],'HOLD_EXTERNAL'),({'scope':'research','sector':'unknown'},[],'HOLD_UNKNOWN')]
 for t,c,w in cases:assert route(t,c)==w
 with sqlite3.connect(':memory:') as db:
  schema(db);h=memory(db,'fixture','sample','PASS');assert memory(db,'fixture','sample','PASS')==h;assert db.execute('select count(*) from evidence').fetchone()[0]==1
  try:memory(db,'bad','','PASS')
  except ValueError:pass
  else:raise AssertionError('missing evidence accepted')
  assert db.execute('pragma integrity_check').fetchone()[0]=='ok'
 # Independent review fixtures, not model evaluations.
 print(json.dumps({'routing_cases':8,'memory_cases':3,'total':11,'passed':11,'scope':'deterministic policy and SQLite fixtures, no LLM calls'}))
def status():
 p=device()
 # Local-only service availability, no TLS exchange, pairing, command transmission or LAN discovery.
 ports={}
 for port in (6466,6467):
  with socket.socket(socket.AF_INET,socket.SOCK_STREAM) as s:
   s.settimeout(1);ports[str(port)]=s.connect_ex(('127.0.0.1',port))
 result={'reference':'TCL-75Q750G','identity':p,'transport':'existing authorized ADB loopback','remote_tcp_connect_rc':ports,'scope':'TCP reachability only; no pairing/session authentication','remote_service_version':next((l.strip() for l in adb('shell','dumpsys','package','com.google.android.tv.remote.service').splitlines() if 'versionName=' in l),'unknown')}
 print(json.dumps(result));(D/'remote-status.json').write_text(json.dumps(result,indent=2)+'\n')
def persist():
 p=device(); evidence=(D/'remote-status.json').read_text()
 with sqlite3.connect(D/'evidence-memory.sqlite3') as db:
  schema(db);memory(db,'042',evidence,'PARTIAL')
  for n in ['remote-inventory.txt','upstream-provenance.json']:
   if (D/n).exists():memory(db,'DEV123-'+n,(D/n).read_text(),'PARTIAL')
  assert db.execute('pragma integrity_check').fetchone()[0]=='ok'
  print(json.dumps({'records':db.execute('select count(*) from evidence').fetchone()[0],'integrity':'ok','note':'persistent evidence, not self-training or autonomous execution'}))
if __name__=='__main__':
 a=argparse.ArgumentParser();a.add_argument('mode',choices=['selftest','status','persist']);mode=a.parse_args().mode;{'selftest':selftest,'status':status,'persist':persist}[mode]()
