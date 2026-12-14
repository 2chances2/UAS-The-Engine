#!/usr/bin/env python3
import importlib.util,json,pathlib,tempfile,hashlib,sys
P=pathlib.Path(__file__).resolve().parents[1]
s=importlib.util.spec_from_file_location('uas',P/'cli/uas.py');m=importlib.util.module_from_spec(s);s.loader.exec_module(m)
q=m.load(sys.argv[1]);assert m.validate(q)=={'PARTIAL':37,'PASS':21,'HOLD':2,'QUEUED':70}
assert len(m.plan(q))==20 and m.plan(q)[0]['id']=='061' and m.plan(q)[-1]['id']=='080'
assert len(m.plan(q,1))==1
try:m.plan(q,21)
except ValueError:pass
else:raise AssertionError('wave cap')
assert m.gate({'mutation':True})=='HOLD_OWNER_REVIEW'
assert m.gate({})=='HOLD_SOURCE_COMMIT'
r={k:True for k in ('source_commit','license_reviewed','publisher_verified','dependencies_reviewed','device_identity','evidence_hash','rollback_reviewed')}
assert m.gate(r)=='READY_FOR_SCOPED_REVIEW'
with tempfile.TemporaryDirectory() as d:
 p=pathlib.Path(d);(p/'a').write_text('test');(p/'sum').write_text(hashlib.sha256(b'test').hexdigest()+'  a\n');assert m.verify(p,p/'sum')=={'a':True}
 (p/'a').write_text('changed');assert m.verify(p,p/'sum')=={'a':False}
 (p/'sum').write_text('0'*64+'  ../outside\n')
 try:m.verify(p,p/'sum')
 except ValueError:pass
 else:raise AssertionError('path traversal')
print('10/10 scoped fixture groups passed; no hardware changes')
