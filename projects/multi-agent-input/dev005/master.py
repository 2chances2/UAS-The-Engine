"""DEV005 local coordinator; cooperative, read-only qualification jobs only."""
import sqlite3, pathlib, sys, json, time, threading, concurrent.futures as cf, subprocess
ROOT=pathlib.Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/"DEV002"))
from scheduler import sample,capacity
SLOTS=("MCP02","MCP03","MCP04")
REPOS=("UAS-The-Engine","UAS-Live-Document-OS","UAS-OSIRIS-Windows-Recovery","UAS-Message-Gateway")
def connect(db):
    c=sqlite3.connect(db,timeout=10,isolation_level=None)
    c.execute("PRAGMA journal_mode=WAL"); c.execute("PRAGMA synchronous=FULL")
    c.executescript("""
    CREATE TABLE IF NOT EXISTS control(id INTEGER PRIMARY KEY CHECK(id=1),mode TEXT NOT NULL,epoch INTEGER NOT NULL);
    INSERT OR IGNORE INTO control VALUES(1,'stopped',0);
    CREATE TABLE IF NOT EXISTS repos(name TEXT PRIMARY KEY, status TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS jobs(project TEXT,job TEXT,slot TEXT CHECK(slot IN ('MCP02','MCP03','MCP04')),file TEXT,state TEXT,attempts INTEGER DEFAULT 0,epoch INTEGER,result TEXT,PRIMARY KEY(project,job));
    CREATE UNIQUE INDEX IF NOT EXISTS active_slot ON jobs(slot) WHERE state='running';
    CREATE UNIQUE INDEX IF NOT EXISTS active_file ON jobs(project,file) WHERE state='running';
    """)
    return c
def mode(c,value):
    assert value in ("stopped","paused","ready")
    c.execute("BEGIN IMMEDIATE")
    try:
        c.execute("UPDATE control SET mode=?,epoch=epoch+1 WHERE id=1",(value,))
        c.commit()
    except: c.rollback(); raise
def claim(c,slot,limit):
    if slot not in SLOTS or not 1<=limit<=3: return None
    c.execute("BEGIN IMMEDIATE")
    try:
        m,e=c.execute("SELECT mode,epoch FROM control").fetchone()
        n=c.execute("SELECT count(*) FROM jobs WHERE state='running'").fetchone()[0]
        if m!="ready" or n>=limit or c.execute("SELECT 1 FROM jobs WHERE slot=? AND state='running'",(slot,)).fetchone(): return None
        r=c.execute("""SELECT project,job,file FROM jobs j WHERE slot=? AND state='queued' AND attempts<3 AND NOT EXISTS(SELECT 1 FROM jobs a WHERE a.project=j.project AND a.file=j.file AND a.state='running') ORDER BY project,job LIMIT 1""",(slot,)).fetchone()
        if r: c.execute("UPDATE jobs SET state='running',attempts=attempts+1,epoch=? WHERE project=? AND job=?",(e,r[0],r[1]))
        return (*r,e) if r else None
    finally: c.commit()
def finish(c,r,result):
    p,j,f,e=r
    c.execute("BEGIN IMMEDIATE")
    try:
        m,now=c.execute("SELECT mode,epoch FROM control").fetchone()
        state="done" if m=="ready" and e==now else "queued"
        c.execute("UPDATE jobs SET state=CASE WHEN ?='queued' AND attempts>=3 THEN 'held' ELSE ? END,result=? WHERE project=? AND job=? AND state='running' AND epoch=?",(state,state,result if state=="done" else None,p,j,e))
        c.commit()
    except: c.rollback(); raise
def status(c):
    return {"master":"MCP01","mode":c.execute("SELECT mode FROM control").fetchone()[0],"repos":list(c.execute("SELECT * FROM repos ORDER BY name")),"jobs":list(c.execute("SELECT project,job,slot,state,attempts FROM jobs ORDER BY project,job"))}
def seed(c):
    for r in REPOS: c.execute("INSERT OR IGNORE INTO repos VALUES(?,'discovered_not_enrolled')",(r,))
def test():
    db=ROOT/"qualification.sqlite3"; c=connect(db); seed(c)
    # Separate test rows; do not touch prior versions or production queues.
    for i,s in enumerate(SLOTS):
        c.execute("INSERT OR IGNORE INTO jobs(project,job,slot,file,state) VALUES(?,?,?,?,'queued')",("qualification",s,s,s+".txt"))
    mode(c,"stopped"); assert claim(c,"MCP01",3) is None and claim(c,"MCP02",3) is None
    mode(c,"ready")
    r=claim(c,"MCP02",3)
    assert r
    c.execute("INSERT OR IGNORE INTO jobs(project,job,slot,file,state) VALUES('qualification','conflict','MCP03',?,'queued')",(r[2],))
    assert claim(c,"MCP03",3)[1]!="conflict"
    mode(c,"stopped"); finish(c,r,"discarded")
    assert c.execute("SELECT state FROM jobs WHERE job='MCP02'").fetchone()[0]=="queued"
    c.execute("UPDATE jobs SET state='queued' WHERE state='running' AND attempts<3")
    c.execute("UPDATE jobs SET state='held' WHERE job='conflict'")
    print("PASS transactional stop epoch, conflict exclusion, MCP01 rejection",flush=True)
    mode(c,"ready")
    s=sample(); n=capacity(s["freeMiB"],s["cpu"],3)
    barrier=threading.Barrier(n) if n else None
    def worker(slot):
        a=connect(db)
        try:
            r=claim(a,slot,n)
            if not r: return {"slot":slot,"state":"deferred"}
            barrier.wait(timeout=10)
            dest=ROOT.parent/"DEV004"/("worktree-"+slot)
            start=time.monotonic()
            out=subprocess.check_output(["git","-C",str(dest),"rev-parse","HEAD"],text=True,creationflags=subprocess.CREATE_NO_WINDOW).strip()
            finish(a,r,out)
            return {"slot":slot,"head":out,"start":start,"end":time.monotonic()}
        finally: a.close()
    results=[]
    try:
        if n:
            with cf.ThreadPoolExecutor(n) as pool: results=list(pool.map(worker,SLOTS[:n]))
    finally: mode(c,"stopped")
    assert c.execute("PRAGMA integrity_check").fetchone()[0]=="ok"
    out={"sample":s,"capacity":n,"results":results,**status(c)}
    (ROOT/"qualification-receipt.json").write_text(json.dumps(out,indent=2),encoding="utf-8"); print(json.dumps(out)); c.close()
def dashboard():
    import tkinter as tk
    from tkinter import messagebox
    c=connect(ROOT/"master.sqlite3"); seed(c)
    win=tk.Tk(); win.title("UAS MCP 01 — Human master monitor")
    label=tk.Label(win,text="MCP 01 | HUMAN MASTER",font=("Segoe UI",18)); label.pack(padx=20,pady=12)
    body=tk.Label(win,justify="left",font=("Consolas",10)); body.pack(padx=20,pady=8)
    def refresh():
        body.config(text=json.dumps(status(c),indent=2)); win.after(1500,refresh)
    def resume():
        if messagebox.askyesno("MCP 01","Enable local queue dispatch? No live agent adapter is connected."): mode(c,"ready")
    for title,action in [("STOP",lambda:mode(c,"stopped")),("Pause",lambda:mode(c,"paused")),("Resume",resume)]:
        tk.Button(win,text=title,command=action).pack(fill="x",padx=20,pady=4)
    def close(): mode(c,"stopped"); c.close(); win.destroy()
    win.protocol("WM_DELETE_WINDOW",close); refresh(); win.mainloop()
if __name__=="__main__":
    if "--dashboard" in sys.argv: dashboard()
    elif "--init" in sys.argv:
        c=connect(ROOT/"master.sqlite3"); seed(c); print(json.dumps(status(c))); c.close()
    else: test()
