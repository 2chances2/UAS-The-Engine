import json, subprocess, time, fcntl
def run(argv, lock, timeout=60):
    start=time.monotonic()
    with open(lock,"a") as f:
        try: fcntl.flock(f,fcntl.LOCK_EX|fcntl.LOCK_NB)
        except BlockingIOError: return {"status":"busy"}
        try:
            r=subprocess.run(argv,stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL,timeout=timeout)
            return {"status":"pass" if r.returncode==0 else "fail","exit":r.returncode,"ms":round((time.monotonic()-start)*1000)}
        except subprocess.TimeoutExpired: return {"status":"timeout"}
        except OSError: return {"status":"launch_error"}
if __name__=="__main__":
    import sys
    print(json.dumps(run(sys.argv[2:],sys.argv[1]),separators=(",",":")))
