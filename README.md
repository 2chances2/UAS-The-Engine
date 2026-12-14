<p align="center"><img src="docs/uas-evolution-tv-banner.svg" alt="UAS — THE ENGINE | Evolution TV" width="960"></p>

<h1 align="center">UAS — THE ENGINE</h1>
<p align="center"><strong>Universal Device Intelligence &amp; Autonomous Recovery Factory</strong><br>Modular Android TV modernization, recovery engineering, diagnostics and automation.<br>Preserve the hardware. Evolve the experience.</p>

<p align="center">
  🔵 DEV123 research checkpoint · DEV120 prereleases · 🧪 Experimental · 🔒 Private engineering repository · 🌱 Repair &amp; reuse
</p>

<p align="center">
  <a href="#current-engineering-checkpoint">Current checkpoint</a> · <a href="#-highlights">Highlights</a> · <a href="#-development-progress">Progress</a> · <a href="#-reference-device">Device</a> · <a href="#-development-channels">Channels</a> · <a href="#-engineering-library">Documentation</a>
</p>

> [!IMPORTANT]
> UAS is an independent modernization and recovery project, not an official Evolution X port or a flashable ROM. The current controller runs on stock Android. No custom firmware is ready to install.

## Latest consolidated checkpoint — DEV123

[**Current status**](docs/CURRENT.md) · [**Global firmware library**](docs/firmware/README.md) · [Searchable HTML catalog](docs/firmware/index.html) · [Acquisition pipeline](docs/firmware/ACQUISITION.md)

60/130 evaluated (21 PASS, 37 PARTIAL, 2 HOLD, 70 queued). 13 T615T02 OTA files cataloged, 22.57 GB; no binary independently verified. Supabase connected, UAS schema not verified. Opera disconnected and TV offline at last check. Eight pinned intake manifests consolidated into main. Original branches and open PRs preserved. Published DEV120 Light/Full unchanged. Stable HOLD.

## 🙏 Credits and acknowledgments

UAS stands on the work of many independent developers and open-source communities. Thank you to **Gathin / CleanYourTV**, **man15h and the Tellyscope contributors**, **RikkaApps / Shizuku**, **Termux**, **Koolest**, **RebootNya**, the Android/AOSP teams, and every contributor whose research, tools and documentation help extend the life of existing hardware.

[**Complete developer credits and upstream links**](CREDITS.md) · [**Third-party notices**](NOTICE.md) · [Machine-readable attribution registry](docs/registry/upstream-credits.json)

Upstream research does not imply endorsement, official affiliation or bundled code. Original licenses and authorship must be respected.

## About the project

**UAS — THE ENGINE** is a modular device intelligence and recovery engineering platform designed to extend the useful life of existing hardware. Evolution TV is its Android TV development track, currently qualified against a TCL reference television running stock Android 11. The project combines authorized diagnostics, reproducible engineering workflows, compatibility research, evidence-based recovery and carefully scoped automation without replacing the original firmware.

**Light** provides focused startup and Shizuku continuity. **Full** retains the cumulative engineering engine, research registry, diagnostics, recovery tools and project-memory workflows. Both editions share a verification-first development model with versioned evidence, checksums, rollback and explicit hardware qualification gates. Universal-device support is a development objective, not a claim of compatibility with every device.

## Hardware compatibility and future support

[Complete brand / model / board / CPU / drive / driver / Android registry](docs/hardware-compatibility.md) · [Recovery interface prototype](docs/dev120-recovery-interface.html) · [DEV120 qualification findings](releases/dev120/qualification/dev120-findings.txt)

| Device family | Current qualification |
|---|---|
| TCL 75Q750G, G05/C05, MT9615/mt5889 | Physically tested reference; Android 11/API30 |
| Q750G 55/65/85, Canadian 65/75 variants | Candidate; exact board/region validation required |
| R646 55/65/75, C728/C735/C835/C935/C825 | Historical research candidates |
| C745/C845 X1 and X2 | Separate board/firmware gates; X2 T653/Pentonic |
| Other brands and boards | Future research; no model-level acceptance |

Reference hardware: four CPU cores; ARMv7 application userspace; Mali-G52/OpenGL ES 3.2; mmcblk0 block device; 22,891,696 KiB data volume; approximately 2.66 GiB RAM. Exact drive type and capacity not verified. Android 14/16 generic images are research candidates only, not compatible firmware releases.

DEV120 qualification: **11 PASS / 7 PARTIAL / 2 HOLD**; 13/13 isolated regression checks passed. Published Light and Full source remain unchanged; true cold boot, full regression, external Fastboot, stock recovery and exact OEM firmware remain open.

## Industrial infrastructure and connected engineering memory

DEV123 infrastructure addendum; queue remains **60/130 evaluated, 21 PASS, 37 PARTIAL, 2 HOLD, 70 queued**. No additional numbered wave completed. Published DEV120 Light/Full and active startup preserved.

[Infrastructure architecture](infrastructure/README.md) · [Visual dashboard](docs/infrastructure/index.html) · [CLI](infrastructure/cli/uas.py) · [Test harness](infrastructure/harness/test_uas.py) · [Source intake](infrastructure/registries/upstream-intake.json) · [Eight verified source branches](infrastructure/registries/intake-branches.md) · [Mundo Técnico board registry](infrastructure/registries/mundo-tecnico.json) · [Tool-sector index](infrastructure/registries/tool-sectors.json) · [Obsidian-compatible knowledge vault](infrastructure/knowledge/) · [Work-order contract](infrastructure/contracts/work-order.json)

25 new infrastructure files, 116 categorized tool references (overlap with existing registries), 8 pinned upstream projects, six public Mundo Técnico records, five rig profiles and a ten-note Canvas graph with 13 edges. Offline CLI/harness: 10/10 scoped fixture groups. Basic Memory secondary knowledge project created with three linked architecture notes. No external skill or APK installed. Premium attachments not retrieved. No upstream repository code incorporated; source intake branches isolate research metadata, not runtime forks. ISA-95/TPS/SSDF-inspired design, not certification.

![UAS architecture](docs/infrastructure/architecture.svg)

## DEV123 — Connectivity and evidence intelligence

**60 / 130 evaluated** · 21 PASS · 37 PARTIAL · 2 HOLD · 70 QUEUED. Wave 3: 5 scoped PASS, 14 PARTIAL, 1 HOLD.

Native Android TV Remote Service v7.00.999235495 responds on local TCP 6466/6467 (reachability only, not pairing or authenticated commands). Existing ADB identity/key continuity verified. Bluetooth key mapping, Cast/AirPlay package inventory and 11 pinned upstream project reviews recorded. Official Android skill index 44 entries and Agent Skills index 26 entries; representative documents held locally as reference, not activated. A4 TV Bridge upstream identified. New isolated deterministic agent router/evidence memory and network registry passed 15 fixtures (11 + 4); SQLite reopen integrity passed. No LLM runtime, new MCP server, SSH listener, pairing, external scan, package installation or independent USB transport qualified. DEV120 Light/Full and active startup unchanged.

[Current queue](releases/dev123/queue.json) · [Wave 3 findings](releases/dev123/findings.txt) · [Remote/AI integration contracts](docs/registry/remote-ai-contracts.md) · [Upstream skills and source provenance](docs/registry/skills-provenance.json) · [Unified integration registry](docs/registry/integrations.json) · [Agent prototype](releases/dev123/dev123-agent-engine.py) · [Network registry](releases/dev123/network-registry.json)

![DEV123 progress](docs/dev123-progress.svg)

## DEV121–122 consolidated engineering archive

**40 / 130 assignments evaluated** · 16 PASS · 23 PARTIAL · 1 HOLD · 90 QUEUED.

[Complete source, database and evidence archive](history/dev121-122/dev121-122-consolidated.tar.gz) (303,771 bytes) · [Archive manifest](history/dev121-122/ARCHIVE-MANIFEST.json) · [DEV122 detailed evidence](releases/dev122/archive/dev122-engineering-report.txt) · [Root and bootloader research](docs/registry/dev122-root-unlock-research.md) · [USB/service-interface research](docs/registry/dev122-usb-service-research.md) · [Hardware photo intake](docs/registry/pcb-evidence.md).

The 43-file archive includes source metadata, licenses, SQLite catalog, queue snapshots, original development scripts, diagnostic logs, and community/OEM references. Four logs redact transient device-specific identifiers; original logs and raw Perfetto capture remain on the reference television. Archive SHA-256: `50b3f8e2b23e76cd098a608d76bd392742dd067278200ead2b1a1d2a35b6963a`.

TCL T653 root/unlock reports and related MT15/C745 service documentation are research evidence, not Q750G qualification. Exact physical PCB identity, documented service interface, independent transport and exact factory recovery remain open. Published DEV120 Light/Full releases unchanged; no new wave executed.

## DEV122 — Native performance and Evolution TV companion

**40 of 130 assignments evaluated** · cumulative 16 PASS / 23 PARTIAL / 1 HOLD / 90 queued. Wave 2: 8 scoped PASS, 12 PARTIAL, no new HOLD. No new runtime installation.

Native Perfetto captured a verified 1,330,969-byte scheduling trace; native Simpleperf measured software and hardware counters. Koolest remained default HOME after three HOT resumes. The bounded scheduler prototype passed 7/7 policy/lock fixtures and its live resource admission check. An interactive, read-only Evolution TV companion prototype adds Overview, Recovery and Apps & Settings. Vulkan execution, HDR/Dolby playback, external eARC, independent APK publisher trust, actual PiP and native UI integration remain unqualified. Raw device trace and full diagnostics retained on device, not uploaded.

[Current 130-assignment queue](releases/dev122/queue.json) · [Wave 2 findings](releases/dev122/findings.txt) · [Performance/driver matrix](docs/registry/performance-matrix.md) · [Updated integration registry](docs/registry/integrations.json) · [Evolution interface prototype](docs/dev122-evolution-interface.html) · [Scheduler candidate](releases/dev122/dev122-scheduler.py)

![DEV122 expansion progress](docs/dev122-progress.svg)

## DEV121 — Universal expansion

[Community research supplement: XDA recovery, model-year threads, launchers and native Android TV tools](docs/registry/community-research.md)

**130 selected assignments · 20 evaluated · 110 not started.** First wave: 8 PASS, 11 PARTIAL, 1 HOLD. Published DEV120 Light and Full release bytes unchanged.

| Unified research registry | Entries |
|---|---:|
| Android TV tools | 34 |
| MCP and skills | 19 |
| Native Android interfaces | 28 |
| Remote control and transport | 21 |
| Total discovery entries | 102 |

[All 130 assignments](releases/dev121/queue.json) · [Integration registry](docs/registry/integrations.json) · [548 upstream model IDs](docs/registry/models.json) · [Catalog provenance](docs/registry/catalog-summary.json) · [Android platform gates](docs/registry/platform-gates.md) · [Wave 1 report](releases/dev121/engineering-report.txt)

The model index imports pinned CleanYourTV and Tellyscope Devices metadata. Both sources have 548 entries with overlapping IDs, not 1,096 unique supported devices. The 102 integrations are discovery candidates, not an exhaustive global list or a blanket installation. Local authorized ADB and native services were inventoried. Optional software is subject to independent license, publisher, version, permissions, ABI and dependency checks before use. Stable v1.0.0 HOLD.

![DEV121 blue/pink expansion progress](docs/dev121-progress.svg)

## Current engineering checkpoint

![DEV120 current engineering progress](docs/dev120-progress.svg)

![Light and Full source footprint](docs/dev120-editions.svg)

Two independently published experimental editions: [Full v0.0.120](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.0.120-full) and [Light v0.0.120](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.0.120-light). Release assets and SHA-256 checksums verified by GitHub Actions. [Source packages: Full](releases/dev120-full/) · [Light](releases/dev120-light/).

**DEV120 unified candidate** · **DEV119 physical startup repair** · Stable v1.0.0 HOLD

| Full cumulative controller | Lightweight startup |
|---|---|
| [DEV120 Full edition](releases/dev120-full/) | [DEV120 Light edition](releases/dev120-light/) |
| 534,057 bytes; exact DEV115 body retained with early dispatch | 2,872 bytes; DEV119 tested startup path |
| Syntax and live status tested | Manual startup hook and rollback tested |

[Release notes](releases/dev120/README.md) · [Engineering dashboard (HTML source)](docs/index.html) · [DEV114–120 findings](history/2026-12-14-dev114-120.md) · [Master state](MASTER_STATE.md)

| Assignment batch | PASS | PARTIAL | HOLD |
|---|---:|---:|---:|
| DEV117 | 6 | 8 | 6 |
| DEV118 | 15 | 4 | 1 |
| DEV119 | 7 | 11 | 2 |
| DEV120 qualification | 11 | 7 | 2 |

RebootNya is installed; three other APKs remain staged. Native Bash SIGSEGV was isolated to the monolithic startup path; the exact trigger remains unproven. DEV119 lightweight startup hook is active, with verified original backup and rollback rehearsal. The DEV120 merged candidate is **not** installed as the active full controller. Actual stock recovery, independent Fastboot, cold boot and full legacy regression remain open. Counts measure individual assignments, not product completion.

## ✨ Highlights

| Module | Engineering direction |
|---|---|
| 🖥️ Evolution TV | Modern TV interface, launcher, multitasking and entertainment |
| ⚙️ The Engine | Cumulative Bash controller, offline research and persistent jobs |
| 🧠 Agent Lab | Optional AI tool orchestration, dependency checks and reviewed script drafts |
| 🌐 Connectivity | Authorized local ADB, Shizuku, SSH/SFTP and LAN file-sync candidates |
| 🛠️ Recovery Factory | Exact-device recovery qualification and compatible firmware research |
| ♻️ Hardware preservation | Retain original media pipeline, audio, HDR, inputs and remote controls |
| 📊 Evidence | Versioned reports, checksums, physical validation and engineering history |

## 📊 Development progress

**Historical DEV113 checkpoint: DEV113 v0.0.113.** [Integrated controller, source registry and evidence](releases/dev113/README.md). DEV108: 6 PASS / 10 PARTIAL / 4 HOLD. DEV109: 2 PASS / 11 PARTIAL / 7 HOLD. DEV113 orchestration: 11/11 PASS. [Current closure](releases/dev113/closure-r1.json) · [Master state](MASTER_STATE.md). Stable v1.0.0 HOLD. No flashable custom ROM; pending native UI 4K, firmware authentication and independent physical recovery.

### Historical DEV108 checkpoint (superseded)

**Historical checkpoint:** DEV108 experimental, physically executed December 13, 2026 at 22:29 EST. 20 assignments: 4 PASS, 11 PARTIAL, 5 HOLD, 0 FAIL. [Full release notes](releases/dev108/README.md) · [Source](releases/dev108/dev108.sh) · [Current JSON evidence](releases/dev108/dev108-state.json) · [Master state](MASTER_STATE.md).

Native 4K system composition, genuine HDR playback and reboot recovery remain open qualification gates. The existing 1080p UI and three boot hooks are preserved.

### Historical DEV100 dashboard (superseded)

![DEV100 measured engineering progress](docs/dev100-progress.svg)

**Historical physical checkpoint:** December 13, 2026, 20:22 EST.

| Capability | State |
|---|---|
| ✅ Controller registration | DEV100 physically registered; source digest reported correctly |
| ✅ Local ADB | Authorized Android shell confirmed |
| ✅ Shizuku | Server stable during sampling; vendor startup policy allowed |
| ✅ Koolest | Resolves as HOME; full navigation not yet verified |
| ✅ Report routing | Export to Download/TCL verified |
| 🟡 Focused checks | Two runs, each 5 PASS, 5 PARTIAL, 0 FAILED |
| 🟡 Research batch | 2/20 investigated: one complete probe, one partial; 18 unprocessed |
| 🟡 Recovery readiness | 2/5 defined prerequisites confirmed |
| 🧪 X-plore file sync | FTP server shown active on TV; external transfer not verified |
| 🧪 Remote AI bridge | Desktop Commander Android/Termux is experimental; no connected device established |
| ⏳ PiP, split-screen, casting | Actual functional playback and external client tests pending |
| 🔒 Bootloader | Locked; OEM eligibility unknown, independent recovery not qualified |

The chart measures defined checks and research coverage, not overall project completion or unlocking probability. Development selections are requirements, never physical PASS.

[Detailed DEV100 findings and remaining priorities](history/2026-12-13-dev100-progress.md) · [Master checkpoint](MASTER_STATE.md)

## 📺 Reference device

| Property | Reference configuration |
|---|---|
| Model | TCL 75Q750G / Q7 North America |
| Device / board | G05 / C05 |
| Firmware | V8-T615T02-LF1V305 |
| Android | Android 11 / API 30 |
| Platform | mt5889 reported by Android |
| ABI | ARM32 userspace on ARM64 kernel |
| Development status | Experimental; reference device only |
| Custom ROM | Not available |

Each additional model must qualify independently. Do not use a device image or tool based only on a similar chipset name.

## 🚀 Development channels

| Channel | Status | Reference |
|---|---|---|
| 🔵 Experimental | DEV120 candidate; DEV119 physical startup repair | [Current release](releases/dev120/README.md) |
| 🟣 Archived | DEV99 historical cumulative source and merged master | [Source](releases/dev99.sh) |
| 🟢 Stable | v1.0.0 on HOLD | No production release |

These are development channels, not additional Git branches or downloadable ROM releases.

## 🗺️ Roadmap

- **P0 — Reliability:** DEV100 loop corrected; all 20 research probes processed. Qualify current recovery on a new boot and complete DEV108 outstanding hardware tests.
- **P0 — Device bring-up:** qualify exact-model recovery, supported external transport and OEM unlock eligibility.
- **P1 — Entertainment:** compile and physically test the Window Lab companion, native PiP and multi-window compatibility.
- **P1 — Universal connectivity:** verify phone/laptop access and checksum-based report synchronization.
- **P2 — OS engineering:** qualify Android framework backports, vendor dependencies and native hardware preservation.
- **Release gate:** independently verified recovery, regression tests, source integrity and explicit authorization.

## 📲 Installation & testing

There is no flashable UAS ROM or OTA package. DEV119 is the active lightweight repair on the reference television; DEV120 is a unified candidate tested in status mode, not installed as the active full command. Use only the verified controller intended for your device and follow the existing engineering checkpoint; do not flash unrelated ROMs.

Keep the offline engine independent of cloud access. Approve critical changes separately. No automatic flashing, unlocking or security bypass.

## 📚 Engineering library

- [Merged engineering master PDF (repository edition)](docs/UAS_The_Engine_Merged_Master_DEV99.pdf)
- [Master checkpoint](MASTER_STATE.md)
- [Historical results and architecture](history/2026-12-13-dev85-99.md)
- [Source lineage and checksums](history/dev99-source-manifest.tsv)
- [Changelog](CHANGELOG.md)
- [Latest experimental AIO candidate (DEV120)](releases/dev120/dev120.sh)
- [Historical DEV108 source](releases/dev108/dev108.sh)
- [Historical DEV99 source](releases/dev99.sh)
- [Full progress dashboard](docs/dev100-progress.svg)

## 🔐 Project controls

Private repository. Keep credentials, private keys, live pairing codes and raw personal data out of Git. Reports belong in Download/TCL; private originals are retained. Maximum 20 assignments per development batch. This DEV120 source and findings synchronization is explicitly authorized; subsequent synchronization requires authorization. Stable v1.0.0 remains HOLD.

## 🤝 Inspiration & credits

Repository presentation and device-maintainer workflow inspired by [Evolution X](https://github.com/Evolution-X), with original UAS branding and independently qualified compatibility. No Evolution X code, branding assets or ROM images incorporated by this design update. Other upstream components require license and device compatibility review before reuse.

<p align="center"><strong>🌱 Preserve the hardware. Evolve the experience.</strong></p>


### Portable infrastructure archive

[Download the complete 25-file infrastructure snapshot](history/dev123-infrastructure/dev123-infrastructure.tar.gz) · [SHA-256 manifest](history/dev123-infrastructure/SHA256SUMS). This archive preserves the tested pre-branch-index workspace; current branch metadata is maintained separately in [intake branches](infrastructure/registries/intake-branches.md). DEV123 queue and published DEV120 editions remain unchanged.


## Repository governance and validation

[Configuration and review policy](infrastructure/governance/README.md) · [Desired GitHub settings](infrastructure/governance/repository-settings.json) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [Scoped CI](.github/workflows/qualification.yml). Private visibility and published DEV120 releases preserved. Branch rulesets are not enforced under the current plan; CI is advisory. No new runtime qualification claimed.
