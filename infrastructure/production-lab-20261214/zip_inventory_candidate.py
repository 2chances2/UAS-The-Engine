"""Offline ZIP inventory candidate; never extracts or executes archive members."""
import zipfile, pathlib, posixpath, stat, hashlib, tempfile, json, sqlite3
from collections import Counter
FAT32_MAX=4294967295
def inspect(path,max_total=12*1024**3,max_ratio=1000,max_entries=200000):
 records=[]; issues=[]; seen=set()
 with zipfile.ZipFile(path) as z:
  entries=z.infolist()
  if len(entries)>max_entries:raise ValueError("entry count limit")
  total=sum(x.file_size for x in entries)
  if total>max_total:issues.append("expanded size budget")
  for x in entries:
   n=x.filename; normalized=posixpath.normpath(n.replace(chr(92),"/")); parts=normalized.split("/")
   mode=(x.external_attr>>16)&0xffff
   unsafe=(not n or n.startswith(("/",chr(92))) or ":" in parts[0] or ".." in n.replace(chr(92),"/").split("/") or normalized in (".",".."))
   if unsafe:issues.append("unsafe path:"+n)
   if normalized.casefold() in seen:issues.append("duplicate or case collision:"+n)
   seen.add(normalized.casefold())
   if stat.S_ISLNK(mode):issues.append("symlink:"+n)
   if x.flag_bits&1:issues.append("encrypted:"+n)
   if x.file_size>FAT32_MAX:issues.append("FAT32 limit:"+n)
   if x.file_size/max(1,x.compress_size)>max_ratio:issues.append("expansion ratio:"+n)
   records.append({"path":n,"bytes":x.file_size,"compressed":x.compress_size,"crc32":f"{x.CRC:08x}","directory":x.is_dir()})
 return {"entries":len(records),"expanded_bytes":total,"issues":issues,"records":records}
def compare(a,b):
 left={r["path"]:(r["bytes"],r["crc32"]) for r in a["records"] if not r["directory"]}
 right={r["path"]:(r["bytes"],r["crc32"]) for r in b["records"] if not r["directory"]}
 return {"added":sorted(right.keys()-left.keys()),"removed":sorted(left.keys()-right.keys()),"changed_candidates":sorted(k for k in left.keys()&right.keys() if left[k]!=right[k]),"same_metadata_candidates":sorted(k for k in left.keys()&right.keys() if left[k]==right[k]),"note":"CRC/size are preliminary indicators, not cryptographic equality; stream SHA-256 later on approved members."}
def tests():
 passed=[]
 def ck(n,c):
  if not c:raise AssertionError(n)
  passed.append(n)
 with tempfile.TemporaryDirectory() as td:
  p=pathlib.Path(td); a=p/"a.zip";b=p/"b.zip"; bad=p/"bad.zip"
  with zipfile.ZipFile(a,"w") as z:
   for n,v in [("system/a","same"),("vendor/b","old"),("product/c","removed")]:z.writestr(n,v)
  with zipfile.ZipFile(b,"w") as z:
   for n,v in [("system/a","same"),("vendor/b","new"),("product/d","added")]:z.writestr(n,v)
  x=inspect(a);y=inspect(b);c=compare(x,y)
  ck("entry inventory",x["entries"]==3 and not x["issues"])
  ck("added",c["added"]==["product/d"])
  ck("removed",c["removed"]==["product/c"])
  ck("modified candidates",c["changed_candidates"]==["vendor/b"])
  ck("unchanged metadata candidate",c["same_metadata_candidates"]==["system/a"])
  ck("expanded capacity gate","expanded size budget" in inspect(a,max_total=1)["issues"])
  with zipfile.ZipFile(bad,"w",compression=zipfile.ZIP_DEFLATED) as z:
   z.writestr("../escape","bad");z.writestr("/absolute","bad");z.writestr("C:/drive","bad");z.writestr("dir/../normalized","bad")
   z.writestr("Duplicate","a");z.writestr("duplicate","b")
   s=zipfile.ZipInfo("link");s.create_system=3;s.external_attr=(stat.S_IFLNK|0o777)<<16;z.writestr(s,"target")
   z.writestr("compressible",b"0"*4096)
  issues=inspect(bad,max_ratio=10)["issues"]
  ck("traversal rejected",any(i=="unsafe path:../escape" for i in issues))
  ck("absolute path rejected",any(i=="unsafe path:/absolute" for i in issues))
  ck("drive path rejected",any(i=="unsafe path:C:/drive" for i in issues))
  ck("normalized traversal rejected",any(i=="unsafe path:dir/../normalized" for i in issues))
  ck("case collision",any(i.startswith("duplicate or case collision:") for i in issues))
  ck("symlink detection","symlink:link" in issues)
  ck("compression expansion guard","expansion ratio:compressible" in issues)
  try:inspect(bad,max_entries=1);raise AssertionError("entry limit failed")
  except ValueError:passed.append("entry count guard")
  ck("no extraction",len(list(p.iterdir()))==3)
 return passed
if __name__=="__main__":
 p=tests();print(json.dumps({"scope":"synthetic ZIP fixtures only; actual firmware inspection deferred","passed":len(p),"tests":p},indent=2))

