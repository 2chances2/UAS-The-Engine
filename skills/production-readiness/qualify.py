"""Advisory readiness projection; no I/O, dispatch, release or approval authority.

The host must verify the evidence, reviewer identity, freshness policy, candidate
scope, and canonical project-specific gate inventory outside this function.
Never use user selections or this projection as independent acceptance evidence.
"""
from datetime import datetime
import re

PRODUCTION = tuple(f"PROD-{i:02}" for i in range(1, 51))
PRIVACY = tuple(f"PRIV-{i:02}" for i in range(1, 13))
CANONICAL = PRODUCTION + PRIVACY
CLOSED = {"PASS", "N/A"}
BLOCKING = {"PARTIAL", "FAIL", "HOLD"}
ALLOWED = CLOSED | BLOCKING | {"PENDING", "UNKNOWN"}
HEX = re.compile(r"^[0-9a-f]{64}$")


def timestamp(value):
    if not isinstance(value, str):
        raise ValueError("timestamp required")
    date = datetime.fromisoformat(value.replace("Z", "+00:00"))
    if date.tzinfo is None:
        raise ValueError("timezone required")
    return date


def evaluate(candidate, assessments, native_ids, now, *, scope_verified=False):
    """Project verified records into a qualification label; never authorize release.

    native_ids MUST be retrieved from the independent canonical project policy;
    scope_verified is a trusted host assertion, not permission or self-approval.
    A signed/authorized external evidence verifier must provide the input ledger.
    """
    pending, blockers = [], []
    result = {"readiness": "DEVELOPMENT", "execution_authorized": False,
              "release_authorized": False, "qualified": False,
              "missing": pending, "blockers": blockers}
    keys = ("revision", "artifact_sha256", "target")
    if not isinstance(candidate, dict) or not all(
            isinstance(candidate.get(k), str) and candidate[k].strip() for k in keys
    ) or not HEX.fullmatch(candidate["artifact_sha256"]):
        pending.append("exact candidate identity, artifact digest or target missing")
        return result
    result["readiness"] = "QUALIFICATION_PENDING"
    try:
        now = timestamp(now)
    except (TypeError, ValueError):
        pending.append("trusted observation time missing")
        return result
    if scope_verified is not True or not isinstance(native_ids, (list, tuple)) or any(
        not isinstance(x, str) or not x.strip() or x in CANONICAL for x in native_ids
    ) or len(native_ids) != len(set(native_ids)):
        pending.append("canonical project scope and native gate inventory unverified")
        return result
    required = CANONICAL + tuple(native_ids)
    if not isinstance(assessments, (list, tuple)):
        pending.append("canonical assessment ledger missing")
        return result
    by_id = {}
    for row in assessments:
        if not isinstance(row, dict) or not isinstance(row.get("id"), str):
            pending.append("invalid assessment row")
            continue
        ident = row["id"]
        if ident in by_id or ident not in required:
            pending.append("duplicate or unexpected assessment ID")
            continue
        by_id[ident] = row
    for ident in required:
        row = by_id.get(ident)
        if row is None:
            pending.append(f"{ident}: missing")
            continue
        state = row.get("status")
        if not isinstance(state, str) or state not in ALLOWED:
            pending.append(f"{ident}: invalid status")
            continue
        if state in BLOCKING:
            blockers.append(f"{ident}: {state}")
            continue
        if state not in CLOSED:
            pending.append(f"{ident}: {state}")
            continue
        if any(row.get(k) != candidate[k] for k in keys):
            pending.append(f"{ident}: candidate scope mismatch")
            continue
        try:
            observed = timestamp(row.get("observed_at"))
            expiry = timestamp(row.get("valid_until"))
        except (TypeError, ValueError):
            pending.append(f"{ident}: invalid evidence freshness")
            continue
        if not observed <= now <= expiry:
            pending.append(f"{ident}: stale or future evidence")
            continue
        if row.get("independently_verified") is not True or not isinstance(
            row.get("evidence_ref"), str
        ) or not row["evidence_ref"].strip():
            pending.append(f"{ident}: independent evidence missing")
            continue
        if state == "N/A" and (
            row.get("na_allowed") is not True or not isinstance(row.get("rationale"), str)
            or not row["rationale"].strip()
        ):
            pending.append(f"{ident}: N/A not independently justified")
    if blockers:
        result["readiness"] = "QUALIFICATION_BLOCKED"
    elif not pending:
        result["readiness"] = "QUALIFIED"
        result["qualified"] = True
    return result
