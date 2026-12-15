import copy,datetime as dt,json,unittest
from pathlib import Path
from monitor import validate,render

class MonitorTests(unittest.TestCase):
    def setUp(self):
        self.s=json.loads(Path("snapshot.json").read_text(encoding="utf-8"))
    def test_valid(self): self.assertEqual(str(validate(self.s)),"2026-12-15")
    def test_dashboard(self):
        dashboard=render(self.s,dt.date(2026,12,15))
        for project in self.s["projects"]:
            row=f"| {project['name']} | {project['version']} | {project['stage']} | {project['release']} |"
            self.assertIn(row,dashboard)
    def test_stale(self): self.assertIn("STALE",render(self.s,dt.date(2026,12,16)))
    def test_future(self): self.assertIn("FUTURE DATE",render(self.s,dt.date(2026,12,14)))
    def test_duplicate(self):
        self.s["projects"].append(copy.deepcopy(self.s["projects"][0]))
        with self.assertRaises(ValueError): validate(self.s)
    def test_counts(self):
        self.s["projects"][0]["metrics"][0]["passed"]=16
        with self.assertRaises(ValueError): validate(self.s)
    def test_promotion(self):
        self.s["projects"][0]["release"]="PASS"
        with self.assertRaises(ValueError): validate(self.s)
    def test_authority(self):
        self.s["execution_authorized"]=True
        with self.assertRaises(ValueError): validate(self.s)
    def test_missing_evidence(self):
        self.s["projects"][0]["sources"]=[]
        with self.assertRaises(ValueError): validate(self.s)
    def test_bad_url(self):
        self.s["projects"][0]["sources"]=["https://example.invalid"]
        with self.assertRaises(ValueError): validate(self.s)
    def test_bad_scope(self):
        self.s["projects"][0]["metrics"][0]["scope"]=""
        with self.assertRaises(ValueError): validate(self.s)

if __name__=="__main__": unittest.main()
