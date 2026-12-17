# Changelog

## 2026-12-17 — current candidate and engineering evidence

**Project checkpoint:** DEV145 · **1.0.0-alpha.10** separate signed candidate (historical scoped receipt; physical acceptance pending). The [Alpha.9 proposed manifest](releases/dev145/VERSION.json) remains the older portfolio scoring reference. DEV144 / Alpha.8 remains the last reported installed baseline in the retained evidence; no newer installation inferred. DEV136 / Alpha.1 is the last confirmed historical published release.

- **Recorded readiness:** QUALIFICATION_BLOCKED — signed Lite candidate verification and overlay rejection receipts do not qualify Full, stock upgrade, installed signer comparison, native inference or physical acceptance.
- **Stock qualification:** 0/15 physical gates; [canonical registry](infrastructure/workflows/stock-tv-qualification.json).
- **CI:** SHA-256 checkout repaired and exact revision verified in [run 50059816972](https://github.com/2chances2/UAS-The-Engine/actions/runs/50059816972). 35/35 unit tests passed; full tracked privacy precheck failed (4 email-review matches, 40 unsupported artifacts). Findings require independent review; no privacy bypass.
- **Evidence:** [Alpha.10 manifest](releases/dev145/VERSION-alpha10.json) · [Lite verification](docs/dev145-alpha10-lite-verification-2229.md) · [Physical overlay checkpoint](docs/dev145-pink-glass-physical-checkpoint.md).

- Documentation refresh: exact SHA-256 checkout and both test steps passed again [run 50062204525](https://github.com/2chances2/UAS-The-Engine/actions/runs/50062204525); the tracked privacy precheck still reported the same 4 email-review matches and 40 unsupported artifacts. No bypass or release.
- Pink Glass branch visual source: six protected transformation anchors, reverse parity, corrected rejection 3/3. No newer build/install or live inference verification from that overlay.

### Documentation organization

- Product README presents the newest actual design, implemented features and entry points; engineering progress belongs here, in immutable receipts and in the project's progress records.
- [Previous complete front-page checkpoint](https://github.com/2chances2/UAS-The-Engine/blob/7f18226900561348f88c929e54a55c284fca0d64dd3655ddae1b6c03afdc9f15/README.md) preserves earlier detailed progress, design graphics or links and historical notes. No application artifact, qualification gate or authority changed by the documentation revision.

---

# DEV136 — 1.0.0-alpha.1 (2026-12-15)

Major prerelease: conventional terminal installer, Full spatial and Lite monitor, embedded verified SQLite catalog, native five-step workflows with progress, scoped permission inventory, persistent SQLite evidence and periodic local monitoring. Both final builds installed and both workflows passed; Lite scheduled evidence verified. Local npm and selected MCP operations updated to the current release. No full toolchain inside APK, no embedded LLM, no stable claim. [Qualification](releases/dev136/README.md).

![Actual final Lite workflow](docs/assets/screenshots/1.0.0-alpha.1/dev136-evoxtv-v1.0.0-alpha.1-lite-workflow.png)

---

# DEV135 — 0.1.0-alpha.15 (2026-12-15)

Offline native Android scanning, installed APK fingerprint and persistent SQLite receipts; local shell engine, FFmpeg/scrcpy/Go/Rust workloads qualified on ARM32. 80 new packages, 14 runtime checks passed; 13 MCP tools (four new stdio tests passed). Both APKs installed and both native scans verified. Full APK SHA matches distribution; SQLite history persists after restart. Private backup of 545 historical files and package archives retained locally. No stable certification or authenticated update claim. [Qualification and source](releases/dev135/README.md).

---

# DEV134 — 0.1.0-alpha.14 (2026-12-15)

Unified Three.js primary shell, live device metrics, MCP action cards and launcher redesign. Both APKs compiled, signed and installed; Full 3D startup and live control verified, native secure pairing dialog opened. Keystore credential storage and saved-token update path implemented; encrypted persistence and authenticated update not tested. Native utility screens remain secondary. Shared website HTML committed, browser hosting not verified.

### Actual Full APK startup

![Spatial startup](docs/assets/screenshots/alpha.14/dev134-evoxtv-v0.1.0-alpha.14-spatial.png)

### Live device and operations

![Live control](docs/assets/screenshots/alpha.14/dev134-evoxtv-v0.1.0-alpha.14-live-control.png)

---

# DEV133 — local tool extension for 0.1.0-alpha.13 (2026-12-15)

Full APK pairing completed on actual TCL ARM32 via existing loopback bridge, nine tools negotiated. Live runtime scan and the fixed npm action completed from the native UI. The project-local npm dependency semver 7.7.3 was installed with lifecycle scripts disabled and pinned by package-lock.json. The npm action now validates actual Light/Full APK and source SHA-256 against the local release manifest (3/3), not a constant-string fixture. APK binaries unchanged; host tool extension only. Captures are physical device evidence using injected D-pad navigation and ADB screencap, not mockups. No credential/pairing screen included. Numeric keyboard remained visible after pairing until Back was pressed; clean screenshots captured after dismissal. Automatic keyboard dismissal and structured status-card rendering remain UI improvements. Hermes, scrcpy and other candidate tools are not newly installed; ARM64, Light UI and authenticated GitHub update remain untested.

### Live runtime scan, Full alpha.13

![Actual TV runtime scan](docs/assets/screenshots/alpha.13/dev133-evoxtv-v0.1.0-alpha.13%2Bdev133-runtime-clean.png)

### npm validates three actual release artifacts

![Actual TV npm release verification](docs/assets/screenshots/alpha.13/dev133-evoxtv-v0.1.0-alpha.13%2Bdev133-npm-clean.png)

[Runtime scripts and setup](tools/local-runtime/) · [DEV133 receipt](releases/dev133/evidence/dev133-evoxtv-v0.1.0-alpha.13%2Bdev133-npm-artifact-receipt.json)

---

# DEV132 — 0.1.0-alpha.13 (2026-12-15)

Compiled, signed and installed both universal APKs on the TCL ARM32. Added 22 resource records, installed package checks, upstream links, local npm and runtime commands through the existing paired read-only MCP bridge. Both operations passed via authenticated loopback HTTP from Termux. Full native resource UI verified; APK-side pairing not completed during injected input; Light UI and ARM64 not tested. No new upstream agent or SDK installed. Distribution in repository; release object not claimed.

### Native overview / menu (alpha.12)

![Native overview / menu](docs/assets/screenshots/alpha.12/dev132-evoxtv-v0.1.0-alpha.12-menu.png)

### Three.js memory workspace (alpha.12)

![Three.js memory workspace](docs/assets/screenshots/alpha.12/dev132-evoxtv-v0.1.0-alpha.12-3d.png)

### Verified TV Bro staging / installation confirmation required (alpha.12)

![Verified TV Bro staging / installation confirmation required](docs/assets/screenshots/alpha.12/dev132-evoxtv-v0.1.0-alpha.12-installer.png)

### Live package detection in Resources (alpha.13)

![Live package detection in Resources](docs/assets/screenshots/alpha.13/dev132-evoxtv-v0.1.0-alpha.13-resources.png)

---

# DEV131 — 0.1.0-alpha.12 (2026-12-15)

Published private universal prerelease; direct 3D workspace, verified HTTPS APK staging, private GitHub update acquisition and Android installation authorization gate. Both editions installed; real TV Bro staging passed on Full. Final in-app installation and authenticated update remain untested. [Release](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.12).

---

# DEV129 — 0.1.0-alpha.10 (2026-12-15)

Live scan and scan-driven recommendations; package-aware tool combinations; adaptive icon rail; on-demand GitHub release check and notification support. Both editions built and installed; private prerelease published and checked. Authenticated private API and delivery not yet verified. [Release](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.10).

---

# DEV128 — 0.1.0-alpha.9 (2026-12-15)

Published private prerelease with universal Light and Full APKs, complete source archive, SHA-256 and build receipt. Adaptive fullscreen, compact command center, canonical Android source layout, folder atlas, and provider-neutral mandatory agent rules. Both packages upgraded on the ARM32 reference TV. No claim of ARM64 physical certification, stable qualification or new agent deployment. [Release](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.9) · [Evidence](releases/dev128/README.md).

---

# EvoXTV changelog

## Unreleased — professional project identity

Original EvoXTV branding, consolidated evidence directory, manufacturer activity dashboard and proposed semantic release naming. No new binary or stable release. Existing historical version aliases remain below.

---

# Recovered development history
Historical chronology is reconstructed from available source files and reports, not fabricated individual releases.
- Early engineering: PORT, G05, t182/t183, AV, upg/upg41, hardware inventory, optimization and baseline comparison; exact first numbered release not recovered.
- v0.5.0 (one.sh): unified controller, full diagnostic collection; two approximately 4 MB raw reports retained outside Git.
- setup62–64: dependency/setup stages, scripts and setup reports recovered.
- wifi65: wireless debugging qualification, script/report recovered.
- dev66: dependency and Shizuku/DevSwitch AIO; script and report.
- dev67: expanded AIO controller; script recovered.
- dev68: controller and actual diagnostic report.
- dev69: controller source recovered.
- dev70: convergent automation, source variants and physical report.
- dev71: phase integration, separate boot proof/run/status and memory plan logs.
- dev72–75: successive integrated controller revisions; scripts recovered.
- dev76: core/startup diagnosis, source and physical report.
- dev77: controller source recovered.
- dev78: physical reports including three-run cumulative log, native Shizuku startup recovery; boot proof unresolved.
- dev79–82: source revisions, integrated research, native hardware, persistent evidence and capability work; no independent physical validation established.
- dev83: stage-gated engineering factory, 65-task run physically verified on Dec 13, 2026; registered controller with backup, 27 PASS, 37 PARTIAL, 1 HOLD.
- dev84: implemented four focused qualification tasks and physically executed Dec 13, 2026 at 16:04–16:05 EST; 28 PASS, 40 PARTIAL, 1 HOLD, 0 FAIL/SKIP. Source and physical history archived. TLS, Shizuku authorization/persistence, OEM unlocking and independent recovery remain unqualified. dev85 not built.
- DEV85: media/cast and tools; physical 31 PASS, 47 PARTIAL (including separately classified hold), 1 failed.
- DEV86: scoped Shizuku vendor policy correction; physical 32 PASS, 51 PARTIAL, no failed.
- DEV87: authorization continuity; physical 33 PASS, 50 PARTIAL, no failed.
- DEV88–90: background execution, phone/TV recovery and unified entry. Sources retained; independent physical execution not established.
- DEV91–93: SSH/PiP workspace, startup continuity, persistent tmux attachment. Sources retained; physical acceptance not established.
- DEV94–96: detached execution, fleet registry, dependency/resource checks, offline queue. Sources retained.
- DEV97–98: optional OpenAI API bridge and typed tool integration; live API unverified.
- DEV99: adaptive evidence/reuse engineering. Two physically executed focused runs with 5 PASS, 5 PARTIAL, no failed each; offline research executed, OEM service absent and bootloader locked. Full scan, external recovery, live AI and actual window improvements remain unverified. Archival sync only, v1.0.0 HOLD. See current MASTER_STATE.md; historical statements describe their own checkpoints.

- DEV114/R1: 1.3398× measured two-lane benchmark; target 1.5× not met; resumed jobs and retained queues.
- DEV115: six scoped writable memory and rollback checks PASS.
- DEV116: recovery and bootloader requests; Android return verified, actual modes unverified.
- DEV117: 6 PASS / 8 PARTIAL / 6 HOLD; Shizuku restored.
- DEV118: 15 PASS / 4 PARTIAL / 1 HOLD; four APKs checked, RebootNya installed.
- DEV119: 7 PASS / 11 PARTIAL / 2 HOLD; startup path isolated, lightweight hook and rollback manually tested.
- DEV120 candidate: complete DEV115 body plus embedded lightweight/recovery paths; standalone lightweight source, evidence and front page. Stable HOLD; full active deployment not performed.


- DEV120 qualification: 13/13 isolated tests, independent ledger and profile audit, verified receipt export, non-activating recovery menu navigation, blue/pink graphical inventory and complete historical model-family registry. No new boot transition or change to released source.

- DEV121 wave 1: 130 assignments registered; 8 PASS, 11 PARTIAL, 1 HOLD, 110 queued. Pinned upstream model indexes, strict fingerprint fixtures, unified integration registry, and live native inventory. No new runtime install or change to released source.

- DEV122: Native Perfetto/Simpleperf, live inventory, Koolest HOT resume, isolated scheduler and interactive Evolution companion prototype. 20 evaluated (8 PASS, 12 PARTIAL); 90 queued. No runtime installation or protected changes.

- DEV121–122 consolidated archive: 43 files; source and license metadata, SQLite database, development scripts, redacted diagnostic evidence, XDA/OEM research, root/unlock and service-interface research. Queue and release bytes unchanged.

- DEV123: existing ADB identity continuity, remote v2 TCP reachability, Bluetooth/Cast inventory, 11 pinned upstream reviews, isolated role router and SQLite memory/network registry. 5 PASS, 14 PARTIAL, 1 HOLD; 70 queued. No new installation or startup changes.

- DEV123 infrastructure addendum: source-intake metadata, public board references, industrial path contracts, CLI and harness, five rigs, knowledge graph and tool index. No queue change or deployment.

- DEV123 consolidated research: 13 OTA metadata records, V302 reported cross-mirror match, global source portal and current integration status. No runtime, schema or firmware deployment; queue and releases unchanged.
