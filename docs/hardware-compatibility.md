# UAS hardware, board, operating system and capability registry — DEV120 qualification

Reference scope: physically tested TCL 75Q750G (Q7 North America), project 9889 historically reported; Android identifies itself as Smart TV Pro, G05/C05. Current live readback confirms TCL, MT9615 hardware version and mt5889 platform, AR71, V8-T615T02-LF1V305, Android 11/API30, security patch 2025-03-05. Full firmware suffix .000880 is historical, not re-read.

## Device and board family
| Brand | Model / series | Board or firmware evidence | Qualification |
|---|---|---|---|
| TCL | 75Q750G NA | G05/C05, MT9615/mt5889, T615T02 V305 | Reference physically tested; not full release acceptance |
| TCL | 55Q750G, 65Q750G | 40-MT15H9-MAC2HG, 30800-000879 catalog association | Candidate; exact PCB/panel/project must match |
| TCL | 85Q750G | 40-MT15H9-MAC2HG family, 30800-001033 catalog association | Candidate |
| TCL | 65Q750GCA, 75Q750GCA | Canadian variants; live identity unknown | Candidate |
| TCL | Q750G alternative boards | 40-M653G6-MAA2HG / 30800-001017 | Separate candidate; no shared firmware assumption |
| TCL | 55R646, 65R646, 75R646 | MT15H6-MAA2HG / 30800-000232; 75R646 MT15H6-MAB2HG / 30800-000398; historical T615T02 reports | Candidate |
| TCL | 65R635 | Parts listing associates 30800-000232; actual device/firmware unknown | Research only, not Android support proof |
| TCL | 55C728, 55C735, 65C735, C835, 65C935, C825 | T615T03 reported for several; T615T01 references conflict | Candidate, regional and per-board qualification |
| TCL | C745, C845 X1 | Original series candidates; identify exact board and firmware | Candidate |
| TCL | C745, C845 X2 | T653/Pentonic separate from MT9615 profile | Separate platform candidate |
| Other brands | Not yet registered by exact model | No independent physical evidence | Future research only |

## Reference hardware and storage
| Layer | Evidence / boundary |
|---|---|
| SoC | MediaTek MT9615 commercial hardware identity; mt5889 reported platform; 4 cores; historical stock 1.3 GHz |
| Kernel and ABI | 4.19.116+; historical ARM64 kernel evidence; live uname armv8l; zygote32 / armeabi-v7a / armeabi; VNDK30 |
| GPU and driver | Mali-G52 / OpenGL ES 3.2, driver r25p1 reported by SurfaceFlinger |
| RAM and swap | 2,788,640 KiB MemTotal; 917,500 KiB SwapTotal; zram0 present |
| Internal drive | mmcblk0 and boot0/boot1 nodes visible; exact physical capacity/type denied by shell; do not infer from node name |
| Data volume | 22,891,696 KiB total; 17,379,496 KiB available during sample; /sdcard shares same filesystem |
| Block stack | dm-0..12, loop, nbd, ram, zram nodes observed; A/B slot _a and dynamic partitions reported; no raw block writes |
| Display | Android UI 1920×1080, density320; historical 60Hz baseline; native 4K media/panel path separate |
| Native drivers and HAL | Preserve vendor GPU/graphics, MediaCodec/HEVC, audio DSP, HDR/Dolby, HDMI/CEC/eARC, tuner, remote/input, DRM; compatibility not inferred from driver presence |
| Security | AVB green; vbmeta locked; independent recovery unavailable |

## Android support roadmap
| Version | Status | Gate |
|---|---|---|
| Android 11 / API30 | Current stock OS; scoped reference tests | Full regression/cold boot pending |
| Android 12 / 13 | Future backport/compatibility research only | No exact supported image established |
| Android 14 / API34 | Historical LineageOS 21 TrebleDroid a64_bvN generic candidate | ABI/VINTF/AVB/recovery/native TV validation; no install |
| Android 15 / API35 | Future research only | No verified exact model image |
| Android 16 / API36 | Historical unofficial LineageOS 23.2 a64 A/B candidate; generic mobile GSI not TV certified | Exact provenance and native dependencies, independent restore; no install |
| Later Android | Architecture objective, no version commitment | Separate per-device qualification |

Preferred path: exact OEM-signed image for specific board, region, project and panel. None verified. Official ARM64 GSI is not a direct match for ARM32 userspace solely because the kernel is 64-bit. No donor firmware or cross-board flashing.

## Capability roadmap
Blue / confirmed scope: authorized local ADB, Shizuku service running, startup hook manual test and rollback, verified Light and Full source releases, RebootNya launch and directional menu selection, 1080p UI, reported Mali-G52 driver; prior native HEVC and 4K HDR10 video-buffer evidence.
Pink / partial: actual cold boot, RebootNya app-level authorization, full D-pad coverage, automatic profile comparison, native display 4K compositor, HDR/Dolby output, casting/AirPlay, PiP, split-screen, external LAN/SSH, companion UI, driver and HAL dependency mapping, Android backports, fleet support.
Dark / hold: independent USB/Fastboot, interactive stock recovery, authenticated exact factory firmware, other APK publisher pins, bootloader eligibility, protected firmware operations, stable v1.0.0.

Provenance: UAS DEV99 master archive, pp. 3, 7–8, and DEV100 original family_catalog and upgrade_candidates (historical research, not new vendor confirmation); DEV120 live hardware readback. Catalog sources: https://us.tcl.com/blogs/press-releases/tcl-launches-premium-2023-tv-models-that-build-on-its-leadership-in-high-performance-tvs ; https://www.shopjimmy.com/tcl-30800-000879-main-board-55q750g-65q750g/ ; https://tvpartstoday.com/products/30800-001017-tcl-main-board-30801-001009-40-m653g6-maa2hg-11602-500867-75q750g-65q750g-55q750g ; https://tvpartstoday.com/products/30800-000232-tcl-main-board-40-mt15h6-maa2hg-mt9615-mt15h6-65r635-55r646-65r646-75r646 ; https://faserf.github.io/TCL-Discussion-Telegram/chipsets/ ; https://sourceforge.net/projects/andyyan-gsi/files/lineage-21-td/ ; https://github.com/Lost-Entrepreneur439/LineageOS-a64_gsi/releases ; https://source.android.com/docs/core/architecture/vintf/match-rules .


## Physical PCB and service-interface evidence

[Physical motherboard/controller photo intake](registry/pcb-evidence.md) · [USB/HDMI service research](registry/dev122-usb-service-research.md) · [Device-specific root and lock-state research](registry/dev122-root-unlock-research.md). Exact Q750G board revision remains unverified. Related C745 documentation and newer T653 community results are separate evidence, not a cross-board compatibility claim.
