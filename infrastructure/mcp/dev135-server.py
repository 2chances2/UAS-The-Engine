#!/usr/bin/env python3
"""EvoXTV DEV126 restricted MCP stdio adapter. No general shell, no writes."""
import json, os, subprocess, sys, urllib.request, urllib.error
from pathlib import Path

REPO="2chances2/UAS-The-Engine"
ROOT=Path(os.environ.get("EVOXTV_REPO_ROOT",Path(__file__).resolve().parents[2]))
DOCS={"status":"docs/current-status.json","capabilities":"devices/capabilities.json","rigs":"infrastructure/rigs/registry.json","resources":"infrastructure/registries/system-resources.json","memory":"infrastructure/knowledge/UAS Engineering.canvas"}
VERSIONS=("2025-11-25","2025-06-18","2025-03-26")
def local(name):
    p=ROOT/DOCS[name]
    if not p.is_file(): raise RuntimeError("Local repository snapshot not provisioned")
    if p.stat().st_size>2_000_000: raise RuntimeError("Snapshot exceeds bound")
    return json.loads(p.read_text())
def adb(*args):
    serial=os.environ.get("EVOXTV_ADB_SERIAL")
    if not serial: raise RuntimeError("No explicitly configured ADB device")
    p=subprocess.run(["adb","-s",serial,"shell",*args],capture_output=True,text=True,timeout=8,check=True)
    return p.stdout.strip()
def device():
    model=adb("getprop","ro.product.model")
    expected=os.environ.get("EVOXTV_EXPECTED_MODEL")
    hardware=adb("getprop","ro.hardware.version_id")
    if not expected or model!=expected or not os.environ.get("EVOXTV_EXPECTED_HARDWARE") or hardware!=os.environ["EVOXTV_EXPECTED_HARDWARE"]: raise RuntimeError("Device identity gate not satisfied")
    return {"source":"ADB live read-only","model":model,"android":adb("getprop","ro.build.version.release"),"api":adb("getprop","ro.build.version.sdk"),"hardware":hardware,"firmware_family":adb("getprop","ro.software.version_id"),"gles":adb("getprop","ro.opengles.version")}
def github():
    token=os.environ.get("EVOXTV_GITHUB_READ_TOKEN")
    if not token: raise RuntimeError("Repository-scoped read credential not provisioned")
    # Fixed HTTPS endpoint, reject redirects to avoid credential forwarding.
    class NoRedirect(urllib.request.HTTPRedirectHandler):
        def redirect_request(self,*a,**k): return None
    opener=urllib.request.build_opener(NoRedirect())
    req=urllib.request.Request("https://api.github.com/repos/"+REPO+"/commits/main",headers={"Authorization":"Bearer "+token,"Accept":"application/vnd.github+json","User-Agent":"EvoXTV-DEV126"})
    with opener.open(req,timeout=8) as response:
        data=json.loads(response.read(2_000_001))
    return {"repository":REPO,"ref":"main","sha":data["sha"],"url":data["html_url"]}
def runtime_inventory():
    return local_runtime([])
def npm_diagnostic():
    return local_runtime(["npm"])
def local_runtime(args):
    path=ROOT / "DEV/dev132/runtime-probe.py"
    # Resolve by sibling checkpoint, independent of repository snapshot configuration.
    path=Path(__file__).resolve().parent.parent / "dev132/runtime-probe.py"
    result=subprocess.run([sys.executable,str(path),*args],capture_output=True,text=True,timeout=30,check=True)
    if len(result.stdout)>65536:raise RuntimeError("Runtime output exceeds bound")
    return json.loads(result.stdout)
def offline_op(name):
    path=Path(__file__).resolve().parent.parent / "dev135/dev135-evoxtv-v0.1.0-alpha.15-offline-engine.sh"
    result=subprocess.run(["bash",str(path),name],capture_output=True,text=True,timeout=25,check=True)
    if len(result.stdout)>150000:raise RuntimeError("Local output exceeds bound")
    data=json.loads(result.stdout)
    if name=="packages":return {"status":data["status"],"count":data["count"],"scope":data["scope"]}
    return data

TOOLS={
 "offline_media":("Run local synthetic media encode and probe",lambda:offline_op("media-test")),
 "offline_release":("Verify actual local release artifact hashes",lambda:offline_op("verify-release")),
 "offline_history":("Read local engine SQLite evidence",lambda:offline_op("history")),
 "offline_packages":("Count installed local packages",lambda:offline_op("packages")),
 "runtime_inventory":("Read local runtime versions using fixed commands",runtime_inventory),
 "npm_diagnostic":("Run fixed offline npm diagnostic without package installation",npm_diagnostic),
 "device_status":("Live hardware/software identification for the configured reference device",device),
 "project_status":("Read the local canonical project status snapshot",lambda:local("status")),
 "hardware_capabilities":("Read scoped capability and dependency records",lambda:local("capabilities")),
 "rig_registry":("Read qualified engineering rigs",lambda:local("rigs")),
 "resource_registry":("Read declared integrations and resource status",lambda:local("resources")),
 "memory_graph":("Read the existing knowledge graph and edges",lambda:local("memory")),
 "github_head":("Read current main commit through a separately provisioned read-only credential",github)
}
def reply(i,result=None,error=None):
    msg={"jsonrpc":"2.0","id":i}
    msg.update({"error":error} if error else {"result":result})
    print(json.dumps(msg,separators=(",",":")),flush=True)
def handle(m):
    if not isinstance(m,dict) or m.get("jsonrpc")!="2.0": return
    if "id" not in m: return
    i=m["id"]; method=m.get("method"); p=m.get("params",{})
    if not isinstance(p,dict): return reply(i,error={"code":-32602,"message":"Invalid params"})
    if method=="initialize":
        v=p.get("protocolVersion")
        return reply(i,{"protocolVersion":v if v in VERSIONS else VERSIONS[0],"capabilities":{"tools":{"listChanged":False}},"serverInfo":{"name":"evoxtv-readonly","version":"0.1.0-alpha.15"}})
    if method=="ping": return reply(i,{})
    if method=="tools/list":
        return reply(i,{"tools":[{"name":n,"description":d,"inputSchema":{"type":"object","properties":{},"additionalProperties":False},"annotations":{"readOnlyHint":n not in ("offline_media","offline_release","offline_packages"),"destructiveHint":False,"openWorldHint":n=="github_head"}} for n,(d,_) in TOOLS.items()]})
    if method=="tools/call":
        name=p.get("name"); args=p.get("arguments",{})
        if not isinstance(name,str) or name not in TOOLS or args!={}: return reply(i,error={"code":-32602,"message":"Unknown tool or arguments"})
        try:
            v=TOOLS[name][1]()
            return reply(i,{"content":[{"type":"text","text":json.dumps(v,ensure_ascii=False)}],"isError":False})
        except Exception as e:
            msg=str(e) if isinstance(e,RuntimeError) else "Tool failed or timed out; inspect local configuration"
            return reply(i,{"content":[{"type":"text","text":msg}],"isError":True})
    return reply(i,error={"code":-32601,"message":"Method not found"})
def main():
    for line in sys.stdin:
        if len(line)>65536: continue
        try: handle(json.loads(line))
        except (ValueError,TypeError): reply(None,error={"code":-32700,"message":"Invalid JSON"})
if __name__=="__main__": main()
