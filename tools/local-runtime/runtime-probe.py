#!/usr/bin/env python3
"""Bounded local runtime probe. No network, install, arbitrary arguments or shell."""
import json, shutil, subprocess, sys, pathlib, time
ROOT=pathlib.Path(__file__).resolve().parent
CMDS={"node":["node","--version"],"npm":["npm","--version"],"python":[sys.executable,"--version"],"pip":[sys.executable,"-m","pip","--version"],"git":["git","--version"],"curl":["curl","--version"],"adb":["adb","version"],"clang":["clang","--version"],"scrcpy":["scrcpy","--version"],"ffmpeg":["ffmpeg","-version"],"go":["go","version"],"rustc":["rustc","--version"]}
def run(args,cwd=None):
    try:
        if not shutil.which(args[0]):return {"state":"NOT_INSTALLED"}
        p=subprocess.run(args,cwd=cwd,capture_output=True,text=True,timeout=5)
        return {"state":"PASS" if p.returncode==0 else "FAILED","exit":p.returncode,"output":(p.stdout or p.stderr).strip().splitlines()[:2]}
    except subprocess.TimeoutExpired:return {"state":"TIMEOUT"}
    except OSError:return {"state":"UNAVAILABLE"}
def inventory():return {"scope":"Termux local runtime, not Android APK sandbox","time":int(time.time()),"tools":{k:run(v) for k,v in CMDS.items()}}
def npm_test():return {"scope":"Local project npm script; no package download","result":run(["npm","--offline","--ignore-scripts","--silent","run","diagnostic"],ROOT)}
if __name__=="__main__":
    print(json.dumps(npm_test() if sys.argv[1:]==["npm"] else inventory(),indent=2))
