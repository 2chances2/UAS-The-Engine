"""DEV007 lease integration: private test processes, no live AI or input."""
import pathlib, sys, sqlite3, tempfile, subprocess, time, json, os
ROOT=pathlib.Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/"DEV006"))
import leases
def connect(db):
    c=leases.connect(db)
    # Held leases retain ownership until separately verified worker exit.
    c.executescript("""CREATE UNIQUE INDEX IF NOT EXISTS occupied_path ON jobs(project,path) WHERE state IN ('running','held');
    CREATE UNIQUE INDEX IF NOT EXISTS occupied_slot ON jobs(slot) WHERE state IN ('running','held');""")
    return c
def claim(c,slot):
    # Single transaction check and dispatch through original claim logic would nest
    # transactions. Reuse its token/epoch schema with a fenced admission check.
    if slot not in leases.SLOTS: return None
    def f():
        import uuid
        m,e=c.execute("SELECT mode,epoch FROM control").fetchone()
        if m!="ready": return None
        if c.execute("SELECT count(*) FROM jobs WHERE state IN ('running','held')").fetchone()[0]>=3: return None
        if c.execute("SELECT 1 FROM jobs WHERE slot=? AND state IN ('running','held')",(slot,)).fetchone(): return None
        row=c.execute("""SELECT project,id FROM jobs j WHERE slot=? AND state='queued' AND attempts<3 AND NOT EXISTS(SELECT 1 FROM jobs a WHERE a.project=j.project AND a.path=j.path AND a.state IN ('running','held')) ORDER BY id LIMIT 1""",(slot,)).fetchone()
        if not row:return None
        t=uuid.uuid4().hex
        c.execute("UPDATE jobs SET state='running',attempts=attempts+1,token=?,epoch=?,deadline=? WHERE project=? AND id=?",(t,e,time.time()+30,*row))
        return (*row,t)
    return leases.tx(c,f)
def child(cancel,ready):
    pathlib.Path(ready).write_text(str(os.getpid()))
    until=time.monotonic()+15
    while time.monotonic()<until:
        if pathlib.Path(cancel).exists(): return 23
        time.sleep(.05)
    return 24
def test():
    with tempfile.TemporaryDirectory(dir=ROOT) as tmp:
        p=pathlib.Path(tmp); c=connect(p/"lease.sqlite3")
        c.execute("INSERT INTO jobs(project,id,path,slot,state) VALUES('test','a','same.txt','MCP02','queued'),('test','b','same.txt','MCP03','queued')")
        leases.setmode(c,"ready"); a=claim(c,"MCP02"); assert a
        cancel=p/"cancel"; ready=p/"ready"
        proc=subprocess.Popen([sys.executable,__file__,"--child",str(cancel),str(ready)],creationflags=subprocess.CREATE_NO_WINDOW)
        try:
            until=time.monotonic()+5
            while not ready.exists() and time.monotonic()<until: time.sleep(.05)
            assert ready.exists() and int(ready.read_text())==proc.pid and proc.poll() is None
            leases.setmode(c,"stopped")
            c.execute("UPDATE jobs SET deadline=0 WHERE state='running'")
            assert leases.quarantine(c)==1
            leases.setmode(c,"ready")
            assert claim(c,"MCP03") is None and not leases.finish(c,a)
            leases.setmode(c,"stopped")
        finally:
            cancel.write_text("stop")
            rc=proc.wait(timeout=16)
        assert rc==23 and proc.poll()==23
        # Release only this private job after the owned process handle proves exit.
        c.execute("UPDATE jobs SET state='cancelled' WHERE project='test' AND id='a' AND state='held'")
        leases.setmode(c,"ready"); b=claim(c,"MCP03"); assert b and leases.finish(c,b)
        leases.setmode(c,"stopped")
        assert c.execute("PRAGMA integrity_check").fetchone()[0]=="ok"
        out={"owned_test_pid":proc.pid,"cooperative_cancel_exit":rc,"held_conflict_denied":True,"stale_result_denied":True,"release_after_exit":True,"successor_completed":True,"final_state":"stopped","live_ai":0}
        c.close()
    (ROOT/"integration-receipt.json").write_text(json.dumps(out,indent=2),encoding="utf-8")
    print(json.dumps(out))
if __name__=="__main__":
    if len(sys.argv)>1 and sys.argv[1]=="--child": sys.exit(child(*sys.argv[2:]))
    test()
