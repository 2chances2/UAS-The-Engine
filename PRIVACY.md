# Universal Privacy and Sanitization Policy
Version: 1.0.0 | Effective: 2026-12-15 | Status: mandatory policy; implementation and audit not yet verified.

## Scope
All project work, current/future chats and archived material when reused, agents, automations, memory, plugins, local/cloud/server files, databases, websites, APIs, GitHub (including private repositories), backups, builds and releases. Apply to ingestion, processing, persistence, logging, synchronization, exports and uploads. Do not transfer raw sensitive data to an external sanitizer.

## Data handling
- Preserve useful non-identifying technical facts: public model, chipset, OS/firmware version, capabilities, reproducible test results.
- Remove or mask serials, device/account/customer IDs, IMEI, Android ID, MAC, unique UUIDs, identifying network details, personal names/addresses/contact details, GPS, medical/financial information, usernames and identifying paths when unnecessary.
- Never commit credentials, tokens, cookies, passwords, private keys, recovery codes or real environment secrets. Use a scoped secret manager, environment variables and placeholder-only .env.example. Do not log secret values.
- Use synthetic samples and scoped random aliases. If a mapping is necessary, isolate it in approved encrypted storage with access controls; do not use reversible or low-entropy identifier hashes as public aliases.
- Inspect text, source, config, logs, filenames, screenshots, photos, video/audio, EXIF/GPS, document/PDF metadata and hidden content, archives, databases, APKs and generated artifacts. Redact visible identifiers irreversibly, remove underlying hidden text/metadata, and verify outputs. Keep original data only when necessary and authorized, with limited retention.
- Server/local/cloud files: private by default; least privilege; no public buckets, directory listing or unauthenticated sensitive endpoints; secure transport and encrypted sensitive data at rest; separate raw, sanitized and release storage; protect temporary files, caches, backups, logs and deletion/retention processes. Test access controls and prevent path traversal. Use appropriate platform-specific access controls.
- For authorized workflows genuinely requiring personal data, use only the minimum necessary, only at the approved destination; no unrelated reuse or publication. A private repository is not a secret vault.

## Mandatory privacy release gate (12 controls)
Record PASS, FAIL, HOLD or N/A with a sanitized evidence reference, artifact/revision scope and timestamp for each control. N/A requires a documented reason; untested is HOLD. A selection, policy file, automated scan alone or claimed result is not evidence of PASS.

| # | Control | Required verification |
|---|---|---|
| 01 | Sensitive information detection | Scan all applicable payloads, including filenames, hidden fields and nested artifacts; manually assess uncertain matches. |
| 02 | Secret and credential scanning | Scan staged content and release payloads; block real secrets and unsafe config. |
| 03 | Device identifier anonymization | Replace unique identifiers with scoped aliases; verify no raw values remain. |
| 04 | Image and video metadata sanitization | Strip unnecessary metadata and inspect visible frames, overlays and audio for identifying content. |
| 05 | Document and PDF metadata inspection | Check properties, hidden text, annotations, attachments, OCR layers and irreversible redaction. |
| 06 | Database privacy validation | Check schema, records, dumps, access scopes, logs and synthetic fixtures. |
| 07 | Server file permission verification | Verify ownership, least privilege, private storage and denied unauthorized access. |
| 08 | GitHub pre-commit privacy checks | Scan staged changes; use CI/required checks where available; verify bypasses cannot silently pass. |
| 09 | Pre-upload and pre-release validation | Re-scan actual outbound bytes and validate intended destination and permissions. |
| 10 | Encrypted private storage where necessary | Verify encryption, key handling, backup controls and authorized access, or document N/A. |
| 11 | Existing exposure detection | Inspect relevant history, artifacts, logs and caches; document findings without repeating sensitive values. |
| 12 | Sanitized audit logging | Record scope, outcome, evidence references and remediation without raw sensitive values. |

## Workflow and enforcement
Collect minimum -> classify -> sanitize locally or within authorized boundary -> verify -> authorize destination -> publish only sanitized payload -> record sanitized receipt.
Default to HOLD if any applicable control is FAIL/HOLD, evidence is missing, or risk is uncertain. Release only if every control is PASS or justified N/A. Run again after material changes, before each outbound transfer/release, and during periodic audits. Apply to autonomous development cycles and handoffs. Do not invent PASS or automatically mark controls complete.
Maintain separate raw restricted storage and sanitized working/release areas. Add appropriate ignore rules, secret scanning, pre-commit and CI checks, server permissions tests and artifact-specific validators as implementation tasks; this document alone does not enforce them.
If exposure is found, stop further propagation, report only sanitized evidence, rotate/revoke affected credentials, and coordinate history/cache cleanup with authorization. Do not silently rewrite history or delete originals. Document remaining risk and access limitations.

## Audit receipt (no raw identifiers)
Policy version; project alias; revision/artifact digest (not digest of sensitive identifier); UTC timestamp; control results and evidence references; destination class; authorized exception reason if applicable; final decision PASS/HOLD; remediation queue.

Initial project status: 0/12 verified. No historical audit, technical enforcement, or external-system cleanup is implied by adoption.
