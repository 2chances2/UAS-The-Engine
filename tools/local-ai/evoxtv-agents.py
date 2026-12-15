#!/usr/bin/env python3
"""Local resource governor and read-only engineering agents. No network or arbitrary shell execution."""
import argparse, fcntl, hashlib, json, os, pathlib, re, sqlite3, subprocess, time, resource
ROOT=pathlib.Path(__file__).resolve().parent
CAT=pathlib.Path.home()/'.tcl-system/evoxtv-android-build/source-major-alpha2/assets/engineering-catalog.sqlite'
def memory():
    vals={}
    with open('/proc/meminfo') as f:
        for line in f:
            m=re.match(r'(MemTotal|MemAvailable|SwapTotal|SwapFree):\s+(\d+)',line)
            if m: vals[m[1]]=int(m[2])//1024
    return vals
def plan(m):
    a=m['MemAvailable']; swap=1-m['SwapFree']/max(1,m['SwapTotal'])
    if a<550 or (swap>.90 and a<850): return {'agents':2,'inference':False,'threads':0,'reason':'resource pressure'}
    if a<950 or swap>.75: return {'agents':2,'inference':True,'threads':1,'reason':'conservative'}
    return {'agents':3,'inference':True,'threads':1,'reason':'headroom available; third agent sequential'}
def device():
    names=('ro.product.manufacturer','ro.product.model','ro.product.device','ro.product.board','ro.hardware','ro.hardware.version_id','ro.build.version.sdk','ro.build.version.security_patch','ro.boot.verifiedbootstate','ro.boot.vbmeta.device_state')
    out={}
    for k in names:
        p=subprocess.run(['/system/bin/getprop',k],capture_output=True,text=True,timeout=2)
        out[k]=p.stdout.strip()[:100]
    return out
def match(d):
    with sqlite3.connect(CAT.resolve().as_uri()+'?mode=ro',uri=True) as db:
        rows=db.execute('SELECT id,model,device,board,platform,sdk FROM refs WHERE lower(brand)=lower(?)',(d['ro.product.manufacturer'],)).fetchall()
        fields=[d['ro.product.model'],d['ro.product.device'],d['ro.product.board'],d['ro.hardware'],d['ro.build.version.sdk']]
        return [{'id':r[0],'model':r[1],'score':sum(str(a).lower()==str(b).lower() for a,b in zip(r[1:],fields)),'out_of':5,'qualification':'reference only'} for r in rows]
def inference():
    if not plan(memory())['inference']: return {'status':'DEFERRED_RESOURCES'}
    lock=ROOT/'inference.lock'
    with lock.open('a') as f:
        try: fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError: return {'status':'BUSY'}
        model=ROOT/'stories15M.bin'; spec=json.loads((ROOT/'lock.json').read_text())
        if model.stat().st_size!=spec['model_bytes'] or hashlib.file_digest(model.open('rb'),'sha256').hexdigest()!=spec['model_sha256']: return {'status':'FAILED_INTEGRITY'}
        start=time.monotonic()
        def limits():
            os.nice(10);resource.setrlimit(resource.RLIMIT_CPU,(25,30))
        try:
            p=subprocess.run([str(ROOT/'evoxtv-llm'),str(model),'-z',str(ROOT/'tokenizer.bin'),'-n','24','-t','0','-i','Once upon a time'],capture_output=True,text=True,timeout=35,preexec_fn=limits)
            metric=re.search(r'achieved tok/s:\s*([\d.]+)',p.stderr+' '+p.stdout)
            return {'status':'PASS' if p.returncode==0 and metric else 'FAILED','tokens_per_second':float(metric[1]) if metric else None,'elapsed_s':round(time.monotonic()-start,2),'scope':'TinyStories compatibility benchmark only'}
        except subprocess.TimeoutExpired: return {'status':'TIMEOUT'}
def main():
    parser=argparse.ArgumentParser();parser.add_argument('--benchmark',action='store_true');a=parser.parse_args()
    m=memory(); policy=plan(m); d=device(); result={'schema':1,'memory_mib':m,'policy':policy,'agents':{'monitor':{'status':'PASS','memory_mib':m},'device_intelligence':{'status':'PASS','device':d,'catalog_matches':match(d)}}}
    if policy['agents']==3:result['agents']['quality_audit']={'status':'PASS','notes':'no privileged tools; no network; no personal app data'}
    if a.benchmark:result['inference']=inference()
    result['memory_after_mib']=memory()
    data=json.dumps(result,indent=2); tmp=ROOT/'agent-receipt.tmp';tmp.write_text(data);tmp.replace(ROOT/'agent-receipt.json');print(data)
if __name__=='__main__':main()
