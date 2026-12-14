# UAS DEV122 — Local research addendum: root, bootloader and service transports
Date: 2026-12-14. LOCAL ONLY; GitHub publication HOLD per owner. Research not a new assignment wave. No operational rooting commands, pinouts, firmware images or payloads imported; no device modification authorized.
Reference: TCL 75Q750G 2023 North America G05/C05 MT9615/mt5889 T615T02 V305 Android11 API30 ARMv7. Prior verified boot green / locked. Exact board-specific HDMI service UART remains unproven.
## Evidence registry
- TCL 55C6K T653T01 V643 Android14 merak/mt5896: community reports Magisk 30.7 root, unlocked/orange AVB, SELinux enforcing and normal reboot. https://github.com/lukasa1993/tcl-tv-toolkit/blob/main/docs/tested-devices.md
- TCL 75P8K: same authors report root and reboot after recovery; exact firmware and independent boot-state evidence pending. https://github.com/lukasa1993/tcl-tv-toolkit/blob/main/docs/tested-devices.md
- TCL 65C9K T653T01 V670: independent community project reports root and TrueHD Atmos eARC playback; separate unlock-state verification pending. Also reports 65C6K V643 root only. https://github.com/saitatter/tcl-earc-passthrough-research
- TCL C855 T653T01: XDA January 2 2026 Magisk report; January 26 recovery guide explicitly tested on 2024 model only. https://xdaforums.com/t/guide-rooting-tcl-t653t01-models-eg-c855.4774098/ and https://xdaforums.com/t/guide-unbricking-tcl-tvs.4776759/
- NVIDIA SHIELD 2015/2017 and older 500GB Pro: manufacturer rooted developer OS images, ADB root (no su), model-specific recovery. https://developer.nvidia.com/shield-developer-os-images ; https://developer.nvidia.com/shield-open-source
- NVIDIA Shield 2019 Pro: LineageOS documents unlock support; NVIDIA warns 2019 unlock disables Dolby Audio, Atmos and AI upscaling. https://lineageos.github.io/lineage_wiki/devices/mdarcy/install/ ; https://nvidia.custhelp.com/app/answers/detail/a_id/4926/
- Google ADT-3: manufacturer developer images; root and unlock state must be verified separately. https://developer.android.com/tv/release/13
- onn 4K 2021 dopinder: no official unlock per LineageOS. https://lineageos.github.io/lineage_wiki/devices/dopinder/
## Transport separation
Chromebook SuzyQable USB-C CCD depends on Cr50/Ti50; not compatible by analogy with HDMI. https://chromium.googlesource.com/chromiumos/third_party/hdctools/+/main/docs/ccd.md
Some TCL T653 reports use service HDMI UART and ESP32 bridge. Neither successful root nor accessible UART proves equivalent interface on T615T02; the toolkit notes reliable readable UART replies were not established on its two TVs. No direct wiring or active probing authorized.
Q750G official quick start guide printed page 9 (PDF page 12) inspected visually: four HDMI inputs, #4 eARC/ARC, USB, AV, audio and Ethernet; no HDMI service label shown. This does not prove internal UART absent. https://www.tcl.com/usca/content/dam/tcl/product/home-theater/q-series/qsg-q-series/Q750G%20QSG.pdf
## Queue linkage and decision
Map to existing IDs 004/008/018/020/045/075/076/077/079/080. No new task evaluated. Preserve DEV122 counters 16 PASS / 23 PARTIAL / 1 HOLD / 90 QUEUED. Future acceptance: independently record exact board/firmware, actual root UID, bootloader lock state, verified boot state, SELinux, independent transport and exact signed recovery provenance. Physical service inspection only with appropriate documentation and qualified hardware service personnel; no speculative wiring, no reset/unlock/flash. Published DEV120 untouched. No GitHub push.
