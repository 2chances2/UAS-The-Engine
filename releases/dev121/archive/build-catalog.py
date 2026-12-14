from pathlib import Path
import json,sqlite3,hashlib,urllib.request,re,collections
D=Path.home()/'.tcl-system/expansion121'; data=json.loads((D/'upstream-catalogs.json').read_text())
for x in data:
 try:
  u='https://raw.githubusercontent.com/'+x['repo']+'/'+x['commit']+'/LICENSE'
  with urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'UAS-research'}),timeout=12) as r:b=r.read(500000)
  x['license_file_sha256']=hashlib.sha256(b).hexdigest()
  x['license_heading']=b.decode('utf8','replace').splitlines()[:4]
  (D/(x['repo'].split('/')[1]+'-LICENSE.txt')).write_bytes(b)
 except Exception as e:x['license_error']=str(e)
(D/'upstream-catalogs.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
ref={'brand':'TCL','model':'75Q750G','device':'G05','board':'C05','platform':'mt5889','hardware':'MT9615','firmware':'V8-T615T02-LF1V305','incremental':'AR71','sdk':30,'abi':'armeabi-v7a,armeabi'}
def match(x):return all(x.get(k)==v for k,v in ref.items() if k!='model')
assert match(ref) and not match(dict(ref,board='OTHER')) and not match(dict(ref,abi='arm64-v8a')) and not match(dict(ref,sdk=34))
db=sqlite3.connect(D/'hardware-research.sqlite3');db.execute('create table if not exists catalog(source text, id text, name text, sdk integer, payload text, status text, primary key(source,id))');db.execute('create table if not exists reference(identity text primary key, payload text)')
for source in data:
 for item in source['models']:
  row={'id':item,'name':item} if isinstance(item,str) else item
  db.execute('insert or replace into catalog values(?,?,?,?,?,?)',(source['repo'],row['id'],row['name'],row.get('sdk'),json.dumps(row,ensure_ascii=False),'RESEARCH_ONLY'))
db.execute('insert or replace into reference values(?,?)',('TCL-75Q750G-G05-C05',json.dumps(ref)));db.commit()
assert db.execute('pragma integrity_check').fetchone()[0]=='ok'
counts=db.execute('select source,count(*) from catalog group by source').fetchall();db.close()
summary={'reference':ref,'sources':[{k:v for k,v in x.items() if k not in ('tree_paths','models')}|{'entries':len(x['models'])} for x in data],'counts':counts,'unique_ids':len(set(str(m if isinstance(m,str) else m['id']) for x in data for m in x['models'])),'fingerprint_tests':'4/4 exact match and negative fixtures','database_integrity':'ok','note':'Imported index metadata only. No debloat lists executed, no cross-brand runtime acceptance.'}
(D/'catalog-summary.json').write_text(json.dumps(summary,ensure_ascii=False,indent=2)+'\n')
# portable metadata catalog, no package lists, no commands
(D/'model-index.json').write_text(json.dumps({'sources':[{'repo':x['repo'],'commit':x['commit'],'models':x['models']} for x in data]},ensure_ascii=False,indent=2)+'\n')
print(json.dumps(summary,ensure_ascii=False),flush=True)
