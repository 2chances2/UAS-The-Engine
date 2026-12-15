"""Download pinned official Windows Codex package; no authentication or inference."""
import pathlib, urllib.request, json, hashlib, base64, tarfile, shutil, subprocess, os, sys
ROOT=pathlib.Path(__file__).resolve().parent
VERSION="0.177.4-win32-x64"
URL="https://registry.npmjs.org/@openai%2fcodex/"+VERSION
def fetch(url):
    if not url.startswith("https://registry.npmjs.org/"): raise ValueError("unexpected origin")
    return urllib.request.urlopen(url,timeout=30)
def main():
    sys.path.insert(0,str(ROOT.parent/"DEV002"))
    from scheduler import sample
    s=sample()
    if s["freeMiB"]<896 or s["cpu"]>=85:
        print(json.dumps({"state":"resource_hold",**s})); return 3
    with fetch(URL) as r: meta=json.load(r)
    assert meta["name"]=="@openai/codex" and meta["version"]==VERSION
    assert "github.com/openai/codex" in meta["repository"]["url"]
    expected=meta["dist"]["integrity"]; assert expected.startswith("sha512-")
    archive=ROOT/"codex-platform.tgz"
    if not archive.exists():
        tmp=archive.with_suffix(".partial"); h=hashlib.sha512(); total=0
        with fetch(meta["dist"]["tarball"]) as r, tmp.open("wb") as f:
            while chunk:=r.read(1024*1024):
                total+=len(chunk)
                if total>300*1024*1024: raise ValueError("download limit")
                h.update(chunk); f.write(chunk)
        assert "sha512-"+base64.b64encode(h.digest()).decode()==expected
        tmp.replace(archive)
    with archive.open("rb") as f: assert "sha512-"+base64.b64encode(hashlib.file_digest(f,"sha512").digest()).decode()==expected
    dest=ROOT/"codex-official"; dest.mkdir(exist_ok=True)
    with tarfile.open(archive) as t:
        candidates=[m for m in t.getmembers() if m.isfile() and pathlib.PurePosixPath(m.name).name.lower()=="codex.exe"]
        assert len(candidates)==1, [x.name for x in candidates]
        m=candidates[0]; assert m.size<400*1024*1024
        exe=dest/"codex.exe"
        with t.extractfile(m) as source, exe.open("wb") as f: shutil.copyfileobj(source,f)
    with exe.open("rb") as f: sha=hashlib.file_digest(f,"sha256").hexdigest()
    # Isolated home and a minimal environment; no inherited provider credentials.
    home=dest/"empty-home"; home.mkdir(exist_ok=True)
    env={k:os.environ[k] for k in ("SYSTEMROOT","WINDIR","TEMP","TMP","PATH") if k in os.environ}
    env.update(CODEX_HOME=str(home),USERPROFILE=str(home),HOME=str(home),APPDATA=str(home),LOCALAPPDATA=str(home))
    p=subprocess.run([str(exe),"--version"],cwd=dest,env=env,capture_output=True,text=True,timeout=20,creationflags=subprocess.CREATE_NO_WINDOW)
    result={"package":VERSION,"integrity":expected,"archive_bytes":archive.stat().st_size,"exe_sha256":sha,"version_exit":p.returncode,"version_stdout":p.stdout.strip(),"version_stderr":p.stderr.strip(),"auth":"not accessed","inference":"not attempted"}
    (ROOT/"codex-receipt.json").write_text(json.dumps(result,indent=2),encoding="utf-8")
    print(json.dumps(result)); return p.returncode
if __name__=="__main__": sys.exit(main())
