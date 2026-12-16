import argparse,json,re,subprocess
from pathlib import Path
def verify(v, filename, badging, edition):
    if edition not in ('lite','full'):
        raise ValueError('invalid edition')
    version=v["version"]
    if not re.fullmatch(r"(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)-alpha\.(0|[1-9]\d*)",version):
        raise ValueError("invalid candidate SemVer")
    if type(v["androidVersionCode"]) is not int or v["androidVersionCode"]<=v["baseline"]["androidVersionCode"]:
        raise ValueError("non-increasing versionCode")
    expected=v["artifactPattern"].format(version=version,revision=v["revision"].lower(),edition=edition)
    if filename!=expected: raise ValueError("filename mismatch")
    package=re.search(r"^package: name='([^']+)' versionCode='([^']+)' versionName='([^']+)'",badging,re.M)
    if not package or package.groups()!=("org.evoxtv.app."+("light" if edition=="lite" else "full"),str(v["androidVersionCode"]),version):
        raise ValueError("APK metadata mismatch")
    return True
if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("apk",type=Path)
    p.add_argument("--manifest",type=Path,default=Path(__file__).with_name("VERSION.json"))
    p.add_argument("edition",choices=["lite","full"])
    a=p.parse_args()
    v=json.loads(a.manifest.read_text())
    verify(v,a.apk.name,subprocess.check_output(["aapt","dump","badging",str(a.apk)],text=True),a.edition)
    subprocess.run(["apksigner","verify","--verbose",str(a.apk)],check=True)
    print("VERSION_GATE_PASS")
