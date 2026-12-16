"""Compact receipts with private persistent output; no automatic cache reuse."""
import os, json, subprocess, time, fcntl, tempfile
from pathlib import Path
def run(argv, directory, timeout=60):
    root=Path(directory); root.mkdir(mode=0o700,parents=True,exist_ok=True)
    start=time.monotonic()
    with open(root/'worker.lock','a') as lock:
        try: fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError: return {'status':'busy'}
        fd,path=tempfile.mkstemp(prefix='run-',suffix='.log',dir=root)
        with os.fdopen(fd,'wb') as log:
            try:
                r=subprocess.run(argv,stdout=log,stderr=subprocess.STDOUT,timeout=timeout)
                result={'status':'pass' if r.returncode==0 else 'fail','exit':r.returncode}
            except subprocess.TimeoutExpired: result={'status':'timeout'}
            except OSError: result={'status':'launch_error'}
        result.update(ms=round((time.monotonic()-start)*1000),log=Path(path).name)
        with open(root/'receipts.jsonl','a') as f: f.write(json.dumps(result)+'\n')
        return result
