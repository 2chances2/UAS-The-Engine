"""Bounded UAS transfer recovery. Only the two existing owner-authorized workers."""
import pathlib,os,sys,json,time,fcntl,hashlib,subprocess,datetime
D=pathlib.Path.home()/".tcl-system/firmware-stage"; R=D/"T615T02"
STATE=D/"dev124-supervisor-state.json"; JOURNAL=D/"dev124-supervisor.jsonl"
WORKERS={"acquire":("clone-latest-five.py","4219c57f71da0d2a7a244c31dfd498d7fc2d36ea5331f5461e28aaa8f17051a6",".acquisition.lock","COMPLETE 5"),"usb":("dev124-usb-resume.py","290e1a5de6fbf3868ff83fe94fcdaa8e5a420638b70bc689bad2443c56d020b8",".usb-copy.lock","USB COMPLETE 5")}
def bootid():return pathlib.Path("/proc/sys/kernel/random/boot_id").read_text().strip()
def active(lock):
 with (R/lock).open("a+") as f:
  try:fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB);return False
  except BlockingIOError:return True
def save(state):
 t=STATE.with_suffix(".tmp")
 with t.open("w") as f:json.dump(state,f,indent=2);f.flush();os.fsync(f.fileno())
 os.replace(t,STATE)
def log(event,**kw):
 item={"utc":datetime.datetime.now(datetime.timezone.utc).isoformat(),"boot":bootid(),"event":event,**kw}
 print(json.dumps(item),flush=True)
 with JOURNAL.open("a") as f:f.write(json.dumps(item)+"\n");f.flush()
def decision(now,deadline,locked,prior,boot,attempts,oldlog):
 if now>=deadline:return "EXPIRED"
 if locked:return "ACTIVE"
 if any(line.startswith("STOP ") for line in oldlog.splitlines()):return "HOLD_FAILURE"
 if prior==boot:return "SAME_BOOT_NO_RETRY"
 if attempts>=3:return "HOLD_ATTEMPTS"
 return "START"
def tests():
 a=dict(now=1,deadline=2,locked=False,prior="a",boot="b",attempts=1,oldlog="")
 cases=[({},"START"),({"locked":True},"ACTIVE"),({"prior":"b"},"SAME_BOOT_NO_RETRY"),({"attempts":3},"HOLD_ATTEMPTS"),({"oldlog":"STOP RuntimeError mismatch"},"HOLD_FAILURE"),({"now":2},"EXPIRED")]
 for change,want in cases:assert decision(**(a|change))==want
 print("SUPERVISOR FIXTURES PASS 6/6")
def main():
 mode=sys.argv[1] if len(sys.argv)>1 else "status"
 if mode=="selftest":tests();return
 if not STATE.is_file() or STATE.is_symlink():raise RuntimeError("missing authorized state")
 with (D/"dev124-supervisor.lock").open("a+") as f:
  try:fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
  except BlockingIOError:print("SUPERVISOR ALREADY ACTIVE");return
  state=json.loads(STATE.read_text());boot=bootid()
  if mode=="status":
   print(json.dumps({"state":state,"locks":{k:active(v[2]) for k,v in WORKERS.items()}},indent=2));return
  if mode not in ("boot","monitor"):raise RuntimeError("invalid mode")
  if mode=="boot":time.sleep(15)
  if time.time()>=state["expires_epoch"]:log("EXPIRED");return
  if subprocess.check_output(["getprop","ro.product.device"],text=True).strip()!="G05":log("HOLD_IDENTITY");return
  for name,(filename,sha,lock,done) in WORKERS.items():
   if hashlib.sha256((D/filename).read_bytes()).hexdigest()!=sha:log("HOLD_SCRIPT_HASH",worker=name);continue
   w=state["workers"][name]; old=D/w["log"]
   prior=old.read_text(errors="replace") if old.is_file() else ""
   if any(line.startswith(done) for line in prior.splitlines()):log("COMPLETE",worker=name);continue
   action=decision(time.time(),state["expires_epoch"],active(lock),w["boot"],boot,w["attempts"],prior)
   log(action,worker=name)
   if action!="START":continue
   if name=="usb":
    try:
     v=subprocess.check_output(["adb","-s","127.0.0.1:5555","shell","sm list-volumes public"],text=True,timeout=15).strip()
     if v!="public:8,1 mounted 77A1-120A":log("HOLD_USB_MOUNT",worker=name);continue
    except (OSError,subprocess.SubprocessError):log("HOLD_ADB",worker=name);continue
   lp=D/("dev124-"+name+"-"+boot+".log")
   if lp.exists():log("HOLD_EXISTING_LOG",worker=name);continue
   with lp.open("xb") as out:p=subprocess.Popen(["python","-u",str(D/filename)],stdin=subprocess.DEVNULL,stdout=out,stderr=subprocess.STDOUT,start_new_session=True)
   w.update(boot=boot,attempts=w["attempts"]+1,log=lp.name,pid=p.pid);save(state);log("STARTED",worker=name,pid=p.pid)
  while time.time()<state["expires_epoch"]:
   live={k:active(v[2]) for k,v in WORKERS.items()}
   if not any(live.values()):log("WORKERS_STOPPED",locks=live);return
   time.sleep(60)
  log("MONITOR_WINDOW_ENDED")
if __name__=="__main__":main()

