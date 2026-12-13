# UAS — The Engine
Universal Device Intelligence & Autonomous Recovery Factory
Evolution TV.

Private engineering repository for device intelligence, diagnostics, repeatable recovery and version-controlled development. The TCL 75Q750G is the initial reference device; the architecture is intended to expand to other devices only after model-specific qualification.

## Current checkpoint
- Latest physically executed controller: v0.8.4 (dev84), 2026-12-13, 16:04–16:05 EST.
- 69 assignments processed: 28 PASS, 40 PARTIAL, 1 HOLD, 0 FAIL/SKIP. Production acceptance remains HOLD.
- Next development: qualify TLS, Shizuku client/auto-start, actual boot receipt, and independent recovery; dev85 not yet built.
- The local orchestration is deterministic; no running cloud LLM or remote autonomous agent is claimed.

## Repository scope
Maintain project description, development progress, release history, versioned controller source where recoverable, and sanitized historical execution logs. Large engineering PDFs, photographs, complete raw hardware dumps and other bulk assets remain in the separate engineering archive. No credentials, private keys, live pairing codes, or unrelated personal records in Git.

## Resume
Read MASTER_STATE.md, CHANGELOG.md, and the release/history directories before changing code. Use actual physical logs to qualify a release; a source file alone is not device-test evidence. Preserve prior versions and verified defaults. Do not flash, unlock, force pairing, disable security, or reboot without explicit operator authorization.

Repository is private. Never change visibility or share externally without owner approval.
