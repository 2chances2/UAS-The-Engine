# Validation implementation checklist — Operational Workflow & File Generation v2

Version: 2.0.0 | Scope: all owner engineering projects | Status: mandatory procedure; runtime enforcement not certified.

## Execution and evidence contract
Use the canonical project source, native controllers and existing record store. This checklist supplements, never weakens, AGENTS.md, PRIVACY.md, project-specific safety rules and release gates. Do not create a competing application, duplicate database, or repeat already accepted work without a regression reason. A checked box or a documented policy is not proof of execution.

Each item requires status (PENDING, SELECTED, PASS, PARTIAL, FAIL, HOLD, N/A), responsible role, scoped task key, dependency, priority, expected result, actual result, sanitized evidence reference, revision and UTC timestamp. N/A needs a reason. PASS requires reproducible evidence. Distinguish fixture/static tests, integration, real runtime and physical qualification. Missing required evidence means HOLD. Do not infer execution, delivery, settlement or release from intent. Keep raw evidence and identity mappings in authorized restricted storage, not Git or general memory.

## A — Intake and operational trajectory
- [ ] A01 Recover exact project, current baseline, source revision and prior checkpoint.
- [ ] A02 Identify authorized scope, affected records and responsible roles; preserve existing identifiers.
- [ ] A03 Recover existing open tasks, approvals, decisions, blockers and relevant evidence.
- [ ] A04 Record chronological events: event time/timezone or unknown, recorded time, actor role, provenance, confidence, previous/new state and linked revision.
- [ ] A05 Separate fact, reported information, inference and unknown; preserve originals and superseded revisions.
- [ ] A06 Define expected deliverables, acceptance criteria and a bounded implementation plan.

## B — Implementation and file generation
- [ ] B01 Reuse qualified native templates/controllers and dependencies; preserve design and compatibility.
- [ ] B02 Freeze canonical input revision and validate required fields, permissions, data types and arithmetic.
- [ ] B03 Generate actual files in approved private staging; preserve original files, use atomic writes and stable revisioned filenames.
- [ ] B04 Verify existence, nonzero byte size, format, openability and correct artifact identity.
- [ ] B05 Independently calculate artifact SHA-256 and byte size; record source, version, revision, format and generation time.
- [ ] B06 Inspect actual content and visual layout when applicable; test pagination, links, hidden fields, clipping and unexpected blank pages.
- [ ] B07 Compare related formats against the same frozen source revision; do not assert parity without testing.
- [ ] B08 Verify dependencies, error recovery, idempotency and regression behavior. Regeneration must not duplicate a transaction, send or destructive action.
- [ ] B09 Verify actual output path or approved destination immediately before presenting any link or dispatch.

## C — Communication and delivery
- [ ] C01 Resolve intended audience/role, channel, language and authority; minimize data.
- [ ] C02 Prepare concise message with relevant reference, status, brief description, next action and appropriate signature.
- [ ] C03 Validate recipient, attachment revision, privacy and required authorization; do not send automatically without authority.
- [ ] C04 Record actual send/delivery/acknowledgment or failure with provider evidence; a draft is not sent.
- [ ] C05 Separate communication state from work completion, file verification and transaction/settlement state.
- [ ] C06 Avoid duplicate notices; assign follow-up after an agreed deadline or explicit unknown date.

## D — Pending tasks and recovery
- [ ] D01 Record tasks with owner role, priority, creation time, due date or unknown, dependency, status, next action and evidence requirement.
- [ ] D02 Maintain open, waiting, blocked, overdue, verified and cancelled queues; identify exact blocker and recovery step.
- [ ] D03 Resume from the last verified checkpoint; use bounded retries and protect user data.
- [ ] D04 Verify backup/restore, rollback and canonical read-back where applicable; never claim synchronization from an export alone.
- [ ] D05 Close only with completion evidence; reopen when conflicting evidence arrives.
- [ ] D06 Persist sanitized change history, unresolved tasks and next checkpoint.

## E — Privacy and release
- [ ] E01 Apply the twelve mandatory controls in PRIVACY.md and the privacy-memory skill. Keep sensitive identifiers, credentials, private records, media and raw logs out of Git and general memory.
- [ ] E02 Verify actual outbound bytes and destination; inspect hidden content, metadata and nested artifacts as applicable.
- [ ] E03 Confirm scoped authorization, actual test results and remaining limitations before release.
- [ ] E04 Record PASS/FAIL/HOLD/N/A per gate and final release decision. Never promote on policy adoption alone.
- [ ] E05 Preserve audit receipt, artifact lineage and project-specific release constraints.

## Audit record (synthetic structure only)
Project alias | checkpoint | source revision | task key | owner role | status | expected result | actual result | evidence reference | UTC timestamp | next action | release decision.
Artifact manifest: artifact kind | private reference | version | byte size | SHA-256 | source revision | verification scope | supersedes.
Communication log: audience role | channel | approved revision | attachment revision | authorization | actual delivery state | evidence reference | follow-up.
No real customer/device/account values in these records when stored in Git or general memory.

## Project-specific gates
See VALIDATION_PROJECT_ADDENDUM.md. The stricter project rule always wins.
