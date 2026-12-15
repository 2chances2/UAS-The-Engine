#!/usr/bin/env python3
"""Restore the two exact bundled third-party files from the verified release source."""
from pathlib import Path
import hashlib,tarfile
base=Path(__file__).resolve().parent
archive=base.parents[1]/"releases/dev128/distribution/dev128-source-alpha9.tar.gz"
def digest(b):return hashlib.sha256(b).hexdigest()
if digest(archive.read_bytes())!="da309dc0ea17ecf981b657260342b3a0683ef89c7f6da8dea908650b79f51c95":raise SystemExit("Source archive integrity failure")
expected={
  "assets/vendor/three.core.js": "eb077d2417f61d3e6d9264c317cabc4ea35769ed6b0ab533067292a550784c20",
  "assets/vendor/three.module.js": "c8211c69345d2e9949dc7a8ac969380497aa0600a5a8ac6a459c8cd02dd9cb8a"
}
with tarfile.open(archive,"r:gz") as tar:
    for name,sha in expected.items():
        member=tar.getmember("source-alpha9/"+name)
        if not member.isfile() or member.size>2000000:raise SystemExit("Unexpected member")
        raw=tar.extractfile(member).read()
        if digest(raw)!=sha:raise SystemExit("Vendor integrity failure: "+name)
        out=base/"src"/name
        out.parent.mkdir(parents=True,exist_ok=True)
        out.write_bytes(raw)
        print(name,sha,"OK")
