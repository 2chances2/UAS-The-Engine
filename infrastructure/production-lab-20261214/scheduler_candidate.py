"""UAS persistent dependency scheduler, isolated candidate; no live command dispatch."""
import sqlite3, pathlib, tempfile, json, time, hashlib, sys
STAGES=("acquire","verify","usb","cloud","inventory","compare")
class Ledger:
 def __init__(self,p):
  self.db=sqlite3.connect(p,timeout=2,isolation_level=None)
  self.db.execute("PRAGMA foreign_keys=ON")
  self.db.executescript("""CREATE TABLE IF NOT EXISTS task(id TEXT PRIMARY KEY, state TEXT NOT NULL CHECK(state IN ('QUEUED','RUNNING','PASS','HOLD','FAILED')), attempts INTEGER NOT NULL DEFAULT 0, lease TEXT, evidence TEXT);
CREATE TABLE IF NOT EXISTS dependency(task TEXT REFERENCES task(id), prerequisite TEXT REFERENCES task(id), PRIMARY KEY(task,prerequisite));""")
 def seed(self):
  with self.db:
   for s in STAGES:self.db.execute("INSERT OR IGNORE INTO task(id,state) VALUES(?,'QUEUED')",(s,))
   for a,b in zip(STAGES[1:],STAGES):self.db.execute("INSERT OR IGNORE INTO dependency VALUES(?,?)",(a,b))
 def claim(self,worker,free,required,reserve):
  if not worker or min(free,required,reserve)<0 or free<required+reserve:return None
  self.db.execute("BEGIN IMMEDIATE")
  try:
   row=self.db.execute("""SELECT id FROM task t WHERE state='QUEUED' AND attempts<2 AND NOT EXISTS(SELECT 1 FROM dependency d JOIN task p ON p.id=d.prerequisite WHERE d.task=t.id AND p.state!='PASS') ORDER BY rowid LIMIT 1""").fetchone()
   if row:self.db.execute("UPDATE task SET state='RUNNING',attempts=attempts+1,lease=? WHERE id=?",(worker,row[0]))
   self.db.execute("COMMIT");return row[0] if row else None
  except BaseException:self.db.execute("ROLLBACK");raise
 def finish(self,task,worker,state,evidence):
  if state not in ("PASS","HOLD","FAILED"):raise ValueError("invalid state")
  if not isinstance(evidence,str) or not evidence.strip():raise ValueError("evidence required")
  n=self.db.execute("UPDATE task SET state=?,evidence=?,lease=NULL WHERE id=? AND state='RUNNING' AND lease=?",(state,evidence,task,worker)).rowcount
  if n!=1:raise ValueError("invalid lease")
 def retry(self,task,transient):
  if not transient:return False
  return self.db.execute("UPDATE task SET state='QUEUED' WHERE id=? AND state='FAILED' AND attempts<2",(task,)).rowcount==1
 def snapshot(self):return self.db.execute("SELECT id,state,attempts FROM task ORDER BY rowid").fetchall()
 def close(self):self.db.close()
def tests():
 passed=[]
 def ck(name,condition):
  if not condition:raise AssertionError(name)
  passed.append(name)
 with tempfile.TemporaryDirectory() as td:
  p=pathlib.Path(td)/"fixture.sqlite"; a=Ledger(p);a.seed();a.seed();b=Ledger(p)
  ck("idempotent seed",len(a.snapshot())==6)
  ck("protected reserve",a.claim("a",10,6,5) is None)
  ck("dependency order",a.claim("a",20,6,5)=="acquire")
  ck("duplicate claim blocked",b.claim("b",20,6,5) is None)
  try:b.finish("acquire","b","PASS","fake");raise AssertionError("lease accepted")
  except ValueError:passed.append("foreign lease rejected")
  try:a.finish("acquire","a","PASS","");raise AssertionError("missing evidence accepted")
  except ValueError:passed.append("evidence required")
  a.close();a=Ledger(p);ck("persistent running state",a.snapshot()[0]==("acquire","RUNNING",1))
  a.finish("acquire","a","FAILED","fixture network timeout")
  ck("nontransient retry blocked",not a.retry("acquire",False))
  ck("transient retry admitted",a.retry("acquire",True))
  ck("retry claim",b.claim("b",20,6,5)=="acquire")
  b.finish("acquire","b","FAILED","fixture second timeout")
  ck("retry cap",not a.retry("acquire",True))
  ck("dependent tasks blocked on failed prerequisite",a.claim("a",20,6,5) is None)
  a.close();b.close()
  c=Ledger(pathlib.Path(td)/"second.sqlite");c.seed()
  for stage in STAGES:
   assert c.claim("fixture",20,6,5)==stage
   c.finish(stage,"fixture","PASS","synthetic verified receipt")
  ck("complete ordered fixture",all(x[1]=="PASS" for x in c.snapshot()))
  ck("completed work not repeated",c.claim("fixture",20,6,5) is None)
  ck("database integrity",c.db.execute("PRAGMA integrity_check").fetchone()[0]=="ok")
  c.close()
 return passed
if __name__=="__main__":
 p=tests();print(json.dumps({"scope":"synthetic fixtures only; no live dispatch","passed":len(p),"tests":p,"sqlite_version":sqlite3.sqlite_version},indent=2))

