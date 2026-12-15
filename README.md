<p align="center"><img src="docs/assets/evoxtv-spatial-banner.svg" alt="EvoXTV Spatial Engineering" width="1000"></p>

# EvoXTV / UAS — THE ENGINE

**An engineering operating system for Android TV.** Device intelligence, local diagnostics, governed automation, recovery, testing and versioned software production in one connected workspace.

[Command center](docs/site/index.html) · [Engine architecture](infrastructure/workflows/closed-loop-engine.md) · [Current candidate](releases/dev144/README.md) · [Published releases](https://github.com/2chances2/UAS-The-Engine/releases)

<p align="center"><img src="docs/assets/evoxtv-closed-loop.svg" alt="Eight-stage closed-loop engineering operating model; target architecture, not live telemetry" width="1000"></p>

## One engine. Eight stages.

Each work order enters a governed cycle: sense, plan, engineer, build, verify, distribute, learn and requeue. Failures return to the appropriate stage; successful work produces evidence and updates the shared memory. Independent assignments continue when another is blocked.

The diagram describes the **target operating model**. The hourly external AI development task is configured and has executed; a native, continuously operating multi-agent engine is not yet qualified. Roles in the spatial workspace are responsibilities, not proof of running agents.

[Workflow contract](infrastructure/workflows/closed-loop-engine.md) · [Machine-readable stage model](infrastructure/workflows/closed-loop-engine.json) · [Engineering rules](AGENTS.md)

## Engineering status

| Layer | Verified state |
|---|---|
| **DEV144 · 1.0.0-alpha.8** | Latest reported installed candidate; source compilation recorded. Physical stock qualification remains 0/15. |
| **Native AI** | DEV145 runtime preparation reported; JNI integration and sandbox inference not yet qualified. |
| **Native access** | Shizuku connection and permission request observed on Lite; grant unverified |
| **Offline runtime** | 80 ARM/all package archives, verified locally; execution requires compatible authorized Termux |
| **Automation** | Hourly external development task; last inspected run reconciled evidence without new implementation |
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
