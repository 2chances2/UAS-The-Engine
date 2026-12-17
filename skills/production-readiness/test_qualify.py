import unittest
from copy import deepcopy
from qualify import evaluate, CANONICAL, PRODUCTION, PRIVACY

NOW = "2026-12-17T12:00:00Z"
CANDIDATE = {"revision":"synthetic-revision","artifact_sha256":"a"*64,"target":"synthetic-target"}
NATIVE = tuple(f"STOCK-{i:02}" for i in range(1,16))

def record(ident):
    return {**CANDIDATE, "id":ident, "status":"PASS", "independently_verified":True,
            "evidence_ref":"synthetic-fixture", "observed_at":"2026-12-16T00:00:00Z",
            "valid_until":"2026-12-18T00:00:00Z"}

class QualificationTests(unittest.TestCase):
    def setUp(self): self.rows = [record(x) for x in CANONICAL + NATIVE]
    def eval(self, rows=None, c=None, native=NATIVE, now=NOW, verified=True):
        return evaluate(CANDIDATE if c is None else c, self.rows if rows is None else rows,
                        native, now, scope_verified=verified)
    def test_control_counts(self):
        self.assertEqual((len(PRODUCTION),len(PRIVACY),len(set(CANONICAL))), (50,12,62))
    def test_complete_qualifies_but_no_authority(self):
        r=self.eval(); self.assertEqual(r["readiness"],"QUALIFIED")
        self.assertTrue(r["qualified"]); self.assertFalse(r["release_authorized"])
        self.assertFalse(r["execution_authorized"])
    def test_no_exact_identity(self): self.assertEqual(self.eval(c={})["readiness"],"DEVELOPMENT")
    def test_invalid_artifact(self): self.assertFalse(self.eval(c={**CANDIDATE,"artifact_sha256":"x"})["qualified"])
    def test_pending_production(self): self.assertEqual(self.eval(self.rows[1:])["readiness"],"QUALIFICATION_PENDING")
    def test_missing_privacy(self): self.assertFalse(self.eval([r for r in self.rows if r["id"]!="PRIV-01"])["qualified"])
    def test_missing_native(self): self.assertFalse(self.eval(self.rows[:-1])["qualified"])
    def test_all_blockers(self):
        for state in ("PARTIAL","FAIL","HOLD"):
            with self.subTest(state=state):
                rows=deepcopy(self.rows); rows[0]["status"]=state
                self.assertEqual(self.eval(rows)["readiness"],"QUALIFICATION_BLOCKED")
    def test_duplicate(self): self.assertFalse(self.eval(self.rows+[self.rows[0]])["qualified"])
    def test_unexpected(self): self.assertFalse(self.eval(self.rows+[record("FAKE-01")])["qualified"])
    def test_unsigned(self):
        self.rows[0]["independently_verified"]=False; self.assertFalse(self.eval()["qualified"])
    def test_missing_evidence(self):
        self.rows[0]["evidence_ref"]=""; self.assertFalse(self.eval()["qualified"])
    def test_na_without_permission(self):
        self.rows[0]["status"]="N/A"; self.rows[0]["rationale"]="not applicable"
        self.assertFalse(self.eval()["qualified"])
    def test_na_with_permission_and_reason(self):
        self.rows[0].update(status="N/A",na_allowed=True,rationale="independently verified synthetic scope")
        self.assertTrue(self.eval()["qualified"])
    def test_na_missing_rationale(self):
        self.rows[0].update(status="N/A",na_allowed=True); self.assertFalse(self.eval()["qualified"])
    def test_native_na_not_allowed(self):
        self.rows[-1].update(status="N/A",rationale="not run"); self.assertFalse(self.eval()["qualified"])
    def test_stale(self):
        self.rows[0]["valid_until"]="2026-12-16T01:00:00Z"; self.assertFalse(self.eval()["qualified"])
    def test_future(self):
        self.rows[0]["observed_at"]="2026-12-18T01:00:00Z"; self.assertFalse(self.eval()["qualified"])
    def test_naive_timestamp(self):
        self.rows[0]["observed_at"]="2026-12-16T00:00:00"; self.assertFalse(self.eval()["qualified"])
    def test_target_mismatch(self):
        self.rows[0]["target"]="different"; self.assertFalse(self.eval()["qualified"])
    def test_revision_mismatch(self):
        self.rows[0]["revision"]="different"; self.assertFalse(self.eval()["qualified"])
    def test_digest_mismatch(self):
        self.rows[0]["artifact_sha256"]="b"*64; self.assertFalse(self.eval()["qualified"])
    def test_scope_unverified(self): self.assertFalse(self.eval(verified=False)["qualified"])
    def test_missing_scope_inventory(self): self.assertFalse(self.eval(native=None)["qualified"])
    def test_duplicate_scope_id(self): self.assertFalse(self.eval(native=NATIVE+NATIVE)["qualified"])
    def test_requalification_after_evidence(self):
        rows=deepcopy(self.rows); rows[0]["status"]="HOLD"
        self.assertFalse(self.eval(rows)["qualified"]); self.assertTrue(self.eval()["qualified"])
    def test_reopening_after_evidence_invalidated(self):
        self.assertTrue(self.eval()["qualified"]); self.rows[0]["status"]="FAIL"
        self.assertFalse(self.eval()["qualified"])
    def test_portfolio_aggregate_not_62_ledger(self):
        self.assertFalse(self.eval([record(f"G{i}") for i in range(1,9)])["qualified"])
    def test_invalid_status(self):
        self.rows[0]["status"]={}; self.assertFalse(self.eval()["qualified"])
    def test_bad_timestamp(self): self.assertFalse(self.eval(now="invalid")["qualified"])

if __name__ == "__main__": unittest.main()
