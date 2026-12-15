import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parents[1]
def load(name, relative):
    spec = importlib.util.spec_from_file_location(name, ROOT / relative)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module
scanner = load("scanner", "secrets-scanner/scan.py")
gate = load("gate", "upload-validator/validate.py")

class PrivacyTests(unittest.TestCase):
    def test_synthetic_secret(self):
        sample = ("gh" + "p_" + "Z" * 36).encode()
        self.assertIn("github-token", scanner.inspect(sample))
    def test_safe_public_model(self):
        self.assertEqual(scanner.inspect(b"Public model: sample; OS version 11"), [])
    def test_binary_hold(self):
        self.assertIn("unsupported-artifact", scanner.inspect(bytes([0, 1, 2])))
    def test_incomplete_gate(self):
        self.assertEqual(gate.evaluate({"policy_version": "1.0.0", "controls": []}), "HOLD")
    def test_complete_receipt_still_requires_review(self):
        receipt = {"policy_version": "1.0.0", "scope": "synthetic", "project_alias": "demo",
                   "artifact_sha256": "a" * 64, "timestamp_utc": "2026-12-15T00:00:00Z",
                   "destination_class": "private",
                   "controls": [{"id": f"{i:02}", "status": "PASS", "evidence": "synthetic"} for i in range(1, 13)]}
        self.assertEqual(gate.evaluate(receipt), "REVIEW_REQUIRED")
        receipt["controls"][0]["status"] = "N/A"
        self.assertEqual(gate.evaluate(receipt), "HOLD")
