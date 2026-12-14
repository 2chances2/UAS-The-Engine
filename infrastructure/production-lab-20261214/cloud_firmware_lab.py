"""One-version temporary cloud laboratory. No raw firmware is published."""
import argparse, hashlib, json, pathlib, shutil, subprocess, tempfile, urllib.parse, urllib.request, zipfile, sys
from zip_inventory_candidate import inspect
ALLOWED={"V291","V295","V297","V302","V305"}
MAX_REPORT=20*1024**2
RESERVE=2*1024**3
MAX_EXPANDED=12*1024**3
def digest(path):
    h=hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda:f.read(1024*1024),b""):h.update(chunk)
    return h.hexdigest()
def member_hashes(path,records):
    if sum(r["bytes"] for r in records)>MAX_EXPANDED:raise ValueError("streaming expanded-size limit")
    result=[]
    with zipfile.ZipFile(path) as z:
        for r in records:
            if r["directory"]:continue
            h=hashlib.sha256();n=0
            with z.open(r["path"]) as f:
                for b in iter(lambda:f.read(1024*1024),b""):
                    n+=len(b)
                    if n>r["bytes"]:raise ValueError("unexpected expanded member size")
                    h.update(b)
            if n!=r["bytes"]:raise ValueError("member size mismatch")
            result.append({"path":r["path"],"size":n,"sha256":h.hexdigest()})
    return result
def main():
    p=argparse.ArgumentParser()
    p.add_argument("--version",choices=sorted(ALLOWED),required=True)
    p.add_argument("--catalog",type=pathlib.Path,required=True)
    p.add_argument("--report",type=pathlib.Path,required=True)
    p.add_argument("--mode",choices=["inventory","member-hashes"],default="inventory")
    args=p.parse_args()
    cat=json.loads(args.catalog.read_text())
    filename="V8-T615T02-LF1"+args.version+".zip"
    entries=[r for r in cat["files"] if r["name"]==filename]
    if len(entries)!=1:raise ValueError("expected unique pinned catalog record")
    r=entries[0]
    with tempfile.TemporaryDirectory(prefix="uas-fw-") as td:
        root=pathlib.Path(td);target=root/filename
        if shutil.disk_usage(root).free<r["size"]+RESERVE:raise ValueError("insufficient runner storage")
        api="https://cloud-api.yandex.net/v1/disk/public/resources/download?"+urllib.parse.urlencode({"public_key":cat["source"]["folder"],"path":"/"+filename})
        with urllib.request.urlopen(api,timeout=25) as response:link=json.load(response)["href"]
        url=urllib.parse.urlparse(link)
        if url.scheme!="https" or url.hostname!="downloader.disk.yandex.ru":raise ValueError("unexpected provider endpoint")
        subprocess.run(["curl","--fail","--location","--proto","=https","--proto-redir","=https","--connect-timeout","20","--max-time","600","--max-filesize",str(r["size"]),"--silent","--show-error","--output",str(target),link],check=True)
        if target.stat().st_size!=r["size"] or digest(target)!=r["sha256"]:raise ValueError("archive size or SHA-256 mismatch")
        inventory=inspect(target,max_total=MAX_EXPANDED)
        result={"version":args.version,"filename":filename,"bytes":r["size"],"sha256_measured":r["sha256"],"scope":"provider byte identity only; OEM authenticity not established","mode":args.mode,"inventory":inventory}
        # Stream members, without creating extracted files. Never execute package content.
        if args.mode=="member-hashes":
            if inventory["issues"]:raise ValueError("archive inventory requires manual review before streaming")
            result["member_hashes"]=member_hashes(target,inventory["records"])
        raw=(json.dumps(result,ensure_ascii=True,indent=2)+"\n").encode()
        if len(raw)>MAX_REPORT:raise ValueError("report exceeds 20 MiB budget")
        args.report.parent.mkdir(parents=True,exist_ok=True)
        with args.report.open("xb") as f:f.write(raw)
        print(json.dumps({"version":args.version,"archive_sha256":r["sha256"],"entries":inventory["entries"],"expanded_bytes":inventory["expanded_bytes"],"issue_count":len(inventory["issues"]),"report_bytes":len(raw)}))
if __name__=="__main__":main()
