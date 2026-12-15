#!/usr/bin/env python3
"""Stage versioned distribution copies from a verified flat SHA-256 manifest."""
import argparse, hashlib, json, re, shutil
from pathlib import Path
p=argparse.ArgumentParser()
p.add_argument("--source",type=Path,required=True)
p.add_argument("--manifest",type=Path,required=True)
p.add_argument("--output",type=Path,required=True)
p.add_argument("--version",required=True)
p.add_argument("--checkpoint",required=True)
a=p.parse_args()
m=re.fullmatch(r"(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?(?:\+([0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*))?",a.version)
if not m or any(x.isdigit() and len(x)>1 and x.startswith("0") for x in (m.group(4) or "").split(".")): p.error("Invalid SemVer")
if not re.fullmatch(r"dev\d+",a.checkpoint):p.error("Invalid checkpoint")
src=a.source.resolve(); out=a.output.resolve()
if src==out:p.error("Separate output required")
prefix=f"{a.checkpoint}-evoxtv-v{a.version}-"
def digest(f):return hashlib.file_digest(f.open("rb"),"sha256").hexdigest()
rows=[];seen=set()
for line in a.manifest.read_text().splitlines():
    if not line.strip():continue
    match=re.fullmatch(r"([0-9a-f]{64})  ([A-Za-z0-9_.+-]+)",line)
    if not match:raise SystemExit("Invalid manifest entry")
    h,n=match.groups(); f=src/n
    if not f.is_file() or f.is_symlink() or digest(f)!=h:raise SystemExit("Source integrity failure: "+n)
    label=n[len(prefix):] if n.startswith(prefix) else re.sub("^"+a.checkpoint+"-","",n)
    label=re.sub(r"-alpha\d+(?=\.)","",label)
    label=re.sub(r"^uas-tv-","",label)
    name=prefix+label
    if name in seen or name in (prefix+"artifact-index.json",prefix+"manifest.sha256"):raise SystemExit("Name conflict: "+name)
    seen.add(name);rows.append((f,name,h))
if not rows:raise SystemExit("Empty manifest")
out.mkdir(parents=True,exist_ok=True)
records=[]
for f,n,h in rows:
    q=out/n
    if q.exists() or q.is_symlink():
        if q.is_symlink() or digest(q)!=h:raise SystemExit("Existing output conflict: "+n)
    else:shutil.copy2(f,q)
    if digest(q)!=h:raise SystemExit("Copy integrity failure: "+n)
    records.append(dict(source=f.name,filename=n,sha256=h,bytes=q.stat().st_size,semver=a.version,checkpoint=a.checkpoint))
index=out/(prefix+"artifact-index.json")
index.write_text(json.dumps(dict(version=a.version,checkpoint=a.checkpoint,artifacts=records),indent=2)+"\n")
(out/(prefix+"manifest.sha256")).write_text("".join(r["sha256"]+"  "+r["filename"]+"\n" for r in records)+digest(index)+"  "+index.name+"\n")
print("VERIFIED",len(records),"payloads; index and manifest created")
