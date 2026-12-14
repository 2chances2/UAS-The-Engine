#!/usr/bin/env python3
"""UAS read-only infrastructure CLI. No shell, network or deployment actions."""
import argparse,collections,json,hashlib,pathlib,sys
def load(p):return json.loads(pathlib.Path(p).read_text())
def validate(q):
 t=q['tasks']; assert len(t)==130 and len({x['id'] for x in t})==130
 assert all(x['status'] in ('PASS','PARTIAL','HOLD','QUEUED') for x in t)
 counts=dict(collections.Counter(x['status'] for x in t))
 assert counts==q['counts'];return counts
def plan(q,limit=20):
 validate(q)
 if not 1<=limit<=20:raise ValueError('wave cap is 20')
 return [{'id':x['id'],'name':x['name'],'sector':x['sector'],'disposition':'candidate; prerequisites must be verified'} for x in q['tasks'] if x.get('selected') and x['status']=='QUEUED'][:limit]
def gate(r):
 if r.get('mutation') or r.get('protected'):return 'HOLD_OWNER_REVIEW'
 for field in ('source_commit','license_reviewed','publisher_verified','dependencies_reviewed','device_identity','evidence_hash','rollback_reviewed'):
  if not r.get(field):return 'HOLD_'+field.upper()
 return 'READY_FOR_SCOPED_REVIEW'
def verify(root,manifest):
 root=pathlib.Path(root).resolve();out={}
 for line in pathlib.Path(manifest).read_text().splitlines():
  if not line.strip():continue
  digest,name=line.split(None,1);p=(root/name.strip()).resolve()
  if not p.is_relative_to(root):raise ValueError('manifest path escape')
  out[name.strip()]=p.is_file() and hashlib.sha256(p.read_bytes()).hexdigest()==digest
 return out
def main():
 p=argparse.ArgumentParser(); sub=p.add_subparsers(dest='action',required=True)
 s=sub.add_parser('status');s.add_argument('queue')
 s=sub.add_parser('plan');s.add_argument('queue');s.add_argument('--limit',type=int,default=20)
 s=sub.add_parser('gate');s.add_argument('record')
 s=sub.add_parser('verify');s.add_argument('root');s.add_argument('manifest')
 a=p.parse_args()
 if a.action=='status':r=validate(load(a.queue))
 elif a.action=='plan':r=plan(load(a.queue),a.limit)
 elif a.action=='gate':r=gate(load(a.record))
 else:r=verify(a.root,a.manifest)
 print(json.dumps(r,indent=2));return 2 if a.action=='verify' and not all(r.values()) else 0
if __name__=='__main__':sys.exit(main())
