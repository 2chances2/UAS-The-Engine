"""Synthetic planner regression; no live devices, providers, or dispatch."""
import unittest
from vibe_planner import plan, CHECKS

def row(key, project="EvoXTV", **changes):
    data = dict(project=project,id=key,priority="P1",eligibility="READY",
                outcome="PENDING",running=False,kind="development",
                lightweight_verified=True,verified_downstream_count=0)
    data.update({k:True for k in CHECKS})
    data.update(changes)
    return data

class PlannerTests(unittest.TestCase):
    def test_tv_cap(self):
        r=plan([row(str(i)) for i in range(6)],{"EvoXTV":9})
        self.assertEqual(len(r["recommended"]),3)
        self.assertEqual(len(r["queue"]),6)
    def test_document_cap(self):
        r=plan([row(str(i),"Live Document OS") for i in range(25)],{"Live Document OS":30})
        self.assertEqual(len(r["recommended"]),20)
    def test_stricter_cap(self):
        self.assertEqual(len(plan([row("1"),row("2")],{"EvoXTV":1})["recommended"]),1)
    def test_missing_budget(self):
        self.assertFalse(plan([row("1")],{})["recommended"])
    def test_blocked(self):
        self.assertFalse(plan([row("1",eligibility="BLOCKED")],{"EvoXTV":3})["recommended"])
    def test_missing_evidence(self):
        t=row("1"); del t["authority_verified"]
        self.assertFalse(plan([t],{"EvoXTV":3})["recommended"])
    def test_running(self):
        self.assertFalse(plan([row("1",running=True)],{"EvoXTV":3})["recommended"])
    def test_verified(self):
        self.assertFalse(plan([row("1",outcome="PASS")],{"EvoXTV":3})["recommended"])
    def test_regression(self):
        self.assertTrue(plan([row("1",outcome="PASS",regression_trigger=True)],{"EvoXTV":3})["recommended"])
    def test_mode(self):
        self.assertFalse(plan([row("1")],{"EvoXTV":3},mode="sync")["recommended"])
    def test_lightweight(self):
        self.assertFalse(plan([row("1",lightweight_verified=False)],{"EvoXTV":3},mode="lightweight")["recommended"])
    def test_critical_order(self):
        r=plan([row("1"),row("2",priority="P0")],{"EvoXTV":1})
        self.assertEqual(r["recommended"][0]["id"],"2")
    def test_downstream_order(self):
        r=plan([row("1"),row("2",verified_downstream_count=2)],{"EvoXTV":1})
        self.assertEqual(r["recommended"][0]["id"],"2")
    def test_explicit_blocked_selection(self):
        r=plan([row("1",eligibility="BLOCKED")],{"EvoXTV":3},selected=[{"project":"EvoXTV","id":"1"}])
        self.assertFalse(r["recommended"]); self.assertEqual(len(r["deferred"]),1)
    def test_independent_project(self):
        r=plan([row("1",eligibility="BLOCKED"),row("2","Message Gateway")],{"EvoXTV":3,"Message Gateway":1})
        self.assertEqual(r["recommended"],[{"project":"Message Gateway","id":"2"}])
    def test_scope(self):
        r=plan([row("1"),row("2","Message Gateway")],{"EvoXTV":3,"Message Gateway":1},scope="Message Gateway")
        self.assertEqual(len(r["queue"]),1)
    def test_unknown_selection(self):
        with self.assertRaises(ValueError):
            plan([row("1")],{"EvoXTV":3},selected=[{"project":"EvoXTV","id":"2"}])
    def test_duplicate_id(self):
        with self.assertRaises(ValueError):
            plan([row("1"),row("1")],{"EvoXTV":3})
    def test_no_authority(self):
        r=plan([row("1")],{"EvoXTV":3})
        self.assertFalse(r["execution_authorized"]); self.assertFalse(r["release_authorized"])

if __name__ == "__main__":
    unittest.main()
