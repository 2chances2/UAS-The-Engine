"""Verify detached manifest signature with a separately trusted public key."""
import json, subprocess, re
from pathlib import Path
def verify(manifest, signature, trusted_key):
    subprocess.run(["openssl","dgst","-sha256","-verify",str(trusted_key),"-signature",str(signature),str(manifest)],check=True,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=15)
    d=json.loads(Path(manifest).read_bytes())
    if type(d["versionCode"]) is not int or d["versionCode"]<=0: raise ValueError("version")
    if set(d["editions"])!={"lite","full"}: raise ValueError("editions")
    for e,a in d["editions"].items():
        if not re.fullmatch("[0-9a-f]{64}",a["sha256"]) or not re.fullmatch("[0-9a-f]{64}",a["signer"]): raise ValueError("digest")
        if a["package"]!="org.evoxtv.app."+("light" if e=="lite" else "full"): raise ValueError("package")
    return d
