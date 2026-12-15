#!/usr/bin/env python3
"""Delete only provably redundant EvoXTV transport encodings, never system/app data."""
import pathlib,base64,hashlib,json,argparse,time,os
root=pathlib.Path.home()/'EvoXTV/DEV'
p=argparse.ArgumentParser();p.add_argument('--apply',action='store_true');a=p.parse_args()
def digest(f):
 with f.open('rb') as s:return hashlib.file_digest(s,'sha256').hexdigest()
out=[]
for d in sorted(root.glob('dev[0-9]*')):
 if d.is_symlink() or not d.is_dir():continue
 for f in sorted(d.glob('*.b64')):
  original=f.with_suffix('')
  if f.is_symlink() or original.is_symlink() or not original.is_file() or f.stat().st_size>16*1024**2:continue
  try:
   decoded=base64.b64decode(b''.join(f.read_bytes().split()),validate=True)
   if hashlib.sha256(decoded).hexdigest()!=digest(original):continue
   size=f.stat().st_size
   if a.apply:
    if hashlib.sha256(decoded).hexdigest()!=digest(original):continue
    f.unlink()
   out.append({'relative_path':str(f.relative_to(root)),'bytes':size,'action':'removed_duplicate' if a.apply else 'eligible_duplicate'})
  except (OSError,ValueError):continue
receipt={'schema':1,'observed':int(time.time()),'scope':'EvoXTV owned exact base64 duplicates only','mode':'apply' if a.apply else 'preview','files':out,'bytes':sum(x['bytes'] for x in out),'protected':['original files','release archives','offline packages','models','keys','other apps','OEM/security services']}
print(json.dumps(receipt,indent=2))
