from pathlib import Path
import urllib.request,json,hashlib,concurrent.futures
D=Path.home()/'.tcl-system/expansion123'
repos=['man15h/tellyscope','tronikos/androidtvremote2','JeffLIrion/python-androidtv','Genymobile/scrcpy','android/skills','addyosmani/agent-skills','ohernandezdev/android-tv-tune','openai/evals','karpathy/autoresearch','Graphify-Labs/graphify','mksglu/context-mode']
def get(url):
 with urllib.request.urlopen(urllib.request.Request(url,headers={'User-Agent':'UAS-DEV123-research','Accept':'application/vnd.github+json'}),timeout=10) as r:
  b=r.read(2000000)
  return b
def inspect(repo):
 o={'repo':repo,'url':'https://github.com/'+repo,'execution':'NONE'}
 try:
  meta=json.loads(get('https://api.github.com/repos/'+repo)); o.update(license=(meta.get('license') or {}).get('spdx_id'),branch=meta['default_branch'],archived=meta['archived'])
  commit=json.loads(get('https://api.github.com/repos/'+repo+'/commits/'+o['branch']))['sha'];o['commit']=commit
  tree=json.loads(get('https://api.github.com/repos/'+repo+'/git/trees/'+commit+'?recursive=1'))
  paths=[x['path'] for x in tree['tree'] if x['type']=='blob']
  o['skills']=[p for p in paths if p.endswith('/SKILL.md') or p=='SKILL.md'];o['tree_truncated']=tree.get('truncated')
  wanted=[p for p in paths if p.lower() in ('readme.md','license','license.md','pyproject.toml','package.json')][:6]
  if repo.endswith('android-tv-tune'):wanted+=o['skills'][:3]
  o['files']=[]
  for p in wanted:
   try:
    raw=get('https://raw.githubusercontent.com/'+repo+'/'+commit+'/'+p)
    o['files'].append({'path':p,'sha256':hashlib.sha256(raw).hexdigest(),'bytes':len(raw)})
    # Source snapshots local only, not executable or injected as agent instructions.
    d=D/'upstream'/repo.replace('/','__');d.mkdir(parents=True,exist_ok=True);(d/p.replace('/','__')).write_bytes(raw)
   except Exception as e:o['files'].append({'path':p,'error':str(e)})
 except Exception as e:o['error']=str(e)
 return o
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as ex:out=list(ex.map(inspect,repos))
(D/'upstream-provenance.json').write_text(json.dumps(out,indent=2)+'\n')
for r in out: print(r['repo'],r.get('license'),r.get('commit','')[:12],len(r.get('skills',[])),len(r.get('files',[])),r.get('error',''),flush=True)
