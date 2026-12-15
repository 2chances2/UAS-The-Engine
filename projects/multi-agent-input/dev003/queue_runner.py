"""DEV003: durable SQLite queue for allowlisted idempotent hash test jobs.
Single coordinator, max four concurrent workers, no GUI input."""
import sqlite3, pathlib, sys, os, json, hashlib, concurrent.futures as cf
import msvcrt
from contextlib import contextmanager
ROOT=pathlib.Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/"DEV002"))
from scheduler import sample,capacity
@contextmanager
def coordinator(db):
    lock=db.with_suffix(".lock")
    with open(lock,"a+b") as f:
        if f.tell()==0: f.write(b"0"); f.flush()
        f.seek(0); msvcrt.locking(f.fileno(),msvcrt.LK_NBLCK,1)
        try: yield
        finally:
            f.seek(0); msvcrt.locking(f.fileno(),msvcrt.LK_UNLCK,1)
def connect(db):
    c=sqlite3.connect(db,timeout=5)
    c.execute("PRAGMA journal_mode=WAL")
    c.execute("PRAGMA synchronous=FULL")
    c.execute("CREATE TABLE IF NOT EXISTS jobs(id INTEGER PRIMARY KEY,state TEXT NOT NULL, attempts INTEGER NOT NULL DEFAULT 0,digest TEXT)")
    return c
def seed(c):
    with c: c.executemany("INSERT OR IGNORE INTO jobs(id,state) VALUES(?,'queued')",[(i,) for i in range(8)])
def recover(c):
    with c: return c.execute("UPDATE jobs SET state=CASE WHEN attempts>=3 THEN 'held' ELSE 'queued' END WHERE state='running'").rowcount
def claim(c,n):
    with c:
        ids=[r[0] for r in c.execute("SELECT id FROM jobs WHERE state='queued' AND attempts<3 ORDER BY id LIMIT ?",(n,))]
        c.executemany("UPDATE jobs SET state='running',attempts=attempts+1 WHERE id=?",[(i,) for i in ids])
    return ids
def digest(i):
    return i,hashlib.sha256(str(i).encode()*1024).hexdigest()
def finish(c,results):
    with c:
        c.executemany("UPDATE jobs SET state='done',digest=? WHERE id=? AND state='running'",[(h,i) for i,h in results])
def summary(c):
    return dict(c.execute("SELECT state,count(*) FROM jobs GROUP BY state"))
def run(db,interrupt=False):
    with coordinator(db):
        c=connect(db)
        try:
            seed(c); resumed=recover(c)
            if interrupt:
                ids=claim(c,1)
                print("intentional test interruption after durable claim",ids,flush=True)
                os._exit(17)
            samples=[]; batches=[]
            while True:
                s=sample(); n=capacity(s["freeMiB"],s["cpu"],4); samples.append({**s,"capacity":n})
                if n==0: break
                ids=claim(c,n)
                if not ids: break
                with cf.ThreadPoolExecutor(n) as pool: results=list(pool.map(digest,ids))
                finish(c,results); batches.append(ids)
            out={"recovered":resumed,"states":summary(c),"samples":samples,"batches":batches,"target":4,"logical_jobs":8,"type":"idempotent hash jobs, not AI"}
            return out
        finally: c.close()
def verify(db):
    with coordinator(db):
        c=connect(db)
        try:
            assert c.execute("PRAGMA integrity_check").fetchone()[0]=="ok"
            rows=list(c.execute("SELECT id,state,digest,attempts FROM jobs ORDER BY id"))
            assert len(rows)==8 and all(a<=3 for _,_,_,a in rows)
            assert all(h==digest(i)[1] for i,s,h,a in rows if s=="done")
            print(json.dumps({"integrity":"ok","rows":rows}))
        finally: c.close()
if __name__=="__main__":
    db=ROOT/"jobs.sqlite3"
    if "--verify" in sys.argv: verify(db)
    else:
        out=run(db,"--interrupt" in sys.argv)
        (ROOT/"queue-receipt.json").write_text(json.dumps(out,indent=2),encoding="utf-8")
        print(json.dumps(out))
