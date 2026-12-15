<p align="center"><a href="docs/site/index.html"><img src="docs/assets/evoxtv-spatial-banner.svg" alt="EvoXTV spatial engineering" width="1200"></a></p>

# EvoXTV · Spatial Engineering

**Independent Android TV modernization, diagnostics and recovery engineering.** Unified 3D memory, device intelligence, tools and production control.

[Spatial command center](docs/site/index.html) · [Published alpha.14](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.14) · [Device database](docs/site/devices.html) · [Changelog](CHANGELOG.md) · [Engineering system](docs/engineering-system.md)

> Experimental private prerelease. Not a custom ROM. No stable device certification. Live TV operations require the Android app; website renders repository snapshots.

## Current engineering build · DEV143 / 1.0.0-alpha.7

**Both signed editions are installed on the physical TV.** [Actual source snapshot](releases/dev143/source/dev143-evoxtv-v1.0.0-alpha.7-source.tar.gz) · [DEV143 release inventory and qualification](releases/dev143/README.md) · [Checksums](releases/dev143/SHA256SUMS).

| Distribution | Current state |
|---|---|
| DEV143 source (41 files) | Archived in this repository |
| DEV143 Full and Lite APKs (~207 MiB each) | Built, signed, physically installed; release asset upload pending |
| ARM runtime (80 package archives) | Verified locally; included in both DEV143 APKs; standalone release upload pending |
| GitHub Releases | DEV136 / alpha.1 is the last publication established by current evidence |

Native Shizuku connection and request dialog verified on Lite. Grant and full native regression remain unverified. Source/build/release/physical states are tracked separately.

## Historical published prerelease · DEV136 / 1.0.0-alpha.1

**[Published major prerelease](https://github.com/2chances2/UAS-The-Engine/releases/tag/v1.0.0-alpha.1)** · Full spatial shell and Lite native monitor · Embedded SQLite catalog (548 IDs, 236 brands) · Verified terminal installation and both 5-step workflows · Local monitor and SQLite evidence.

![Actual Lite operations workflow](docs/assets/screenshots/1.0.0-alpha.1/dev136-evoxtv-v1.0.0-alpha.1-lite-workflow.png)

[Install script](install.sh) · [Current shell engine](tools/evoxtv.sh) · [Build catalog](tools/build-catalog.py) · [Qualification](releases/dev136/README.md) · [Release verification](https://github.com/2chances2/UAS-The-Engine/actions/runs/49504744509)

```bash
bash install.sh --device SERIAL --lite --local ./distribution
# or after gh auth login:
bash install.sh --device SERIAL --full --github
```

Native workflow is self-contained; external compiler/media tools remain in Termux. No embedded LLM, complete device control, or stable certification.

## DEV135 · Offline engineering

**[EvoXTV alpha.15 — published private prerelease](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.15)** · Both editions installed on ARM32 · Native scan, Full APK hash and SQLite restart verified · 80 local dependencies installed · FFmpeg, scrcpy, Go and Rust workloads passed.

[Offline shell engine](tools/evoxtv-offline.sh) · [ARM package lock](tools/local-runtime/dev135-arm-packages.json) · [Local MCP adapter](infrastructure/mcp/dev135-server.py) · [Release evidence](releases/dev135/README.md) · [Production verification](https://github.com/2chances2/UAS-The-Engine/actions/runs/49501366174)

Raw historical backup and local dependency binaries stay private on the reference device. Stable and authenticated updates are not qualified.

## DEV134 · Alpha.14

![Actual physical TV spatial startup](docs/assets/screenshots/alpha.14/dev134-evoxtv-v0.1.0-alpha.14-spatial.png)

![Actual live device control](docs/assets/screenshots/alpha.14/dev134-evoxtv-v0.1.0-alpha.14-live-control.png)

[Full APK](releases/dev134/distribution/dev134-evoxtv-v0.1.0-alpha.14-full-universal.apk) · [Light APK](releases/dev134/distribution/dev134-evoxtv-v0.1.0-alpha.14-light-universal.apk) · [Complete source](releases/dev134/distribution/dev134-evoxtv-v0.1.0-alpha.14-source.tar.gz) · [Checksums](releases/dev134/distribution/SHA256SUMS) · [Qualification](releases/dev134/README.md)

3D startup and live device cards verified on the TCL ARM32 reference. Both editions installed. Android Keystore credential vault and saved-token updater implemented; persistence and authenticated installation remain untested.

## DEV132 / DEV133 · Resource hub and local engine

[Alpha.13 distribution](releases/dev132/) · [Local tools](tools/local-runtime/) · [Historical physical evidence](CHANGELOG.md)

## DEV131 · 3D and installation center

[Release](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.12) · [Distribution](releases/dev131/) · Direct 3D view, verified APK staging, user-authorized installation. Physical staging and permission gate passed; private update and final installer approval unqualified.

## DEV130 · Alpha.11

[Release](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.11) · [Distribution](releases/dev130/) · DEV128 visual foundation, live scanner and browser integration. Publication verified separately through GitHub Actions.

## DEV129 · Device intelligence

**[Alpha.10 — published private prerelease](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.10)** — Live device scans, package-aware recommendations, collapsible icon navigation and real GitHub release checks. Both editions installed on the ARM32 reference. Private GitHub authentication and full notification delivery remain unqualified.

[Light APK](releases/dev129/distribution/dev129-uas-tv-light-universal-alpha10.apk) · [Full APK](releases/dev129/distribution/dev129-uas-tv-full-universal-alpha10.apk) · [Complete source](releases/dev129/distribution/dev129-source-alpha10.tar.gz) · [Checksums](releases/dev129/distribution/SHA256SUMS) · [Qualification](releases/dev129/README.md) · [Registry strategy](docs/registry/package-strategy.md)

## DEV128 · Android distribution

**[Version 0.1.0-alpha.9 — published private prerelease](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.9)** · Universal DEX-only APKs · ARM32 reference physically installed · ARM64 physical test pending.

[Light APK](releases/dev128/distribution/dev128-uas-tv-light-universal-alpha9.apk) · [Full APK](releases/dev128/distribution/dev128-uas-tv-full-universal-alpha9.apk) · [Complete source archive](releases/dev128/distribution/dev128-source-alpha9.tar.gz) · [Checksums](releases/dev128/distribution/SHA256SUMS) · [Release notes](releases/dev128/README.md)

[Canonical Android source](apps/android/) · [Repository atlas](docs/site/repository-atlas.html) · [Folder ownership](docs/repository-map.md) · [Mandatory agent rules](AGENTS.md)

## Command center workspaces

**Overview · Work orders · Memory map · Hardware · Tools & MCP · Agents & humans · Production & logistics · Evidence & release.**

[Design system](infrastructure/visualization/dev127-design-system.json) · [Human and AI workforce](infrastructure/workflows/dev127-workforce.md) · [Previous Mission Control](docs/site/mission-control.html)

The new control center provides status charts, individual queue filters, a review-only plan builder, named 2D/3D memory nodes, color-coded capability states and rig readiness. GitHub renders this README and its SVG banner; the interactive HTML requires a browser or the Android app.

## A connected engineering system

```mermaid
flowchart LR
  TV[Android TV / hardware] --> D[Scoped device adapters]
  D --> M[UAS engineering memory]
  G[GitHub / canonical records] --> M
  M --> P[Bounded work-order planner]
  P --> R[Qualified test rigs]
  R --> Q[QA / privacy]
  Q --> M
  Q --> H[Reviewed GitHub changes]
  M --> V[Mission Control / knowledge graph]
  P --> X[HOLD / preserve]
```

| Explore | Evidence and implementation |
|---|---|
| Hardware intelligence | [Device registry](devices/registry.json) · [Hardware and firmware](devices/hardware.json) · [Capabilities](devices/capabilities.json) · [Brand workspaces](devices/branches.json) |
| Connected memory | [Knowledge canvas](infrastructure/knowledge/UAS%20Engineering.canvas) · [Resource registry](infrastructure/registries/system-resources.json) · [Rig registry](infrastructure/rigs/registry.json) |
| Workflows | [Engineering lifecycle](infrastructure/workflows/lifecycle.md) · [CLI](tools/README.md) · [Progress and evidence](docs/engineering-findings.md) |
| Applications | [Light CLI](tools/uas-tv-light.sh) · [Full CLI](tools/uas-tv-full.sh) · [DEV126 MCP adapter](infrastructure/mcp/dev126-server.py) |
| Collaboration | [Manufacturer timeline](docs/manufacturer-collaboration.md) · [Updates](docs/updates.md) |

## Qualification is evidence, not a percentage of marketing

The canonical registry snapshot records **548 catalog IDs**, 441 provisional brand mappings, 107 unresolved, 44 scoped capability records and 1 scoped physical reference. The parent queue is 60/130 evaluated (21 PASS, 37 PARTIAL, 2 HOLD, 70 QUEUED). The separate DEV124 overlay is 3 PASS / 12 PARTIAL / 5 HOLD; do not add it to parent counts without reconciliation.

DEV126 local engineering receipt: alpha.7 Light and Full installed; Full app paired with the local MCP engine, live hardware and cached GitHub project status read through the application, and Three.js memory graph rendered on the physical TCL. Direct authenticated GitHub transport, full physical remote and regression qualification remain incomplete. [Scoped qualification](releases/dev126/qualification.md).

## Releases & stewardship

[Experimental archive](https://github.com/2chances2/UAS-The-Engine/releases) · [Release channels](docs/release-channels.md) · [Publication readiness](docs/public-release-readiness.md) · [Privacy](docs/privacy.md) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Credits](CREDITS.md) · [Third-party notices](NOTICE.md)

Stable 1.0.0 has not yet been qualified. No automatic firmware changes, no general flash instructions, no raw private device logs or correspondence in public exports. All upstream maintainers and contributors retain attribution.

<sub>Mission Control uses a pinned repository snapshot; its visualizations are not live telemetry unless explicitly marked. Existing historical documentation remains in the Git history and project archive.</sub>
