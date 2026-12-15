#!/usr/bin/env python3
"""Build the single offline device catalog from a pinned, local Git revision."""
import argparse, hashlib, json, pathlib, sqlite3, subprocess
p=argparse.ArgumentParser()
p.add_argument("--repo",type=pathlib.Path,required=True)
p.add_argument("--commit",required=True)
p.add_argument("--output",type=pathlib.Path,required=True)
a=p.parse_args()
def git(*args):
    return subprocess.check_output(["git","-C",str(a.repo),*args])
ref=git("rev-parse",a.commit+"^{commit}").decode().strip()
paths={"registry":"devices/registry.json","hardware":"devices/hardware.json","capabilities":"devices/capabilities.json","branches":"devices/branches.json","resources":"infrastructure/registries/system-resources.json","sectors":"infrastructure/registries/tool-sectors.json","rigs":"infrastructure/rigs/registry.json","memory":"infrastructure/knowledge/UAS Engineering.canvas","status":"docs/current-status.json","channels":"updates/channels.json"}
j={k:json.loads(git("show",ref+":"+v)) for k,v in paths.items()}
licenses=["third_party/licenses/Tellyscope-Devices-LICENSE.txt","third_party/licenses/CleanYourTV-LICENSE.txt"]
j["licenses"]={n:git("show",ref+":"+n).decode() for n in licenses}
a.output.parent.mkdir(parents=True,exist_ok=True)
if a.output.exists():raise SystemExit("Refuse to overwrite existing catalog")
db=sqlite3.connect(a.output)
db.executescript("CREATE TABLE metadata(key TEXT PRIMARY KEY,value TEXT NOT NULL);CREATE TABLE documents(name TEXT PRIMARY KEY,payload TEXT NOT NULL);CREATE TABLE devices(id TEXT PRIMARY KEY,name TEXT,brand TEXT,sdk INTEGER,model TEXT,board TEXT,qualification TEXT);CREATE TABLE refs(id TEXT PRIMARY KEY,brand TEXT,model TEXT,device TEXT,board TEXT,platform TEXT,sdk INTEGER,qualification TEXT);")
db.executemany("INSERT INTO metadata VALUES (?,?)",[("source_commit",ref),("source_repository","2chances2/UAS-The-Engine"),("schema","1")])
db.executemany("INSERT INTO documents VALUES (?,?)",[(k,json.dumps(v,separators=(",",":"),ensure_ascii=False)) for k,v in j.items()])
db.executemany("INSERT INTO devices VALUES (?,?,?,?,?,?,?)",[(x["id"],x.get("name"),x.get("brand_candidate"),x.get("sdk_reported"),x.get("model_exact"),x.get("board"),x.get("qualification")) for x in j["registry"]["devices"]])
db.executemany("INSERT INTO refs VALUES (?,?,?,?,?,?,?,?)",[(x["id"],x["brand_id"],x["model"],x["device_codename"],x["board_codename"],x["platform"],x["sdk"],x["qualification"]) for x in j["hardware"]["reference_devices"]])
db.commit()
assert db.execute("pragma integrity_check").fetchone()[0]=="ok"
db.close()
with a.output.open("rb") as f:h=hashlib.file_digest(f,"sha256").hexdigest()
print(json.dumps({"source_commit":ref,"catalog_devices":len(j["registry"]["devices"]),"brands":len(j["registry"]["brands"]),"documents":len(j),"bytes":a.output.stat().st_size,"sha256":h},indent=2))

