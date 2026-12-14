from pathlib import Path
import json,urllib.request,concurrent.futures,hashlib,subprocess
D=Path.home()/'.tcl-system/expansion121'
def get(url):
 req=urllib.request.Request(url,headers={'User-Agent':'UAS-DEV121-research','Accept':'application/vnd.github+json'})
 with urllib.request.urlopen(req,timeout=12) as r:
  b=r.read(8*1024*1024+1)
  if len(b)>8*1024*1024:raise ValueError('size gate')
  return b
def repo(name):
 o={'repo':name,'url':'https://github.com/'+name}
 try:
  j=json.loads(get('https://api.github.com/repos/'+name));o.update(default_branch=j['default_branch'],license=(j.get('license') or {}).get('spdx_id'),archived=j['archived'])
  ref=json.loads(get('https://api.github.com/repos/'+name+'/commits/'+j['default_branch']))['sha'];o['commit']=ref
  tree=json.loads(get('https://api.github.com/repos/'+name+'/git/trees/'+ref+'?recursive=1'))
  o['tree_truncated']=tree.get('truncated');o['tree_paths']=[x['path'] for x in tree['tree'] if x['type']=='blob']
  if name.lower().endswith('cleanyourtv'):
   o['models']=sorted(set(x.split('/')[1] for x in o['tree_paths'] if x.startswith('examples/') and len(x.split('/'))>=3))
  else:
   o['manifest_candidates']=[p for p in o['tree_paths'] if p in ('manifest.json','index.json','devices.json') or p.endswith('/manifest.json')]
   for p in o['manifest_candidates'][:1]:
    raw=get('https://raw.githubusercontent.com/'+name+'/'+ref+'/'+p)
    (D/'tellyscope-upstream-manifest.json').write_bytes(raw)
    m=json.loads(raw);o['manifest_sha256']=hashlib.sha256(raw).hexdigest();o['manifest_path']=p
    o['models']=[{k:x.get(k) for k in ('id','name','match','sdk','file','sha256')} for x in m.get('devices',[]) if isinstance(x,dict)]
 except Exception as e:o['error']=str(e)
 return o
with concurrent.futures.ThreadPoolExecutor(max_workers=2) as ex:
 data=list(ex.map(repo,['Gathin23/cleanyourtv','man15h/tellyscope-devices']))
for x in data:
 print(x['repo'],x.get('commit'),x.get('license'),'models',len(x.get('models',[])),'manifest',x.get('manifest_path'), 'error',x.get('error'),flush=True)
(D/'upstream-catalogs.json').write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
