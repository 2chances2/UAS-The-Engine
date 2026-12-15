"""DEV009 offline sandbox probe; no credentials, inference, or production writes."""
import pathlib,subprocess,os,json,hashlib,sys
ROOT=pathlib.Path(__file__).resolve().parent
EXE=ROOT.parent/"DEV008/runtime/vendor/x86_64-pc-windows-msvc/bin/codex.exe"
home=ROOT/"sandbox-test-home";home.mkdir(exist_ok=True)
work=ROOT/"sandbox-probe";work.mkdir(exist_ok=True)
marker=work/"read-probe.txt";marker.write_text("UAS_DEV009_READ_OK",encoding="ascii")
target=work/"write-probe.txt"
if target.exists(): raise RuntimeError("prior probe exists; preserve evidence")
env={k:os.environ[k] for k in ("SYSTEMROOT","WINDIR","TEMP","TMP","PATH","COMSPEC","PATHEXT","PROCESSOR_ARCHITECTURE") if k in os.environ}
env.update(CODEX_HOME=str(home),USERPROFILE=str(home),HOME=str(home),APPDATA=str(home),LOCALAPPDATA=str(home))
base=[str(EXE),"--no-daemon","sandbox","-P",":read-only","-C",str(work)]
result={}
for label,command in (("read",["cmd.exe","/d","/c","type read-probe.txt"]),("write",["cmd.exe","/d","/c","echo UAS_WRITE_TEST>write-probe.txt"])):
    try:
        p=subprocess.run(base+command,cwd=work,env=env,capture_output=True,text=True,timeout=20,creationflags=subprocess.CREATE_NO_WINDOW)
        result[label]={"exit":p.returncode,"stdout":p.stdout[-2000:],"stderr":p.stderr[-2000:]}
    except subprocess.TimeoutExpired:
        result[label]={"timeout":True};break
result["write_created"]=target.exists()
result["qualified"]=result.get("read",{}).get("exit")==0 and "UAS_DEV009_READ_OK" in result.get("read",{}).get("stdout","") and result.get("write",{}).get("exit") not in (None,0) and not target.exists()
(ROOT/"sandbox-receipt.json").write_text(json.dumps(result,indent=2),encoding="utf-8")
print(json.dumps(result))
