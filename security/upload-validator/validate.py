#!/usr/bin/env python3
"""Validate the shape of a sanitized receipt; does not authenticate evidence."""
import json
import pathlib
import re
import sys

def evaluate(receipt):
    if not isinstance(receipt, dict) or receipt.get("policy_version") != "1.0.0":
        return "HOLD"
    rows = receipt.get("controls")
    if not isinstance(rows, list) or len(rows) != 12 or not all(isinstance(x, dict) for x in rows):
        return "HOLD"
    ids = [x.get("id") for x in rows]
    if not all(isinstance(i, str) for i in ids) or set(ids) != {f"{i:02}" for i in range(1, 13)}:
        return "HOLD"
    if not isinstance(receipt.get("artifact_sha256"), str) or not re.fullmatch(r"[a-f0-9]{64}", receipt["artifact_sha256"]):
        return "HOLD"
    if not all(isinstance(receipt.get(k), str) and receipt[k].strip() for k in ("scope", "timestamp_utc", "destination_class", "project_alias")):
        return "HOLD"
    for row in rows:
        if row.get("status") not in ("PASS", "N/A"):
            return "HOLD"
        if not isinstance(row.get("evidence"), str) or not row["evidence"].strip():
            return "HOLD"
        if row["status"] == "N/A" and (not isinstance(row.get("reason"), str) or not row["reason"].strip()):
            return "HOLD"
    return "REVIEW_REQUIRED"

if __name__ == "__main__":
    try:
        result = evaluate(json.loads(pathlib.Path(sys.argv[1]).read_text(encoding="utf-8")))
    except (OSError, IndexError, ValueError, TypeError):
        result = "HOLD"
    print(json.dumps({"receipt_validation": result, "release_authorized": False}))
    # A complete receipt still needs independent evidence/destination approval.
    sys.exit(1 if result == "HOLD" else 0)
