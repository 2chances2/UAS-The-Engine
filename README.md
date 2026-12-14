<p align="center"><img src="docs/assets/evoxtv-banner.svg" alt="EvoXTV — Preserve the hardware. Evolve the experience." width="960"></p>

<h1 align="center">EvoXTV</h1>
<p align="center"><strong>Independent Android TV modernization, diagnostics and recovery engineering</strong><br>Developed in the United States · Designed for worldwide use</p>

<p align="center"><a href="docs/site/index.html">Project website</a> · <a href="docs/mission.md">Mission</a> · <a href="docs/hardware-compatibility.md">Devices</a> · <a href="docs/engineering-findings.md">Progress</a> · <a href="docs/manufacturer-collaboration.md">Manufacturers</a> · <a href="docs/release-channels.md">Releases</a> · <a href="CREDITS.md">Credits</a></p>

> [!IMPORTANT]
> EvoXTV is an independent experimental project. It is not an official Evolution X port, manufacturer product, or flashable custom ROM. Stable release and publication readiness are separate gates. The UAS engine remains the internal engineering subsystem.

## Our goal

Extend the useful life of Android TV and Google TV devices through supported software modernization, accessible diagnostics, reproducible recovery research and constructive collaboration with manufacturers. Preserve original media, security, calibration, accessibility and native hardware functions.

| Focus | What EvoXTV is building |
|---|---|
| Experience | Compatible launcher and user-space improvements |
| Reliability | Persistent work orders, diagnostics and verified recovery evidence |
| Compatibility | Model, board, firmware, ABI and native-function qualification |
| Sustainability | Repair and reuse before unnecessary replacement |
| Transparency | Measured progress, manufacturer response times, verified issue status and upstream credits |

## Global device intelligence

548 catalog device IDs · 441 provisional brand mappings · 107 unresolved. One scoped physical reference, not 548 supported devices.

[Device registry](devices/README.md) · [Hardware and firmware](devices/hardware.json) · [Brand workspaces](devices/branches.json) · [Device database](docs/site/devices.html).

## Hardware-first capabilities & engineering system

44 scoped capability records, organized by hardware and software dependencies. [Capability matrix](docs/hardware-capabilities.md) · [Integrated engineering system](docs/engineering-system.md) · [Resource register](infrastructure/registries/system-resources.json) · [Privacy](docs/privacy.md) · [Updates and notifications](docs/updates.md).

## Engineering progress

| Measure | Last recorded evidence |
|---|---:|
| Historical and current work orders | 150 |
| Current research batch | 3 PASS · 12 PARTIAL · 5 HOLD |
| Unique imported catalog model IDs (not supported devices) | 548 |
| Firmware metadata records | 13 |
| Selected archives independently hash verified | 3 / 5 |
| Synthetic app-compatibility test cases | 11 / 11 |

The reference device is TCL 75Q750G (North America), Android 11/API30, MT9615. Scoped tests are not full device or release qualification. Last terminal query timed out; no new physical receipt is claimed. [Consolidated findings](docs/engineering-findings.md) · [Reference hardware](docs/hardware-compatibility.md).

## Global manufacturer collaboration

**234 listed partner records** · **7 contacted organizations** · **13 outgoing messages** · **0 observed inbound replies** at the checked mailbox snapshot. No manufacturer rating, delivery claim, or first-response median is inferred.

![Annual manufacturer collaboration activity](docs/assets/collaboration-2026.svg)

[Response timeline, pending ages and source methodology](docs/manufacturer-collaboration.md) · [Searchable dashboard source](docs/site/index.html). The directory includes TV and streaming partners, regional aliases and organizations that have not been contacted. It is not exhaustive model certification.

## UAS TV Light & Full

[UAS TV Light](tools/uas-tv-light.sh) · [UAS TV Full](tools/uas-tv-full.sh) · [CLI and migration](tools/README.md) · [Update channels](updates/channels.json) · [Privacy scanner](tools/privacy-gate.py).

Professional read-only candidates; 72 historical scripts preserved. Daily discovery and weekly Monday notifications are enabled. No automatic installation or firmware changes.

## Releases and installation

| Channel | Status |
|---|---|
| [Experimental archive](https://github.com/2chances2/UAS-The-Engine/releases) | Existing Light/Full prereleases preserved |
| 0.1.0-alpha.1 | Proposed EvoXTV professional release; not yet published |
| 1.0.0 stable | HOLD |

No general installation or flash instructions are available. See [release naming and qualification](docs/release-channels.md) and [publication readiness](docs/public-release-readiness.md).

## Community & credits

We thank every upstream maintainer, developer, tester, translator, documentation author and community member. Special thanks to CleanYourTV, Tellyscope, Shizuku, Termux, Koolest, RebootNya and AOSP contributors. [Full credits](CREDITS.md) · [Third-party notices](NOTICE.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md).

The organization and navigation are inspired by [Evolution X](https://evolution-x.org/); EvoXTV has its own visual identity and is not affiliated with or endorsed by Evolution X.

<sub>Historical records are preserved in the private engineering archive. This public-facing documentation does not authorize redistribution of firmware, raw device evidence or private correspondence. [Publication checklist](docs/public-release-readiness.md).</sub>
