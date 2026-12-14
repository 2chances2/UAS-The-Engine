from pathlib import Path
import re,json,hashlib,tarfile,gzip,io,base64,sqlite3
H=Path.home(); root=H/'.tcl-system'; D=root/'archive122'; D.mkdir(exist_ok=True)
allow={121:['build-catalog.py','catalog-import.py','catalog-summary.json','cleanyourtv-LICENSE.txt','dev121-engineering-report.txt','dev121-manifest.sha256','dev121-queue.json','dev121-xda-manifest.sha256','dev121-xda-research.json','dev121-xda-research.md','hardware-research.sqlite3','integration-registry.json','model-discovery-index.json','model-index.json','native-inventory.txt','platform-gates.md','queue-original.json','tellyscope-devices-LICENSE.txt','tellyscope-upstream-manifest.json','upstream-catalogs.json','wave1-results.json'],122:['apk-check.txt','apps.txt','consent-inspection.txt','dev122-engineering-report.txt','dev122-evolution-interface.html','dev122-findings.txt','dev122-integration-registry.json','dev122-manifest.sha256','dev122-performance-matrix.md','dev122-queue.json','dev122-root-unlock-research.md','dev122-root-unlock-research.sha256','dev122-scheduler.py','dev122-usb-service-research.md','dev122-usb-service-research.sha256','native-evidence.txt','preflight.txt','profiler.txt','scheduler-results.txt','targeted.txt','trace-stderr.txt','wave2-results.json']}
sha=lambda b:hashlib.sha256(b).hexdigest()
# Raw trace preserved locally. Text logs redact device-specific randomized APK paths and transient ActivityRecord ids.
def sanitize(s):
 s=re.sub(r'/data/app/~~[^\s/]+/([A-Za-z0-9_.]+)-[A-Za-z0-9_=-]+/base\.apk',r'/data/app/[redacted]/\1/base.apk',s)
 s=re.sub(r'ActivityRecord\{[a-f0-9]+ u\d+ ([^\s}]+) t\d+\}',r'ActivityRecord{[redacted] \1}',s)
 s=re.sub(r'\b72fb73cf-5e08-45c1-b6ab-85e4eeea82bf\b','[boot-id preserved locally]',s)
 return s
items={}; inv=[]
for n,names in allow.items():
 for name in names:
  p=root/f'expansion{n}'/name;b=p.read_bytes();out=b
  if name.endswith('.txt') and not name.endswith('LICENSE.txt'):
   out=sanitize(b.decode()).encode()
  # No private keys, credentials or bearer tokens. Fixed source files can mention the words, not actual tokens.
  if re.search(rb'-----BEGIN (?:[A-Z ]+ )?PRIVATE KEY-----|gh[pousr]_[A-Za-z0-9]{25,}|github_pat_[A-Za-z0-9_]{30,}|AKIA[A-Z0-9]{16}|Authorization:\s*Bearer\s+[A-Za-z0-9._-]{20,}',out,re.I):raise ValueError('credential-like text: '+name)
  dest=f'dev{n}/{name}';items[dest]=out;inv.append({'path':dest,'bytes':len(out),'sha256':sha(out),'original_sha256':sha(b),'redacted':out!=b})
trace=root/'expansion122/sched-capture.pftrace'
assert sha(trace.read_bytes())=='23dfc9c0684b7f5279c3c40aae6cae91818ebc93338c6697d930eed31e3b9d98'
with sqlite3.connect(root/'expansion121/hardware-research.sqlite3') as db:assert db.execute('pragma integrity_check').fetchone()[0]=='ok'
queue=json.loads(items['dev122/dev122-queue.json']);assert len(queue['tasks'])==130 and queue['counts']=={'PARTIAL':23,'PASS':16,'HOLD':1,'QUEUED':90}
manifest={'schema':1,'scope':'DEV121-122 consolidated research archive; original DEV100-120 retained in prior project archives','files':inv,'local_only':[{'name':trace.name,'bytes':trace.stat().st_size,'sha256':sha(trace.read_bytes()),'reason':'raw process-level trace; private device evidence'},{'name':'trace.pftrace','reason':'287-byte rejected stdout diagnostics, not valid trace; retained locally'}],'omitted':'temporary transport packs, locks, APK binaries, original unredacted logs; source manifests record original hashes, archive manifest records exported hashes','queue_counts':queue['counts']}
m=(json.dumps(manifest,indent=2,ensure_ascii=False)+'\n').encode();items['ARCHIVE-MANIFEST.json']=m
buf=io.BytesIO()
with gzip.GzipFile(fileobj=buf,mode='wb',mtime=0) as gz:
 with tarfile.open(fileobj=gz,mode='w') as tar:
  for name,b in sorted(items.items()):
   t=tarfile.TarInfo(name);t.size=len(b);t.mtime=0;t.mode=0o644;tar.addfile(t,io.BytesIO(b))
archive=buf.getvalue()
with tarfile.open(fileobj=io.BytesIO(archive),mode='r:gz') as tar:
 assert len(tar.getmembers())==len(items)
 for name,b in items.items():assert tar.extractfile(name).read()==b
(D/'dev121-122-consolidated.tar.gz').write_bytes(archive);(D/'ARCHIVE-MANIFEST.json').write_bytes(m)
# ASCII transfer chunks, not displayed as user-facing data.
b64=base64.b64encode(archive).decode(); (D/'archive-transfer.txt').write_text('\n'.join(b64[i:i+16000] for i in range(0,len(b64),16000))+'\n')
# Selected human-readable files plus original sources/scripts for normal repository browsing.
paths=['dev121/build-catalog.py','dev121/catalog-import.py','dev121/wave1-results.json','dev122/dev122-root-unlock-research.md','dev122/dev122-usb-service-research.md','dev122/dev122-engineering-report.txt','dev122/wave2-results.json','dev122/profiler.txt','dev122/targeted.txt','dev122/native-evidence.txt','dev122/apps.txt','dev122/apk-check.txt','dev122/consent-inspection.txt','dev122/preflight.txt','ARCHIVE-MANIFEST.json']
packs=[];pack={};size=0
for name in paths:
 b=items[name];v={'sha256':sha(b),'content':b.decode()}
 if size+len(b)>36000 and pack:packs.append(pack);pack={};size=0
 pack[name]=v;size+=len(b)
if pack:packs.append(pack)
for i,p in enumerate(packs):(D/f'pack-{i}.json').write_text(json.dumps(p,ensure_ascii=False)+'\n')
print(json.dumps({'files':len(inv),'archive_bytes':len(archive),'archive_sha256':sha(archive),'transfer_lines':(len(b64)+15999)//16000,'packs':len(packs),'redacted':[x['path'] for x in inv if x['redacted']]}))
