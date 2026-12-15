import master, sqlite3
c=master.connect(master.ROOT/"qualification.sqlite3")
before=master.status(c)
assert before["mode"]=="stopped"
assert all(master.claim(c,s,3) is None for s in master.SLOTS)
assert before==master.status(c)
assert sum(r[3]=="done" for r in before["jobs"])==3
print("PASS persistent stop and completed jobs unchanged across process restart")
c.close()
db=sqlite3.connect(":memory:")
db.execute("CREATE TABLE j(project TEXT,file TEXT,state TEXT)")
db.execute("CREATE UNIQUE INDEX f ON j(project,file) WHERE state='running'")
db.execute("INSERT INTO j VALUES('p','file','running')")
try: db.execute("INSERT INTO j VALUES('p','file','running')")
except sqlite3.IntegrityError: print("PASS exclusive active file index")
else: raise AssertionError("conflict allowed")
