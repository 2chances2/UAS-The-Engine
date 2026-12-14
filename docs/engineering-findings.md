# EvoXTV · Consolidated engineering findings

Snapshot: December 14, 2026. Consolidated summary, not a fresh device test.

| Workstream | Evidence | Remaining gate |
|---|---|---|
| Reference device | TCL 75Q750G, Android 11/API30, MT9615; scoped diagnostics and native startup tests | Exact PCB/panel and project variant |
| Automation | Authorized ADB, Shizuku and Termux/Boot; bounded transfer recovery and persisted checkpoints | New firmware supervisor cold-boot verification; last terminal request timed out |
| Firmware | 13 indexed packages, 3 independently byte/hash verified out of 5 selected | Remaining acquisition, verified USB/cloud mirrors, OEM authenticity and member analysis |
| Compatibility | 11/11 synthetic API/ABI/feature screen cases; existing 548 unique model identifiers | Physical tests and actual app/DRM compatibility; not 548 supported models |
| Database | 130 historical + 20 selected work orders preserved; private metadata registry | Public-safe sanitized export only |
| Recovery | Official model-specific stock update path; historical owner rollback reports | Independent recovery, exact-image authenticity, supported unlock/downgrade |
| Native functions | Historical Perfetto and Simpleperf traces; scoped launcher and Shizuku tests | Full HDR/audio/DRM/remote/input regression |
| Release | Two archived experimental prereleases | Stable release HOLD |

## Current research batch
- **Resume interrupted downloads — PASS.** V297 resumed from 638898176 bytes; full expected byte count reached, staging verification separate.
- **Recover USB copying worker — PASS.** New worker running; 1119268864-byte prefix matched source SHA-256, append started. Completion remains separate.
- **Persistent worker supervision — PARTIAL.** 6/6 decision fixtures, detached supervisor running, new boot hook installed. Bounded two-hour window; physical next boot not tested.
- **Automatic checkpoint restoration — PARTIAL.** Prior remote agent automatic boot launch observed. Firmware checkpoint preserved and manually resumed; new automatic firmware boot hook not yet physically tested.
- **Qualify permanent binary hosting — PARTIAL.** Reviewed enabled private cloud workflow and current billing guidance; actual account allowance and authorized storage route unverified.
- **Activate GitHub cloud laboratory — HOLD.** Workflow ID 453803562 verified active; no dispatch because backup and free allowance gates not met.
- **Deploy private Supabase metadata registry — PASS.** Four private tables, RLS enabled; 13 firmware rows and 130 historical assignments independently read back. Client roles denied SELECT.
- **Verify cloud backup integrity — HOLD.** No private cloud binary mirror acquired.
- **Compile all 13 version histories — PARTIAL.** 13 historical archive rows linked to source-specific evidence with unknown release dates/changelogs retained; no dates inferred.
- **Research V011 and V273 factory images — PARTIAL.** 55Q750G owner report distinguishes V273 rollback from V011 abnormal colors; no authenticated exact-board factory image.
- **Consolidate bug and regression reports — PARTIAL.** Consolidated Q750G VRR, V291 discussion, Q7 local dimming and cross-model R646 ARC observations with provenance; not physical reproduction.
- **Map security patches and advisories — PARTIAL.** Mapped last measured March 2025 patch label to official Android bulletin; no per-version vulnerability applicability claim.
- **Inventory all five archives — HOLD.** Preservation gate not met; no real extraction.
- **Compare individual file hashes — HOLD.** Depends on inventory and preservation.
- **Map APK and native library dependencies — HOLD.** Depends on offline inspection.
- **Qualify selective extraction — PARTIAL.** Prior synthetic ZIP safety fixtures 15/15; actual firmware deferred.
- **Verify exact board and panel identity — PARTIAL.** G05, MT9615, client type and V305 family observed; PCB, panel and exact project identity not established.
- **Research manufacturer-supported downgrade — PARTIAL.** Official TCL recovery documentation requires software supplied for exact model; downgrade authorization unresolved.
- **Qualify documented recovery transport — PARTIAL.** Official USB recovery interface documented; no independent physical recovery transport test, no reboot during acquisition.
- **Evaluate Android feature backport compatibility — PARTIAL.** Static public-API/ABI/feature compatibility screen implemented; 11/11 synthetic cases passed. Native TV PiP API34 path incompatible with API30 baseline absent OEM support. No APK installed.

## Evidence catalog (private working repository)

The following 52 source records are indexed without renaming, deleting or merging raw content into a publishable package. They may contain private device or correspondence data and require review before public export.

- [2026-12-13-dev100-progress.md](../history/2026-12-13-dev100-progress.md)
- [2026-12-13-dev83.md](../history/2026-12-13-dev83.md)
- [2026-12-13-dev84.md](../history/2026-12-13-dev84.md)
- [2026-12-13-dev85-99.md](../history/2026-12-13-dev85-99.md)
- [2026-12-14-dev114-120.md](../history/2026-12-14-dev114-120.md)
- [2026-12-14-board-and-source-acquisition.md](../history/breakthrough/2026-12-14-board-and-source-acquisition.md)
- [ARCHIVE-MANIFEST.json](../history/dev121-122/ARCHIVE-MANIFEST.json)
- [dev84-adb-bootloader-qualification.md](../history/dev84-adb-bootloader-qualification.md)
- [dev84-build-checkpoint.md](../history/dev84-build-checkpoint.md)
- [dev84-plan.md](../history/dev84-plan.md)
- [dev66.md](../history/logs/dev66.md)
- [dev68.md](../history/logs/dev68.md)
- [dev70.md](../history/logs/dev70.md)
- [dev71.md](../history/logs/dev71.md)
- [dev76.md](../history/logs/dev76.md)
- [README.md](../releases/dev108/README.md)
- [README.md](../releases/dev109/README.md)
- [retained-dev108-closure.json](../releases/dev109/retained-dev108-closure.json)
- [README.md](../releases/dev113/README.md)
- [closure-r1.json](../releases/dev113/closure-r1.json)
- [dolby-vision.json](../releases/dev113/evidence/dolby-vision.json)
- [hdr10-1080p.json](../releases/dev113/evidence/hdr10-1080p.json)
- [hdr10-4k.json](../releases/dev113/evidence/hdr10-4k.json)
- [memory-regression.json](../releases/dev113/evidence/memory-regression.json)
- [picture-attempt.json](../releases/dev113/evidence/picture-attempt.json)
- [vlc-decoder.json](../releases/dev113/evidence/vlc-decoder.json)
- [dev114-dev114-first-814209b60d36.txt](../releases/dev114/evidence/dev114-dev114-first-814209b60d36.txt)
- [dev114-r1-resume-proof-39af4238f0b1.txt](../releases/dev114/evidence/dev114-r1-resume-proof-39af4238f0b1.txt)
- [dev115-rw-1080790b8fc0.txt](../releases/dev115/evidence/dev115-rw-1080790b8fc0.txt)
- [dev116-closure-addendum.txt](../releases/dev116/evidence/dev116-closure-addendum.txt)
- [dev116-fastboot-attempt-f5cf198d63d0.txt](../releases/dev116/evidence/dev116-fastboot-attempt-f5cf198d63d0.txt)
- [dev116-recovery-apps-e15c9ba27a19.txt](../releases/dev116/evidence/dev116-recovery-apps-e15c9ba27a19.txt)
- [dev116-recovery-attempt-113391c41eba.txt](../releases/dev116/evidence/dev116-recovery-attempt-113391c41eba.txt)
- [dev116-recovery-research-20261214-000521.txt](../releases/dev116/evidence/dev116-recovery-research-20261214-000521.txt)
- [dev116-recovery-result-0a6ed0433e06.txt](../releases/dev116/evidence/dev116-recovery-result-0a6ed0433e06.txt)
- [dev117-engineering-report.txt](../releases/dev117/evidence/dev117-engineering-report.txt)
- [dev118-findings.txt](../releases/dev118/evidence/dev118-findings.txt)
- [dev119-findings.txt](../releases/dev119/evidence/dev119-findings.txt)
- [README.md](../releases/dev120-full/README.md)
- [README.md](../releases/dev120-light/README.md)
- [README.md](../releases/dev120/README.md)
- [dev120-findings.txt](../releases/dev120/qualification/dev120-findings.txt)
- [regression-results.json](../releases/dev120/qualification/regression-results.json)
- [engineering-report.txt](../releases/dev121/engineering-report.txt)
- [dev122-engineering-report.txt](../releases/dev122/archive/dev122-engineering-report.txt)
- [native-evidence.txt](../releases/dev122/archive/native-evidence.txt)
- [findings.txt](../releases/dev122/findings.txt)
- [findings.txt](../releases/dev123/findings.txt)
- [README.md](../releases/dev124/README.md)
- [continuation-02-closure.json](../releases/dev124/continuation-02-closure.json)
- [continuation-02.json](../releases/dev124/continuation-02.json)
- [physical-evidence.json](../releases/dev124/physical-evidence.json)

See [historical changelog](../CHANGELOG.md), [hardware compatibility](hardware-compatibility.md), [credits](../CREDITS.md). Community claims are not physical validation; a verified archive hash does not establish OEM authenticity.
