#!/usr/bin/env python3
"""Host regression only; no Android or native inference qualification."""
import subprocess, tempfile, sys
from pathlib import Path
root=Path(__file__).resolve().parent
def run(args):
    print(args,flush=True)
    subprocess.run(args,cwd=root,check=True,timeout=120)
run([sys.executable,"-m","unittest","-v","test_native_payload","test_verify_version"])
with tempfile.TemporaryDirectory() as d:
    run(["javac","--release","8","-Xlint:all,-options","-Werror","-d",d,*map(str,[root/"java/org/evoxtv/app/NativeAi.java",root/"java/org/evoxtv/app/NativeAiController.java",root/"tests/ControllerTest.java"])])
    run(["java","-cp",d,"org.evoxtv.app.ControllerTest"])
    exe=str(Path(d)/"budget")
    run(["c++","-std=c++17","-Wall","-Wextra","-Werror",str(root/"native/test_resource_budget.cpp"),"-o",exe])
    run([exe])
print("HOST_REGRESSION_PASS")
