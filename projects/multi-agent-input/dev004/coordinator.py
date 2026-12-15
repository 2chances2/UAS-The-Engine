"""UAS DEV004 alpha.4: local qualification harness, no GUI or live MCP agents."""
import pathlib, sqlite3, sys, subprocess, concurrent.futures as cf, json, hashlib, time, os
ROOT=pathlib.Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/"DEV002"))
from scheduler import sample,capacity
sys.path.insert(0,str(ROOT.parent/"DEV003"))
from queue_runner import coordinator
SLOTS={"MCP02":"development","MCP03":"research","MCP04":"testing-integration"}
def git(path,*args):
    return subprocess.check_output(["git","-C",str(path),*args],text=True,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW).strip()
def worktrees():
    base=ROOT/"qualification-repo"; base.mkdir(exist_ok=True)
    if not (base/".git").exists():
        git(base,"init","-b","main")
        (base/"README.md").write_text("UAS disposable qualification repository\n",encoding="utf-8")
        git(base,"add","README.md")
        git(base,"-c","user.name=UAS Test","-c","user.email=uas-test@example.invalid","commit","-m","Test baseline")
    head=git(base,"rev-parse","HEAD"); result={}
    for slot in SLOTS:
        dest=ROOT/("worktree-"+slot)
        branch="qualification/"+slot.lower()
        if not dest.exists(): git(base,"worktree","add","-b",branch,str(dest),head)
        assert git(dest,"branch","--show-current")==branch
        result[slot]=str(dest)
    return base,head,result
def dbopen():
    c=sqlite3.connect(ROOT/"global-qualification.sqlite3",timeout=10)
    c.execute("PRAGMA journal_mode=WAL"); c.execute("PRAGMA synchronous=FULL")
    c.execute("CREATE TABLE IF NOT EXISTS control(id INTEGER PRIMARY KEY CHECK(id=1), stopped INTEGER NOT NULL)")
    c.execute("INSERT OR IGNORE INTO control VALUES(1,1)")
    c.execute("CREATE TABLE IF NOT EXISTS jobs(project TEXT, job TEXT, slot TEXT CHECK(slot IN ('MCP02','MCP03','MCP04')), state TEXT, attempts INTEGER DEFAULT 0, result TEXT, PRIMARY KEY(project,job))")
    c.commit(); return c
def stop(c,value):
    with c: c.execute("UPDATE control SET stopped=? WHERE id=1",(int(value),))
def stopped(c):
    return bool(c.execute("SELECT stopped FROM control WHERE id=1").fetchone()[0])
def snapshot(c):
    return [list(r) for r in c.execute("SELECT project,job,slot,state,attempts,result FROM jobs ORDER BY project,job")]
def run():
    with coordinator(ROOT/"global-qualification.sqlite3"):
        base,head,paths=worktrees(); c=dbopen()
        try:
            with c:
                c.executemany("INSERT OR IGNORE INTO jobs(project,job,slot,state) VALUES(?,?,?,'queued')",[("qualification-repo",s,s) for s in SLOTS])
                c.execute("UPDATE jobs SET state=CASE WHEN attempts>=3 THEN 'held' ELSE 'queued' END WHERE state='running'")
            stop(c,True)
            assert stopped(c)
            # A stop blocks dispatch; only the explicit qualification below resumes.
            assert not eligible(c,3)
            stop(c,False)
            samples=[]; batches=[]
            while True:
                s=sample(); n=capacity(s["freeMiB"],s["cpu"],3); samples.append({**s,"capacity":n})
                rows=eligible(c,n)
                if not rows: break
                with c:
                    c.executemany("UPDATE jobs SET state='running', attempts=attempts+1 WHERE project=? AND job=?",[(p,j) for p,j,_ in rows])
                with cf.ThreadPoolExecutor(max_workers=len(rows)) as pool:
                    results=list(pool.map(lambda r: (r,git(pathlib.Path(paths[r[2]]),"rev-parse","HEAD")),rows))
                with c:
                    for (p,j,slot),digest in results:
                        assert digest==head
                        c.execute("UPDATE jobs SET state='done',result=? WHERE project=? AND job=?",(digest,p,j))
                batches.append([r[2] for r in rows])
            stop(c,True)
            assert stopped(c) and not eligible(c,3)
            assert git(base,"rev-parse","HEAD")==head and not git(base,"status","--porcelain")
            assert c.execute("PRAGMA integrity_check").fetchone()[0]=="ok"
            out={"master":"MCP01","workers":SLOTS,"samples":samples,"batches":batches,"jobs":snapshot(c),"stopped":stopped(c),"head":head,"worktrees":paths,"main_unchanged":True,"scope":"disposable local repository; read-only git jobs"}
            (ROOT/"qualification-receipt.json").write_text(json.dumps(out,indent=2),encoding="utf-8")
            print(json.dumps(out))
        finally:
            stop(c,True); c.close()
def eligible(c,n):
    if n<=0 or stopped(c): return []
    return list(c.execute("SELECT project,job,slot FROM jobs WHERE state='queued' AND attempts<3 ORDER BY job LIMIT ?",(n,)))
if __name__=="__main__":
    if "--stop" in sys.argv or "--status" in sys.argv:
        c=dbopen()
        if "--stop" in sys.argv: stop(c,True)
        print(json.dumps({"stopped":stopped(c),"jobs":snapshot(c)})); c.close()
    else: run()
