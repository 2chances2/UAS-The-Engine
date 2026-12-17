---
name: production-readiness
description: Evaluate all 50 production-readiness controls before shipping any UAS application, script, service, API, automation, or release artifact. Use at planning, candidate qualification, staging, release review and post-release validation.
version: "1.1.0"
---

# Universal production-readiness checklist (Vibe coding)

Owner directive adopted 2026-12-15. Applies to all current and future UAS repositories, engineering agents, skills, automations and release pathways. A working localhost demo is not production readiness. AI can write code; the owner and engineering team remain responsible for what ships.

Read project AGENTS.md, PRIVACY.md, the privacy-memory skill, engineering-followup policy, validation checklist and project-specific acceptance rules where present. This checklist is additive: existing stricter privacy, hardware, financial, safety, resource, cost and authorization gates remain mandatory.

## 50 required assessments

Every item must be evaluated for the exact candidate and intended deployment scope. The unchecked boxes are a reusable template, not project results.

### Security and data protection (01–20)

- [ ] **01 Authentication:** Verify legitimate login/identity flows, failure cases and recovery where applicable.
- [ ] **02 Authorization:** Deny unauthorized operations server-side or at the trusted local boundary; test negative cases.
- [ ] **03 Role-based access control:** Define least-privilege roles and test cross-role and cross-tenant denial.
- [ ] **04 API security:** Validate endpoint authentication, permissions, transport, request bounds and abuse resistance.
- [ ] **05 Input validation:** Validate types, lengths, ranges, paths and untrusted data at trusted boundaries.
- [ ] **06 SQL injection protection:** Use parameterized queries or safe ORM bindings; test injection rejection.
- [ ] **07 XSS protection:** Encode outputs by context, sanitize allowed HTML and verify script injection defenses.
- [ ] **08 CSRF protection:** Verify applicable request tokens, origin checks and cookie protections.
- [ ] **09 CORS configuration:** Restrict allowed origins, methods, headers and credential use; CORS is not authorization.
- [ ] **10 Rate limiting:** Enforce appropriate request, login, resource and abuse limits.
- [ ] **11 Secret management:** Keep credentials outside source, artifacts and logs; scope, rotate and revoke as needed.
- [ ] **12 Environment variables:** Validate configuration, separate environments, and use placeholder-only examples.
- [ ] **13 Database permissions:** Test least privilege, isolation, migration rights and denied unauthorized access.
- [ ] **14 Data encryption:** Verify required transport/at-rest encryption and recoverable, protected key management.
- [ ] **15 Session management:** Test expiry, rotation, revocation, logout and secure token/cookie handling.
- [ ] **16 Password hashing:** Where passwords are stored, verify salted, appropriate password hashing and migration.
- [ ] **17 Dependency scanning:** Inventory dependencies, pin trusted versions, assess vulnerabilities and licenses.
- [ ] **18 Payment verification:** Verify settlement with the trusted provider, amounts, currency and idempotency; never trust UI labels alone.
- [ ] **19 Webhook security:** Verify signatures, freshness, replay protection and idempotent processing.
- [ ] **20 Error handling:** Fail safely, provide actionable sanitized errors, and preserve recoverable state.

### Experience, compatibility and performance (21–33)

- [ ] **21 Mobile responsiveness:** Test applicable screen sizes, input modes, orientation and usable layouts.
- [ ] **22 Cross-browser compatibility:** Test supported browser/OS combinations and relevant native platform equivalents.
- [ ] **23 Loading states:** Show real progress or bounded waiting; avoid false success and duplicate operations.
- [ ] **24 Empty states:** Handle missing/empty data without inventing records or misleading actions.
- [ ] **25 Form validation:** Provide accessible feedback and enforce validation at the trusted boundary.
- [ ] **26 Accessibility:** Test keyboard/remote focus, labels, contrast and applicable assistive technologies.
- [ ] **27 Code optimization:** Measure CPU, memory, latency and resource use under representative conditions.
- [ ] **28 Image optimization:** Validate image dimensions, format, size, quality and metadata privacy.
- [ ] **29 Lazy loading:** Defer noncritical work where useful; verify correctness and responsiveness.
- [ ] **30 Caching:** Verify invalidation, freshness, isolation and safe handling of sensitive content.
- [ ] **31 Database indexing:** Inspect representative query plans and verify index tradeoffs.
- [ ] **32 Pagination:** Bound large result sets, preserve stable ordering and test page boundaries.
- [ ] **33 SEO optimization:** Verify applicable public indexing, metadata and canonical URLs; keep private surfaces nonpublic.

### Verification and operations (34–42)

- [ ] **34 Unit testing:** Execute relevant unit tests against exact candidate source.
- [ ] **35 Integration testing:** Exercise real supported component and service interfaces.
- [ ] **36 End-to-end testing:** Verify representative workflows on eligible targets; distinguish fixtures from real execution.
- [ ] **37 Load testing:** Measure representative concurrency and capacity with authorized, bounded tests.
- [ ] **38 Security testing:** Test negative access, injection and relevant threat cases in authorized environments.
- [ ] **39 Database backups:** Verify backup integrity and restoration; cover relevant local state when applicable.
- [ ] **40 Error logging:** Verify sanitized logs, useful error classification and controlled retention.
- [ ] **41 Uptime monitoring:** Qualify applicable health checks, freshness and alerting without fake telemetry.
- [ ] **42 Performance monitoring:** Verify measured resource/latency signals and regression detection.

### Governance, deployment and recovery (43–50)

- [ ] **43 Privacy policy:** Verify accurate data practices, retention, disclosures and existing 12 privacy controls.
- [ ] **44 Terms of service:** Review applicable terms, licenses and obligations before publication.
- [ ] **45 Account deletion:** Test authorized deletion/retention workflows where accounts or personal records exist.
- [ ] **46 HTTPS configuration:** Verify applicable TLS certificates, secure endpoints and transport policy.
- [ ] **47 CI/CD pipeline:** Verify build, tests, integrity, approvals and release gates; distinguish local safeguards from server enforcement.
- [ ] **48 Staging environment:** Qualify a separated, representative staging scope without exposing production data.
- [ ] **49 Rollback strategy:** Verify compatible rollback, preserved backups and authorization before execution.
- [ ] **50 Disaster recovery:** Rehearse recovery from representative failures, document dependencies and verify restoration.

## Evidence and applicability

Use PASS, PARTIAL, FAIL, HOLD or N/A per item. PASS requires actual reproducible evidence tied to the candidate revision, artifact SHA-256, target, test scope and UTC observation time. PARTIAL, FAIL and HOLD are specific qualification blockers; missing or stale evidence leaves qualification pending. Neither permits production approval. N/A requires a specific architecture/scope reason; unknown is not N/A. Do not require web-only features in an offline CLI, nor skip equivalent local controls that apply. Never invent metrics, tests, privacy compliance or production acceptance. Keep sanitized references, not raw sensitive payloads.

## Evidence-driven qualification — owner-approved rule v1.1.0 (2026-12-17)

**No blanket Production HOLD.** Qualification is candidate-specific and evidence-driven. At each authorized bounded cycle, automatically reassess the exact candidate and advance its readiness label as soon as every applicable gate is verified, without waiting for an arbitrary date or repeating unchanged work. This does not authorize release or deployment.

| Readiness label | Evidence-based condition |
|---|---|
| DEVELOPMENT | No exact candidate identity, artifact or target scope available. |
| QUALIFICATION_PENDING | Exact candidate exists; required assessments, evidence, freshness checks or applicability rationale are missing or stale. |
| QUALIFICATION_BLOCKED | A specific applicable assessment is FAIL, PARTIAL or HOLD; identify its blocker and next action. |
| QUALIFIED | All 50 production and 12 independent privacy assessments plus every applicable project/native/recovery gate pass, or have independently justified N/A where policy allows it. Exact candidate identity, artifact digest, target and evidence scope agree; evidence is current and independently verified. |
| APPROVED | QUALIFIED plus the separate, applicable recorded production approval and verified deployment authority. |
| RELEASED | APPROVED plus actual authorized publication/deployment and verification on the intended target. |

Canonical required controls remain 50 + 12, with their stable IDs and independent statuses; supplemental legacy checks and project-specific requirements remain additive (including all 15 EvoXTV stock gates). Do not mark any applicable native gate N/A to avoid physical qualification. A score or number of passing fixture tests is not equivalent to full qualification. Do not count the eight common portfolio evidence dimensions as the 62-control ledger. Missing candidate manifests, duplicate control IDs, missing controls, stale or conflicting evidence, unverified N/A or unresolved blockers prevent qualification. PASS and justified N/A require evidence and independent review tied to this exact candidate and target. Regress or reopen readiness when evidence changes, becomes stale or is invalidated.

Legacy machine-readable `release: HOLD` remains a compatibility value for nonapproved candidates; it is not a permanent policy lock or a directive to stop eligible development. In user-facing reports show the readiness label and the specific missing evidence or failed gate; only use HOLD for an actual unresolved gate or authority restriction. Keep the latest working version distinct from development and production qualification; never promote merely because a version number increased. Approval and actual deployment remain separate; automatic label advancement to QUALIFIED has no side effects. No self-approval, automatic merge bypass, production authorization, changes to permissions, new schedules, spending, destructive operations or deployment. Existing stricter project controls prevail. This amendment is owner-directed governance, not runtime enforcement or an expansion of L6, worker or native authority.

The [advisory reference evaluator and synthetic tests](https://github.com/2chances2/UAS-The-Engine/tree/main/skills/production-readiness) validate the readiness projection on independently verified inputs. Run `python3 -m unittest discover -s skills/production-readiness -p 'test_qualify.py'`. The host must supply the independently verified, exact current candidate scope, canonical project/native inventory, evidence and review/freshness decisions; the evaluator cannot verify external evidence, approve or deploy. It always returns execution and release authority false. No scope or evidence from the UI alone can qualify a candidate.

For shared reference, read the canonical [production readiness skill](https://github.com/2chances2/UAS-The-Engine/blob/main/skills/production-readiness/SKILL.md) plus [privacy policy](https://github.com/2chances2/UAS-The-Engine/blob/main/PRIVACY.md); where a repository-local privacy file is unavailable, this reference does not reconstruct missing private source-policy evidence or grant permission to migrate/export raw material. All restricted enrollment constraints remain binding.

## Execution and release contract

At cycle start, load this skill and map all 50 items to the existing project queue; reuse verified evidence only when its scope remains valid. Prioritize security, privacy, financial correctness and recovery; select only bounded eligible tasks under project limits. Reassess affected controls after material changes. Before shipping, all applicable controls must be PASS and all other items justified N/A, plus independent privacy, release and project-specific gates and required owner approval. R0–R7 and Vibe planning remain advisory. Automatic evidence-driven readiness advancement to QUALIFIED is required when every applicable gate verifies; no automatic production approval, deployment, cost, restart, permission bypass, history rewrite or disclosure. Local checks are not mandatory remote branch protection. A documentation commit is not runtime activation or qualification.

Record a sanitized 50-item decision ledger with item ID, status, evidence reference, candidate scope, timestamp, blocker or N/A rationale and next action. Include counts with denominators, retain original IDs and blockers, link evidence in the seven-section engineering follow-up, and place the Vibe panel last. Synchronize approved GitHub, Basic Memory, local records and portfolio evidence without duplicating work. New repositories must inherit this skill and its AGENTS.md reference; preserve existing policies and verify actual adoption.

**Release principle:** Your app is not production-ready just because it works on localhost. AI can write your code. You are still responsible for what you ship.
