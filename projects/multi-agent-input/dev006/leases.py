"""DEV006: canonical path keys and fenced leases. Qualification only; no agent execution."""
import sqlite3, pathlib, os, uuid, time, tempfile, json, threading, concurrent.futures
ROOT=pathlib.Path(__file__).resolve().parent
SLOTS=("MCP02","MCP03","MCP04")
def key(root,relative):
    root=pathlib.Path(root).resolve(strict=True)
    path=pathlib.Path(relative)
    if path.is_absolute() or path.drive or any(":" in p for p in path.parts): raise ValueError("absolute or ADS path")
    dest=(root/path).resolve()
    if not dest.is_relative_to(root) or dest==root: raise ValueError("outside repository")
    return os.path.normcase(str(dest.relative_to(root))).replace("\\","/")
def connect(db):
    c=sqlite3.connect(db,timeout=10,isolation_level=None)
    c.execute("PRAGMA journal_mode=WAL"); c.execute("PRAGMA synchronous=FULL")
    c.executescript("""CREATE TABLE IF NOT EXISTS control(id INTEGER PRIMARY KEY, mode TEXT, epoch INTEGER);
    INSERT OR IGNORE INTO control VALUES(1,'stopped',0);
    CREATE TABLE IF NOT EXISTS jobs(project TEXT, id TEXT, path TEXT, slot TEXT CHECK(slot IN ('MCP02','MCP03','MCP04')), state TEXT, attempts INTEGER DEFAULT 0, token TEXT, epoch INTEGER, deadline REAL, PRIMARY KEY(project,id));
    CREATE UNIQUE INDEX IF NOT EXISTS slot_active ON jobs(slot) WHERE state='running';
    CREATE UNIQUE INDEX IF NOT EXISTS path_active ON jobs(project,path) WHERE state='running';""")
    return c
def tx(c,fn):
    c.execute("BEGIN IMMEDIATE")
    try:
        r=fn(); c.commit(); return r
    except BaseException: c.rollback(); raise
def setmode(c,m):
    if m not in ("ready","paused","stopped"): raise ValueError(m)
    return tx(c,lambda:c.execute("UPDATE control SET mode=?,epoch=epoch+1 WHERE id=1",(m,)))
def claim(c,slot,limit=3):
    if slot not in SLOTS or not 1<=limit<=3: return None
    def f():
        m,e=c.execute("SELECT mode,epoch FROM control").fetchone()
        if m!="ready" or c.execute("SELECT count(*) FROM jobs WHERE state='running'").fetchone()[0]>=limit: return None
        if c.execute("SELECT 1 FROM jobs WHERE slot=? AND state='running'",(slot,)).fetchone(): return None
        row=c.execute("""SELECT project,id FROM jobs j WHERE slot=? AND state='queued' AND attempts<3 AND NOT EXISTS(SELECT 1 FROM jobs a WHERE a.project=j.project AND a.path=j.path AND a.state='running') ORDER BY id LIMIT 1""",(slot,)).fetchone()
        if not row: return None
        token=uuid.uuid4().hex
        c.execute("UPDATE jobs SET state='running',attempts=attempts+1,token=?,epoch=?,deadline=? WHERE project=? AND id=?",(token,e,time.time()+30,*row))
        return (*row,token)
    return tx(c,f)
def valid(c,lease):
    return bool(c.execute("""SELECT 1 FROM jobs j JOIN control x ON x.id=1 WHERE j.project=? AND j.id=? AND j.token=? AND j.state='running' AND x.mode='ready' AND j.epoch=x.epoch AND j.deadline>?""",(*lease,time.time())).fetchone())
def finish(c,lease):
    def f():
        if not valid(c,lease): return False
        return c.execute("UPDATE jobs SET state='done',token=NULL WHERE project=? AND id=? AND token=?",lease).rowcount==1
    return tx(c,f)
def quarantine(c):
    # Never automatically recycle an expired lease: previous worker may still be alive.
    return tx(c,lambda:c.execute("""UPDATE jobs SET state='held',token=NULL WHERE state='running' AND deadline<=?""",(time.time(),)).rowcount)
def test():
    with tempfile.TemporaryDirectory(dir=ROOT) as tmp:
        p=pathlib.Path(tmp); db=p/"test.sqlite3"; c=connect(db)
        assert key(p,"A.txt")==key(p,"a.TXT")
        assert key(p,"sub/../a.txt")==key(p,"a.txt")
        for bad in ("../escape","C:/Windows/file","a.txt:stream"):
            try: key(p,bad)
            except ValueError: pass
            else: raise AssertionError(bad)
        for i,s in enumerate(SLOTS): c.execute("INSERT INTO jobs(project,id,path,slot,state) VALUES(?,?,?,?, 'queued')",("test",str(i),key(p,"A.txt" if i<2 else "b.txt"),s))
        assert claim(c,"MCP01") is None and claim(c,"MCP02") is None
        setmode(c,"ready")
        def worker(s):
            a=connect(db)
            try: return claim(a,s)
            finally: a.close()
        with concurrent.futures.ThreadPoolExecutor(3) as pool: leases=[x for x in pool.map(worker,SLOTS) if x]
        assert len(leases)==2 and all(valid(c,x) for x in leases)
        setmode(c,"paused"); assert all(not valid(c,x) and not finish(c,x) for x in leases)
        assert claim(c,"MCP02") is None
        setmode(c,"stopped"); c.execute("UPDATE jobs SET deadline=0 WHERE state='running'")
        assert quarantine(c)==2 and all(not finish(c,x) for x in leases)
        assert c.execute("PRAGMA integrity_check").fetchone()[0]=="ok"
        out={"canonical_paths":"pass","concurrent_claims":len(leases),"conflicting_claim_denied":True,"pause_fence":True,"stale_lease_quarantine":2,"mode":"stopped","live_agents":0}
        c.close()
    (ROOT/"lease-receipt.json").write_text(json.dumps(out,indent=2),encoding="utf-8")
    print(json.dumps(out))
if __name__=="__main__": test()
