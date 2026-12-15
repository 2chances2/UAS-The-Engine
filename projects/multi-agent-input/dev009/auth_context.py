"""Check official status in same Codex home with Windows profile context restored."""
import os,pathlib,subprocess,json
ROOT=pathlib.Path(__file__).resolve().parent
base=ROOT.parent/"DEV008"
exe=base/"runtime/vendor/x86_64-pc-windows-msvc/bin/codex.exe"
env={k:os.environ[k] for k in ("SYSTEMROOT","WINDIR","TEMP","TMP","PATH","COMSPEC","PATHEXT","PROCESSOR_ARCHITECTURE","USERPROFILE","HOME","APPDATA","LOCALAPPDATA","HOMEDRIVE","HOMEPATH","USERNAME","USERDOMAIN") if k in os.environ}
env["CODEX_HOME"]=str(base/"isolated-home")
p=subprocess.run([str(exe),"--no-daemon","login","status"],cwd=ROOT,env=env,capture_output=True,text=True,timeout=20,creationflags=subprocess.CREATE_NO_WINDOW)
t=(p.stdout+p.stderr).lower()
r={"exit":p.returncode,"chatgpt_auth":p.returncode==0 and "chatgpt" in t and "api key" not in t,"same_dedicated_home":True,"profile_context":"normal Windows profile","raw_output_retained":False,"inference":False}
(ROOT/"auth-context-receipt.json").write_text(json.dumps(r,indent=2),encoding="utf-8")
print(json.dumps(r))
