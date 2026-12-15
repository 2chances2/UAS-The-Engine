"""DEV002 v0.1.0-alpha.2. Cooperative Win32 leases and bounded local job runner.
No input injection, no background daemon, no access to other apps."""
import ctypes as c
from ctypes import wintypes as w
import hashlib, json, os, time, concurrent.futures as cf
from pathlib import Path
k=c.WinDLL("kernel32",use_last_error=True)
u=c.WinDLL("user32",use_last_error=True)
def bind(lib,name,ret,args):
    f=getattr(lib,name); f.restype=ret; f.argtypes=args; return f
mutex=bind(k,"CreateMutexW",w.HANDLE,[c.c_void_p,w.BOOL,w.LPCWSTR])
wait=bind(k,"WaitForSingleObject",w.DWORD,[w.HANDLE,w.DWORD])
release=bind(k,"ReleaseMutex",w.BOOL,[w.HANDLE])
close=bind(k,"CloseHandle",w.BOOL,[w.HANDLE])
iswin=bind(u,"IsWindow",w.BOOL,[w.HWND])
windowpid=bind(u,"GetWindowThreadProcessId",w.DWORD,[w.HWND,c.POINTER(w.DWORD)])
create=bind(u,"CreateWindowExW",w.HWND,[w.DWORD,w.LPCWSTR,w.LPCWSTR,w.DWORD,c.c_int,c.c_int,c.c_int,c.c_int,w.HWND,w.HMENU,w.HINSTANCE,c.c_void_p])
destroy=bind(u,"DestroyWindow",w.BOOL,[w.HWND])
class Lease:
    def __init__(self,hwnd):
        self.h=None
        pid=w.DWORD()
        if not iswin(hwnd) or not windowpid(hwnd,c.byref(pid)) or pid.value!=os.getpid():
            raise ValueError("only disposable windows owned by this process")
        self.h=mutex(None,False,f"Local\\UAS_DEV002_{pid.value}_{hwnd}")
        if not self.h: raise OSError(c.get_last_error())
        status=wait(self.h,0)
        if status not in (0,0x80):
            close(self.h); self.h=None
    def __enter__(self): return self.h is not None
    def __exit__(self,*exc):
        if self.h: release(self.h); close(self.h); self.h=None
class Mem(c.Structure):
    _fields_=[("length",w.DWORD),("load",w.DWORD)]+[(n,c.c_ulonglong) for n in ("total","available","page","pageavail","virtual","virtualavail","extended")]
memstat=bind(k,"GlobalMemoryStatusEx",w.BOOL,[c.POINTER(Mem)])
times=bind(k,"GetSystemTimes",w.BOOL,[c.POINTER(w.FILETIME)]*3)
def ticks():
    a,b,d=w.FILETIME(),w.FILETIME(),w.FILETIME()
    if not times(c.byref(a),c.byref(b),c.byref(d)): raise OSError(c.get_last_error())
    return tuple((v.dwHighDateTime<<32)+v.dwLowDateTime for v in (a,b,d))
def sample():
    m=Mem(); m.length=c.sizeof(m)
    if not memstat(c.byref(m)): raise OSError(c.get_last_error())
    a=ticks(); time.sleep(.2); b=ticks()
    idle,ker,usr=(y-x for x,y in zip(a,b))
    return {"freeMiB":m.available//1048576,"cpu":round(100*(1-idle/max(1,ker+usr)),1)}
def capacity(free,cpu,target=8):
    if cpu>=85 or free<896: return 0
    return min(target, max(0,(free-768)//128), 2 if cpu>=60 else 4 if cpu>=35 else 8)
def job(i):
    return {"id":i,"digest":hashlib.sha256(str(i).encode()*1024).hexdigest()}
def test():
    assert capacity(767,10)==0 and capacity(895,10)==0
    assert capacity(1024,90)==0 and capacity(1792,10)==8
    assert capacity(1792,70)==2
    h=create(0,"STATIC","UAS DEV002 private test",0,0,0,1,1,None,None,None,None)
    assert h, c.get_last_error()
    def contender():
        with Lease(h) as granted: return granted
    try:
        with Lease(h) as got:
            assert got
            with cf.ThreadPoolExecutor(1) as pool: assert not pool.submit(contender).result()
        with cf.ThreadPoolExecutor(1) as pool: assert pool.submit(contender).result()
        print("PASS actual Win32 HWND, named mutex contention and release")
    finally: destroy(h)
    try: Lease(h)
    except ValueError: print("PASS stale HWND rejection")
    else: raise AssertionError("stale handle accepted")
    print("PASS scheduler policy boundary tests")
    pending=list(range(8)); done=[]; samples=[]
    while pending:
        s=sample(); n=capacity(s["freeMiB"],s["cpu"]); samples.append({**s,"capacity":n})
        if n==0: break
        batch=pending[:n]
        with cf.ThreadPoolExecutor(n) as pool: done.extend(pool.map(job,batch))
        del pending[:n]
    out={"samples":samples,"completed":done,"deferred":pending,"input":"disabled","target":8}
    Path(__file__).with_name("scheduler-receipt.json").write_text(json.dumps(out,indent=2),encoding="utf-8")
    print(json.dumps(out))
if __name__=="__main__": test()
