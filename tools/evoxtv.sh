#!/data/data/com.termux/files/usr/bin/bash
# EvoXTV local engineering engine / 1.0.0-alpha.1 / DEV136
# No cloud required for core operations. No arbitrary shell or firmware writes.
set -eu
umask 077
PY=$(command -v python3 || command -v python || true)
[ -n "$PY" ] || { echo "Python required in Termux" >&2; exit 69; }
exec "$PY" - "$@" <<'PY'
import argparse, datetime, hashlib, json, os, pathlib, shutil, sqlite3, subprocess, sys, tempfile, time
V="1.0.0-alpha.1"
CP="DEV136"
BASE=pathlib.Path.home()/"EvoXTV"/"DEV"/"dev135"
BASE.mkdir(mode=0o700,parents=True,exist_ok=True)
DB=BASE/"dev135-evoxtv-v0.1.0-alpha.15-engine.sqlite"
CMDS={"ffmpeg":["ffmpeg","-version"],"ffprobe":["ffprobe","-version"],"scrcpy":["scrcpy","--version"],"go":["go","version"],"rustc":["rustc","--version"],"cargo":["cargo","--version"],"node":["node","--version"],"npm":["npm","--version"],"python":[sys.executable,"--version"],"pip":[sys.executable,"-m","pip","--version"],"git":["git","--version"],"curl":["curl","--version"],"clang":["clang","--version"],"adb":["adb","version"]}
ADB=["adb","-s","127.0.0.1:5555","shell"]
def call(args,timeout=15,cwd=None,env=None):
    try:
        p=subprocess.run(args,cwd=cwd,env=env,stdin=subprocess.DEVNULL,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True,timeout=timeout)
        return {"state":"PASS" if p.returncode==0 else "FAILED","exit":p.returncode,"output":p.stdout.strip()[:120000],"error":p.stderr.strip()[:1500]}
    except subprocess.TimeoutExpired:return {"state":"TIMEOUT"}
    except FileNotFoundError:return {"state":"NOT_INSTALLED"}
    except OSError:return {"state":"UNAVAILABLE"}
def read(*args):
    r=call(ADB+list(args))
    return r.get("output") if r["state"]=="PASS" else None
def digest(p):
    with p.open("rb") as f:return hashlib.file_digest(f,"sha256").hexdigest()
def stamp():return datetime.datetime.now(datetime.timezone.utc).isoformat()
def record(op,result):
    with sqlite3.connect(DB) as c:
        c.execute("PRAGMA journal_mode=WAL")
        c.execute("CREATE TABLE IF NOT EXISTS receipts (id INTEGER PRIMARY KEY, timestamp TEXT NOT NULL, version TEXT NOT NULL, operation TEXT NOT NULL, result TEXT NOT NULL)")
        c.execute("INSERT INTO receipts(timestamp,version,operation,result) VALUES (?,?,?,?)",(stamp(),V,op,json.dumps(result,ensure_ascii=False)))
        c.execute("PRAGMA user_version=1")
def inventory():
    tools={}
    for k,v in CMDS.items():
        r=call(v,8)
        tools[k]={"state":r["state"],"output":r.get("output","").splitlines()[:2]}
    return {"scope":"Local Termux execution","tools":tools}
def device():
    props={k:read("getprop",v) for k,v in {"model":"ro.product.model","android":"ro.build.version.release","sdk":"ro.build.version.sdk","abi":"ro.product.cpu.abilist","hardware":"ro.hardware.version_id","firmware":"ro.software.version_id"}.items()}
    mem=read("cat","/proc/meminfo")
    fields={}
    for l in (mem or "").splitlines():
        if l.startswith(("MemTotal:","MemAvailable:")):
            fields[l.split(":")[0]]=int(l.split()[1])//1024
    return {"scope":"Live local ADB read","properties":props,"memory_mib":fields,"storage_free_mib":shutil.disk_usage(BASE).free//1048576,"status":"PASS" if props["sdk"] else "UNAVAILABLE"}
def checkfiles():
    root=pathlib.Path.home()/"EvoXTV/DEV/dev136"
    mf=root/"SHA256SUMS"
    if not mf.exists():
        root=pathlib.Path.home()/"EvoXTV/DEV/dev134"
        mf=root/"dev134-evoxtv-v0.1.0-alpha.14-distribution.sha256"
    rows=[]
    for l in mf.read_text().splitlines():
        if not l.strip():continue
        h,n=l.split(None,1);n=n.strip();p=root/n
        if pathlib.Path(n).name!=n or not p.is_file():raise ValueError("Invalid artifact path")
        actual=digest(p);rows.append({"name":n,"bytes":p.stat().st_size,"sha256":actual,"state":"PASS" if actual==h else "FAILED"})
    return {"scope":"Local distribution: "+root.name,"status":"PASS" if rows and all(x["state"]=="PASS" for x in rows) else "FAILED","artifacts":rows}
def media():
    # Generate synthetic test media locally, no real camera/user media or network.
    with tempfile.TemporaryDirectory(prefix="media-",dir=BASE) as t:
        f=pathlib.Path(t)/"test.wav"
        enc=call(["ffmpeg","-nostdin","-hide_banner","-loglevel","error","-f","lavfi","-i","sine=frequency=440:sample_rate=16000","-t","1","-c:a","pcm_s16le",str(f)],20)
        probe=call(["ffprobe","-v","error","-show_entries","stream=codec_name,sample_rate:format=duration","-of","json",str(f)],10) if enc["state"]=="PASS" else {"state":"SKIPPED"}
        return {"status":"PASS" if probe["state"]=="PASS" else "FAILED","encode":enc["state"],"probe":json.loads(probe["output"]) if probe["state"]=="PASS" else {},"scope":"Generated audio encode/probe; not native hardware decoding"}
def compiler(lang):
    with tempfile.TemporaryDirectory(prefix=lang+"-",dir=BASE) as t:
        p=pathlib.Path(t);bin=p/"test"
        env=dict(os.environ);env.update({"GOPROXY":"off","GOSUMDB":"off","GOTOOLCHAIN":"local","CGO_ENABLED":"1","CC":"clang","GOMAXPROCS":"2","CARGO_NET_OFFLINE":"true"})
        if lang=="go":
            src=p/"test.go";src.write_text('package main\nimport "fmt"\nfunc main(){fmt.Println("EVOXTV_OFFLINE_GO")}\n')
            build=call(["go","build","-p=1","-o",str(bin),str(src)],180,env=env)
        else:
            src=p/"test.rs";src.write_text('fn main(){println!("EVOXTV_OFFLINE_RUST");}\n')
            build=call(["rustc",str(src),"-o",str(bin)],120,env=env)
        run=call([str(bin)],10) if build["state"]=="PASS" else {"state":"SKIPPED"}
        return {"status":"PASS" if run.get("output")=="EVOXTV_OFFLINE_"+lang.upper() and run["state"]=="PASS" else "FAILED","compiler":lang,"build":build["state"],"run":run["state"],"error":build.get("error",""),"scope":"Local compile and execute with network dependencies disabled"}
def packages():
    p=call(["dpkg-query","-W","-f=${Package}\t${Version}\t${Architecture}\n"],20)
    # dpkg format placeholders must be literal without shell interpolation.
    rows=[]
    for l in p.get("output","").splitlines():
        a=l.split("\t")
        if len(a)==3:rows.append({"package":a[0],"version":a[1],"architecture":a[2]})
    return {"scope":"Installed Termux package database","status":p["state"],"count":len(rows),"packages":rows}
def archive():
    # ADB reads existing shared files in place. Hash privately; never upload names or contents.
    script="cd /sdcard/Download/TCL && find . -type f ! -path './DEV/dev135/*' ! -path './DEV/dev136/*' -print0 | sort -z | xargs -0 -r sha256sum"
    r=call(ADB+[script],240)
    if r["state"]!="PASS":return {"status":r["state"],"scope":"Shared archive","error":r.get("error","")}
    # For this bounded tree the output fits the command cap; verify against independent count.
    expected=read("cd /sdcard/Download/TCL && find . -type f ! -path './DEV/dev135/*' ! -path './DEV/dev136/*' | wc -l")
    lines=r["output"].splitlines()
    if expected is None or len(lines)!=int(expected):return {"status":"FAILED","reason":"Incomplete or changing inventory","count":len(lines),"expected":expected}
    path=BASE/"dev135-evoxtv-v0.1.0-alpha.15-shared-archive.sha256"
    path.write_text("\n".join(lines)+"\n")
    return {"status":"PASS","scope":"Existing shared TCL archive; original files preserved","files":len(lines),"manifest_sha256":digest(path)}
def history():
    if not DB.exists():return {"count":0,"receipts":[]}
    with sqlite3.connect(DB) as c:
        try:
            rows=c.execute("SELECT id,timestamp,version,operation,result FROM receipts ORDER BY id DESC LIMIT 20").fetchall()
            return {"count":c.execute("SELECT count(*) FROM receipts").fetchone()[0],"receipts":[{"id":i,"time":t,"version":v,"operation":o,"status":json.loads(r).get("status","RECORDED")} for i,t,v,o,r in rows]}
        except sqlite3.OperationalError:return {"count":0,"receipts":[]}
OPS={"inventory":inventory,"device":device,"verify-release":checkfiles,"media-test":media,"go-test":lambda:compiler("go"),"rust-test":lambda:compiler("rust"),"packages":packages,"archive-index":archive,"history":history}
p=argparse.ArgumentParser(description="EvoXTV offline engineering engine")
p.add_argument("operation",choices=list(OPS)+["version","self-test"])
a=p.parse_args()
if a.operation=="version": result={"version":V,"checkpoint":CP,"operations":list(OPS),"scope":"Offline local engine"}
elif a.operation=="self-test":
    result={}
    for op in ["inventory","device","verify-release","media-test","go-test","rust-test"]:
        result[op]=OPS[op]();record(op,result[op])
else:
    result=OPS[a.operation]()
if a.operation not in ("version","history","self-test"):record(a.operation,result)
print(json.dumps(result,indent=2,ensure_ascii=False))
if result.get("status") in ("FAILED","TIMEOUT","UNAVAILABLE"):sys.exit(1)
PY

