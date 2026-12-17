<p align="center"><img src="docs/assets/evoxtv-spatial-banner.svg" alt="EvoXTV Spatial Engineering" width="1000"></p>

# EvoXTV / UAS — THE ENGINE

**An engineering operating system for Android TV.** Device intelligence, local diagnostics, governed automation, recovery, testing and versioned software production in one connected workspace.

[Command center](docs/site/index.html) · [Engine architecture](infrastructure/workflows/closed-loop-engine.md) · [Current candidate manifest](releases/dev145/VERSION-alpha10.json) · [Published releases](https://github.com/2chances2/UAS-The-Engine/releases)

<p align="center"><img src="docs/assets/evoxtv-closed-loop.svg" alt="Eight-stage closed-loop engineering operating model; target architecture, not live telemetry" width="1000"></p>

<!-- uas-page-refresh:start -->
## Current repository status — 2026-12-17

**Project checkpoint:** DEV145 · **1.0.0-alpha.10** separate signed candidate (historical scoped receipt; physical acceptance pending). The [Alpha.9 proposed manifest](releases/dev145/VERSION.json) remains the older portfolio scoring reference. DEV144 / Alpha.8 remains the last reported installed baseline in the retained evidence; no newer installation inferred. DEV136 / Alpha.1 is the last confirmed historical published release.

- **Recorded readiness:** QUALIFICATION_BLOCKED — signed Lite candidate verification and overlay rejection receipts do not qualify Full, stock upgrade, installed signer comparison, native inference or physical acceptance.
- **Stock qualification:** 0/15 physical gates; [canonical registry](infrastructure/workflows/stock-tv-qualification.json).
- **CI:** SHA-256 checkout repaired and exact revision verified in [run 50059816972](https://github.com/2chances2/UAS-The-Engine/actions/runs/50059816972). 35/35 unit tests passed; full tracked privacy precheck failed (4 email-review matches, 40 unsupported artifacts). Findings require independent review; no privacy bypass.
- **Evidence:** [Alpha.10 manifest](releases/dev145/VERSION-alpha10.json) · [Lite verification](docs/dev145-alpha10-lite-verification-2229.md) · [Physical overlay checkpoint](docs/dev145-pink-glass-physical-checkpoint.md).

Production rule: [v1.1.0 evidence-based qualification](skills/production-readiness/SKILL.md) · [Engineering rules](AGENTS.md) · [Supreme portfolio evidence](https://github.com/2chances2/UAS-Monitor-Status/blob/5a0739cc9efd7dcb644f2db3e5291994cb0c99e4/snapshot.json). All 50 production controls, 12 independent privacy controls and applicable native/recovery gates remain mandatory. Qualification is separate from release approval. This page is a recorded engineering checkpoint, not live telemetry or proof of deployment.
<!-- uas-page-refresh:end -->

## One engine. Eight stages.

Each work order enters a governed cycle: sense, plan, engineer, build, verify, distribute, learn and requeue. Failures return to the appropriate stage; successful work produces evidence and updates the shared memory. Independent assignments continue when another is blocked.

The diagram describes the **target operating model**. Historical receipts record execution of the former hourly external AI task; no current schedule state is asserted here; a native, continuously operating multi-agent engine is not yet qualified. Roles in the spatial workspace are responsibilities, not proof of running agents.

[Workflow contract](infrastructure/workflows/closed-loop-engine.md) · [Machine-readable stage model](infrastructure/workflows/closed-loop-engine.json) · [Engineering rules](AGENTS.md)

## Historical engineering status — DEV144 intake

| Layer | Verified state |
|---|---|
| **DEV144 · 1.0.0-alpha.8** | Latest reported installed candidate; source compilation recorded. Physical stock qualification remains 0/15. |
| **Native AI** | DEV145 runtime preparation reported; JNI integration and sandbox inference not yet qualified. |
| **Native access** | Shizuku connection and permission request observed on Lite; grant unverified |
| **Offline runtime** | 80 ARM/all package archives, verified locally; execution requires compatible authorized Termux |
| **Automation** | Historical external development task receipt; current schedule state not asserted |
| **Distribution** | Actual DEV143 source archived; signed APK release asset publication pending |
| **Published baseline** | DEV136 / alpha.1, last confirmed release |

[DEV143 source and checksums](releases/dev143/README.md) · [Source inventory](releases/dev143/source-inventory.json) · [Release publisher](releases/dev143/publish-dev143.sh)

## Explore the system

| Workspace | Purpose |
|---|---|
| [Device intelligence](docs/site/devices.html) | Hardware, capabilities and compatibility |
| [Engineering memory](infrastructure/knowledge/UAS%20Engineering.canvas) | Connected records, work orders and evidence |
| [Tools and integrations](docs/registry/integrations.json) | Qualified tools, dependencies and adapters |
| [Security engineering](docs/registry/security-engineering-backlog.json) | Tracked qualification candidates |
| [Production and release](releases/) | Source, signed builds, receipts and rollback |
| [Operating procedures](infrastructure/workflows/lifecycle.md) | Acceptance, recovery and release gates |

## Start from a verified build

[Published DEV136](https://github.com/2chances2/UAS-The-Engine/releases/tag/v1.0.0-alpha.1) is the historical distribution. [DEV143 local installer](releases/dev143/install.sh) requires the matching signed APK and checksum manifest; do not substitute an older release for the current build.

## History and stewardship

[Detailed historical overview](docs/archive/readme-dev143-20261215.md) · [Changelog](CHANGELOG.md) · [Repository atlas](docs/site/repository-atlas.html) · [Credits](CREDITS.md) · [License notices](NOTICE.md) · [Security](SECURITY.md) · [Privacy](docs/privacy.md)

Experimental private prerelease. No stable certification or custom ROM claim. Physical operations require authorized device access; website snapshots are not live telemetry. Firmware, credentials and recovery material remain protected.
