#!/data/data/com.termux/files/usr/bin/python
"""DEV122 isolated scheduler candidate. Read-only fixed jobs, never a boot hook."""
import argparse,fcntl,json,os,re,shutil,subprocess,sys,time
from pathlib import Path
ROOT=Path.home()/'.tcl-system/expansion122'
ADB=['adb','-s','127.0.0.1:5555']
JOBS={'identity':['shell','getprop','ro.product.device'],'memory':['shell','cat','/proc/meminfo'],'thermal':['shell','dumpsys','thermalservice']}
def decide(mem,free,thermal,identity=True):
    if not identity:return 'HOLD_IDENTITY'
    if thermal is None or thermal>=3:return 'HOLD_THERMAL'
    if mem<512*1024:return 'HOLD_MEMORY'
    if free<1024**3:return 'HOLD_STORAGE'
    return 'READY'
def run(args,seconds=8):
    return subprocess.run(ADB+args,text=True,capture_output=True,timeout=seconds)
def fixtures():
    assert decide(900000,2*1024**3,0)=='READY'
    assert decide(900000,2*1024**3,0,False)=='HOLD_IDENTITY'
    assert decide(100000,2*1024**3,0)=='HOLD_MEMORY'
    assert decide(900000,1024,0)=='HOLD_STORAGE'
    assert decide(900000,2*1024**3,3)=='HOLD_THERMAL'
    assert decide(900000,2*1024**3,None)=='HOLD_THERMAL'
    with (ROOT/'scheduler-fixture.lock').open('w') as a,(ROOT/'scheduler-fixture.lock').open('r') as b:
        fcntl.flock(a,fcntl.LOCK_EX|fcntl.LOCK_NB)
        try:fcntl.flock(b,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError:pass
        else:raise AssertionError('duplicate lock accepted')
    print(json.dumps({'fixtures':'7/7','scope':'policy + lock; no external jobs'}))
def main():
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['selftest','status']);a=p.parse_args()
    if a.mode=='selftest':fixtures();return
    with (ROOT/'scheduler.lock').open('w') as lock:
        try:fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError:print('HOLD_DUPLICATE');return 2
        # Exact current reference guard. No user-supplied commands or mutable actions.
        keys={'ro.product.device':'G05','ro.product.board':'C05','ro.software.version_id':'V8-T615T02-LF1V305','ro.build.version.sdk':'30','ro.product.cpu.abilist':'armeabi-v7a,armeabi'}
        try:
            identity=all((x:=run(['shell','getprop',k])).returncode==0 and x.stdout.strip()==v for k,v in keys.items())
            if not identity:print('HOLD_IDENTITY');return 2
            m=run(JOBS['memory']);t=run(JOBS['thermal'])
            if m.returncode or t.returncode:print('HOLD_READ');return 2
            mm=re.search(r'^MemAvailable:\s+(\d+)',m.stdout,re.M);tt=re.search(r'^Thermal Status:\s+(\d+)',t.stdout,re.M)
            if not mm:print('HOLD_MEMORY_UNKNOWN');return 2
            free=shutil.disk_usage(ROOT).free
            decision=decide(int(mm.group(1)),free,int(tt.group(1)) if tt else None,identity)
            print(json.dumps({'status':decision,'mem_available_kib':int(mm.group(1)),'free_bytes':free,'thermal_status':int(tt.group(1)) if tt else None,'max_concurrency':1,'job_timeout_seconds':8,'scope':'manual status only, no boot installation'}))
            return 0 if decision=='READY' else 2
        except (subprocess.TimeoutExpired,OSError):print('HOLD_TRANSPORT');return 2
if __name__=='__main__':sys.exit(main())
