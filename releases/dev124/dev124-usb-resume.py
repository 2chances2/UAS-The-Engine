"""DEV124 USB copy: verify prefix, append and verify full binary. Never delete partials."""
import pathlib,os,sys,json,hashlib,fcntl,time,subprocess,shlex,shutil
records=[{"name":"V8-T615T02-LF1V305.zip","bytes":1812489207,"sha256":"da1331fc5ee6d23422a72c0f5c96076d7569912f6db58e1daffeb4435a240edc"},{"name":"V8-T615T02-LF1V302.zip","bytes":1830666429,"sha256":"6840fbf5c859cd1dbe4e9e1f9640b20b1b966a9f04338fc7c8da955731f27c82"},{"name":"V8-T615T02-LF1V297.zip","bytes":1830335970,"sha256":"97852a17cd702e3e39794f483721136acb4d4e17b5c4d7a2cebaa738c90319a1"},{"name":"V8-T615T02-LF1V295.zip","bytes":1830465196,"sha256":"9c40014be091b74307ef7315874850030585d6daeafffa75f71264625e29301a"},{"name":"V8-T615T02-LF1V291.zip","bytes":1829348850,"sha256":"d676ebb305caf800e701dfb312f700ab6c11d4cf373f764a964a4f47bf10a3da"}]
root=pathlib.Path.home()/".tcl-system/firmware-stage/T615T02"
dest="/storage/77A1-120A/UAS-USB/firmware/T615T02"
adb=["adb","-s","127.0.0.1:5555"]
lock=(root/".usb-copy.lock").open("a+")
try:fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
except BlockingIOError:sys.exit("USB copy already active")
def sh(s):return subprocess.check_output(adb+["shell",s],text=True,timeout=600).strip()
def say(*a):print(*a,flush=True)
def mount():
 if sh("sm list-volumes public")!="public:8,1 mounted 77A1-120A":raise RuntimeError("USB mount changed")
def q(s):return shlex.quote(s)
def exists(s):return sh("test -e "+q(s)+" && echo YES || echo NO")=="YES"
def size(s):return int(sh("stat -c %s "+q(s)))
def remote_hash(s):return sh("sha256sum "+q(s)).split()[0]
def prefix_hash(src,n):
 h=hashlib.sha256()
 with src.open("rb") as f:
  while n:
   b=f.read(min(n,1024*1024))
   if not b:raise RuntimeError("short local prefix")
   h.update(b);n-=len(b)
 return h.hexdigest()
end=time.monotonic()+7200
done=set()
try:
 while time.monotonic()<end:
  mount()
  for r in records:
   name=r["name"]
   if name in done:continue
   src=root/name; receipt=root/(name+".verified.json")
   if not src.is_file() or not receipt.is_file():continue
   if src.is_symlink() or receipt.is_symlink():raise RuntimeError("symlink refused")
   rr=json.loads(receipt.read_text())["verified"]
   if rr!=r or src.stat().st_size!=r["bytes"]:raise RuntimeError("staging receipt differs from pinned catalog")
   final=dest+"/"+name; tmp=final+".usb-part"
   if exists(final):
    if size(final)!=r["bytes"] or remote_hash(final)!=r["sha256"]:raise RuntimeError("existing USB final differs")
   else:
    n=size(tmp) if exists(tmp) else 0
    if n>r["bytes"]:raise RuntimeError("oversize partial; retained")
    free=int(sh("df -k "+q(dest)+" | tail -1").split()[3])*1024
    if free<r["bytes"]-n+128*1024**2:raise RuntimeError("USB free space reserve")
    if exists(tmp):
     say("CHECKING PREFIX",name,n)
     if remote_hash(tmp)!=prefix_hash(src,n):raise RuntimeError("USB prefix mismatch; original partial preserved")
     say("PREFIX VERIFIED",name,n)
    else:sh("set -C; : > "+q(tmp))
    mount()
    if size(tmp)!=n:raise RuntimeError("USB partial changed")
    if n<r["bytes"]:
     say("APPENDING",name,"from",n)
     with src.open("rb") as f:
      f.seek(n);subprocess.run(adb+["shell","-T","cat >> "+q(tmp)],stdin=f,check=True,timeout=1800)
    mount()
    if size(tmp)!=r["bytes"] or remote_hash(tmp)!=r["sha256"]:raise RuntimeError("USB final hash or size mismatch; retained")
    sh("test ! -e "+q(final)+" && mv "+q(tmp)+" "+q(final))
   p=root/(name+".usb-verified.json")
   data={"path":final,"bytes":r["bytes"],"sha256":r["sha256"],"state":"USB_HASH_VERIFIED"}
   if p.exists():
    if json.loads(p.read_text())!=data:raise RuntimeError("existing receipt differs")
   else:
    with p.open("x") as f:json.dump(data,f,indent=2);f.flush();os.fsync(f.fileno())
   done.add(name);say("USB VERIFIED",name,r["sha256"])
  if len(done)==len(records):say("USB COMPLETE",len(done));sys.exit(0)
  time.sleep(20)
 say("WINDOW ENDED",len(done),"USB verified")
except Exception as e:say("STOP",type(e).__name__,str(e));sys.exit(1)

