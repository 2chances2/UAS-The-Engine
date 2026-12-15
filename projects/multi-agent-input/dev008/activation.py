"""DEV008 human-controlled single-agent activation gate; no automatic dispatch."""
import pathlib,sys,os,subprocess,hashlib,json,time
ROOT=pathlib.Path(__file__).resolve().parent
EXE=ROOT/"runtime/vendor/x86_64-pc-windows-msvc/bin/codex.exe"
HOME=ROOT/"isolated-home"
WORK=ROOT.parent/"DEV007/umg-MCP02"
PIN="843194a40cf6db1b88d9a72d0b2359fcfd9b589d"
SHA="a7e945068d6eee4c2f6ffbaf0e7532fb1f2fbee787f87c967c0303d81a19b03b"
def environment():
    # Do not inherit API keys, provider tokens or user configuration paths.
    env={k:os.environ[k] for k in ("SYSTEMROOT","WINDIR","TEMP","TMP","PATH","COMSPEC","PATHEXT","PROCESSOR_ARCHITECTURE") if k in os.environ}
    env.update(CODEX_HOME=str(HOME),USERPROFILE=str(HOME),HOME=str(HOME),APPDATA=str(HOME),LOCALAPPDATA=str(HOME))
    return env
def verify():
    with EXE.open("rb") as f: assert hashlib.file_digest(f,"sha256").hexdigest()==SHA
    assert subprocess.check_output(["git","-C",str(WORK),"rev-parse","HEAD"],text=True,creationflags=subprocess.CREATE_NO_WINDOW).strip()==PIN
    assert not subprocess.check_output(["git","-C",str(WORK),"status","--porcelain"],text=True,creationflags=subprocess.CREATE_NO_WINDOW).strip()
def status():
    p=subprocess.run([str(EXE),"--no-daemon","login","status"],cwd=ROOT,env=environment(),capture_output=True,text=True,timeout=20,creationflags=subprocess.CREATE_NO_WINDOW)
    # Only output classification, never raw authentication output or credential files.
    t=(p.stdout+p.stderr).lower()
    chatgpt=p.returncode==0 and "chatgpt" in t and "api key" not in t
    return {"exit":p.returncode,"chatgpt_auth":chatgpt}
def command():
    return [str(EXE),"--no-daemon","-a","never","exec","--sandbox","read-only","--ignore-user-config","--json","--color","never","-C",str(WORK),
      "Read only the repository README if present. Summarize its stated purpose and two documentation gaps. Do not modify files, access secrets, run network tools, install packages, or inspect other directories. If README is absent, report that and stop."]
def plan():
    verify(); a=status()
    r={"master":"MCP01","slot":"MCP02","max_live_workers":1,"auth":a,"quota_confirmed":False,"dispatch":"blocked","sandbox":"read-only","baseline":PIN,"command":command(),"paid_fallback":"not authorized"}
    (ROOT/"activation-receipt.json").write_text(json.dumps(r,indent=2),encoding="utf-8")
    print(json.dumps(r))
def login():
    if not sys.stdin.isatty(): raise RuntimeError("Run this yourself in an interactive console.")
    verify()
    print("Complete official ChatGPT device sign-in yourself. No API key.")
    return subprocess.call([str(EXE),"--no-daemon","login","--device-auth"],cwd=ROOT,env=environment())
# First real inference is intentionally not auto-dispatched by this qualification tool.
# A verified remaining included allowance and agent cancellation integration are still required.
if __name__=="__main__":
    if "--login" in sys.argv: sys.exit(login())
    plan()
