from pathlib import Path
import json,sqlite3,hashlib,re,subprocess
D=Path.home()/'.tcl-system/expansion123'; H=Path.home()
s=json.loads((D/'remote-status.json').read_text())
expected=(H/'.tcl-system/adb87-public.sha256').read_text().split()[0]
actual=hashlib.sha256((H/'.android/adbkey.pub').read_bytes()).hexdigest()
assert expected==actual
# Record only key continuity outcome, never key bytes or a key fingerprint.
device={'id':'TCL-75Q750G-G05-C05','identity':s['identity'],'transport':'authorized local ADB','key_continuity':True,'peer_enrollment':'manual only','remote_v2':'TCP reachable; not authenticated','ssh':'not installed','scope':'read-only'}
def admit(entry):return entry.get('identity')==s['identity'] and entry.get('key_continuity') is True and entry.get('transport')=='authorized local ADB'
assert admit(device) and not admit(dict(device,key_continuity=False)) and not admit(dict(device,identity={})) and not admit(dict(device,transport='unknown'))
with sqlite3.connect(D/'network-registry.sqlite3') as db:
 db.execute('create table if not exists devices(id text primary key, payload text not null)')
 db.execute('insert or replace into devices values(?,?)',(device['id'],json.dumps(device)))
 assert db.execute('pragma integrity_check').fetchone()[0]=='ok'
with sqlite3.connect(D/'network-registry.sqlite3') as db:assert json.loads(db.execute('select payload from devices where id=?',(device['id'],)).fetchone()[0])==device
(D/'network-registry.json').write_text(json.dumps({'devices':[device],'fixtures':'4/4','credential_storage':'none','unqualified_peers':'HOLD'},indent=2)+'\n')
print('registry 4/4 fixtures, persisted one already-authorized reference; integrity OK')
