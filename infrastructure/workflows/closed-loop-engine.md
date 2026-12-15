# Closed-loop engineering operating contract

This is the target control-plane design and the contract for development cycles, not a claim that eight independent agents have been deployed.

![Eight-stage closed-loop architecture](../../docs/assets/evoxtv-closed-loop.svg)

## Inputs and state

A work order has a stable ID, source revision, objective, prerequisites, scope, authority, assigned rig, status, artifact digests and evidence links. Read existing evidence before choosing work. The coordinator selects up to three eligible assignments per scheduled cycle and prevents overlapping builds.

| Stage | Responsibility | Exit evidence |
|---|---|---|
| Sense | Device and source intelligence | Fresh scoped observation or reproducible defect |
| Plan | Coordinator | Deduplicated work order, prerequisites, authority and acceptance criteria |
| Engineer | Software / hardware specialist | Actual scoped source change or qualified repair |
| Build | Production | Compilation, signing, artifact hashes, provenance |
| Verify | Independent QA | Tests, physical evidence where required, performance and compatibility |
| Distribute | Release controller | Matching version, actual uploaded assets, checksums and rollback instructions |
| Learn | Memory and feedback | Sanitized receipt, evidence record, deduplicated defect where applicable |
| Requeue | Recovery coordinator | Next eligible work or explicit terminal/blocker state |

## Feedback and governance

A failed verification returns to the appropriate repair stage. A missing dependency is recorded once, retried only when conditions change, and does not block independent work. Platform approvals and hardware protections remain mandatory. Published means actual remote assets verified, not a successful documentation commit. Source, build, installed, functional, authorized and published are independent evidence states. A source-only assignment may complete without producing an APK; state the scope.

## Current implementation boundary

- External scheduled development cycle: active, hourly, bounded; latest inspected run completed reconciliation without new source changes.
- Native Android workflow: installed DEV143 Lite/Full; local device diagnostics, catalog, evidence and Shizuku connection/request exist.
- Shared project memory: GitHub, Basic Memory and local SQLite evidence have been used; they are not one transactional distributed database.
- Separate always-running native agents, automatic full-cycle release upload and comprehensive physical regression: not qualified.

The [autonomous development policy](../../docs/autonomous-development-policy-20261215.md) and [agent rules](../../AGENTS.md) remain authoritative. The JSON companion is a stage specification, not an executable scheduler.
