"""Bounded official login status comparison; no credential inspection or inference."""
import os,pathlib,subprocess,json,hashlib
ROOT=pathlib.Path(__file__).resolve().parent
base=ROOT.parent/"DEV008"
exe=base/"runtime/vendor/x86_64-pc-windows-msvc/bin/codex.exe"
with exe.open("rb") as f: assert hashlib.file_digest(f,"sha256").hexdigest()=="a7e945068d6eee4c2f6ffbaf0e7532fb1f2fbee787f87c967c0303d81a19b03b"
env={k:os.environ[k] for k in ("SYSTEMROOT","WINDIR","TEMP","TMP","PATH","COMSPEC","PATHEXT","PROCESSOR_ARCHITECTURE","USERPROFILE","HOME","APPDATA","LOCALAPPDATA","HOMEDRIVE","HOMEPATH","USERNAME","USERDOMAIN") if k in os.environ}
r={}
for label in ("dedicated","default_profile"):
    e=env.copy()
    if label=="dedicated":e["CODEX_HOME"]=str(base/"isolated-home")
    p=subprocess.run([str(exe),"--no-daemon","login","status"],cwd=ROOT,env=e,capture_output=True,text=True,timeout=20,creationflags=subprocess.CREATE_NO_WINDOW)
    t=(p.stdout+p.stderr).lower()
    r[label]={"exit":p.returncode,"chatgpt_auth":p.returncode==0 and "chatgpt" in t and "api key" not in t}
r["inference"]=False
r["raw_auth_output_retained"]=False
(ROOT/"auth-audit.json").write_text(json.dumps(r,indent=2),encoding="utf-8")
print(json.dumps(r))
