from pathlib import Path
import urllib.request,json,hashlib,concurrent.futures
D=Path.home()/'.tcl-system/infrastructure123';D.mkdir(exist_ok=True)
repos={'fugueti-tv':'fugueti/tv','openshelf':'wingedpanther/openshelf','android-tv-detox':'Potowai/android-tv-detox','accueil':'sway-agency/tv','earc-volume':'nbrideau/EARC-Volume-Manager','tv-firewall':'FirstMistborn/tv-firewall-releases','smart-connections':'brianpetro/obsidian-smart-connections','open-connections':'GoBeromsu/obsidian-open-connections'}
def get(u):
 with urllib.request.urlopen(urllib.request.Request(u,headers={'User-Agent':'UAS-source-intake','Accept':'application/vnd.github+json'}),timeout=12) as r:return r.read(2000000)
def inspect(item):
 name,repo=item;o={'id':name,'repo':repo,'url':'https://github.com/'+repo,'status':'RESEARCH_ONLY','source_execution':False}
 try:
  meta=json.loads(get('https://api.github.com/repos/'+repo));o.update(default_branch=meta['default_branch'],license=(meta.get('license') or {}).get('spdx_id'),archived=meta['archived'],fork=meta['fork'])
  o['commit']=json.loads(get('https://api.github.com/repos/'+repo+'/commits/'+o['default_branch']))['sha']
  tree=json.loads(get('https://api.github.com/repos/'+repo+'/git/trees/'+o['commit']+'?recursive=1')); paths=[x['path'] for x in tree['tree'] if x['type']=='blob'];o['tree_truncated']=tree.get('truncated');o['file_count']=len(paths)
  o['files']=[]
  wanted=[p for p in paths if '/' not in p and (p.lower().startswith('readme') or p.lower().startswith('license') or p in ('package.json','build.gradle.kts','build.gradle'))]+[p for p in paths if p.endswith(('app/build.gradle.kts','app/build.gradle','app/src/main/AndroidManifest.xml'))]
  for p in wanted[:8]:
   try:
    b=get('https://raw.githubusercontent.com/'+repo+'/'+o['commit']+'/'+p)
    o['files'].append({'path':p,'sha256':hashlib.sha256(b).hexdigest(),'bytes':len(b)})
    if p.endswith(('build.gradle','build.gradle.kts')):
     import re
     matches=re.findall(r'\b(?:minSdk(?:Version)?|targetSdk(?:Version)?|compileSdk(?:Version)?)\s*[=( ]\s*\d+',b.decode(errors='replace'));o.setdefault('sdk_literals',[]).extend(matches)
    d=D/'upstream'/name;d.mkdir(parents=True,exist_ok=True);(d/p.replace('/','__')).write_bytes(b)
   except Exception as e:o['files'].append({'path':p,'error':str(e)})
 except Exception as e:o['error']=str(e)
 return o
with concurrent.futures.ThreadPoolExecutor(max_workers=4) as e:out=list(e.map(inspect,repos.items()))
(D/'upstream-intake.json').write_text(json.dumps(out,indent=2)+'\n')
for o in out:print(o['id'],o.get('commit','')[:12],o.get('license'),o.get('file_count'),o.get('sdk_literals'),o.get('error',''),flush=True)
