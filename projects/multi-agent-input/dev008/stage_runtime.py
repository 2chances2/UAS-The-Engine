"""Stage pinned official native Codex package, no login or inference."""
import pathlib,tarfile,hashlib,base64,shutil,json,os,subprocess,sys
ROOT=pathlib.Path(__file__).resolve().parent
ARCH=ROOT.parent/"DEV007"/"codex-platform.tgz"
EXPECTED="DYswDG//5F6E1/a5g16ymZV5lx5/zdhiY0tIMGqj2mYOD2/LO3/ymubqjP/HFdMfYv3Lx30mYrz8Fx/YscL+dg=="
with ARCH.open("rb") as f: assert base64.b64encode(hashlib.file_digest(f,"sha512").digest()).decode()==EXPECTED
dest=ROOT/"runtime"; dest.mkdir(exist_ok=True)
manifest=[]; total=0
with tarfile.open(ARCH) as t:
    for m in t:
        p=pathlib.PurePosixPath(m.name)
        assert not p.is_absolute() and all(x not in ("..",".") and ":" not in x and "\\" not in x for x in p.parts)
        assert p.parts[0]=="package"
        if m.isdir(): continue
        assert m.isfile(), m.name
        total+=m.size; assert total<1200*1024*1024
        out=dest.joinpath(*p.parts[1:])
        assert out.resolve().is_relative_to(dest.resolve())
        out.parent.mkdir(parents=True,exist_ok=True)
        with t.extractfile(m) as f,out.open("wb") as g: shutil.copyfileobj(f,g,1024*1024)
        with out.open("rb") as f: sha=hashlib.file_digest(f,"sha256").hexdigest()
        manifest.append({"path":str(out.relative_to(dest)),"bytes":m.size,"sha256":sha})
exe=[x for x in dest.rglob("codex.exe") if x.is_file()]
assert len(exe)==1,exe
with exe[0].open("rb") as f: assert hashlib.file_digest(f,"sha256").hexdigest()=="a7e945068d6eee4c2f6ffbaf0e7532fb1f2fbee787f87c967c0303d81a19b03b"
home=ROOT/"isolated-home";home.mkdir(exist_ok=True)
env={k:os.environ[k] for k in ("SYSTEMROOT","WINDIR","TEMP","TMP","PATH") if k in os.environ}
env.update(CODEX_HOME=str(home),USERPROFILE=str(home),HOME=str(home),APPDATA=str(home),LOCALAPPDATA=str(home))
checks={}
for label,args in (("version",["--version"]),("login_help",["login","--help"]),("exec_help",["exec","--help"]),("mcp_help",["mcp","--help"])):
    p=subprocess.run([str(exe[0]),*args],cwd=ROOT,env=env,capture_output=True,text=True,timeout=20,creationflags=subprocess.CREATE_NO_WINDOW)
    (ROOT/(label+".txt")).write_text(p.stdout+p.stderr,encoding="utf-8")
    checks[label]={"exit":p.returncode,"bytes":len(p.stdout+p.stderr)}
    assert p.returncode==0,label
r={"exe":str(exe[0]),"files":len(manifest),"bytes":total,"checks":checks,"manifest":manifest,"auth":"not accessed","inference":"not attempted"}
(ROOT/"runtime-receipt.json").write_text(json.dumps(r,indent=2),encoding="utf-8")
print(json.dumps({k:v for k,v in r.items() if k!="manifest"}))
