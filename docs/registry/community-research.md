# XDA community research supplement — DEV121

Date: 2026-12-14. Four user-supplied pages read through an alternate web reader. Additional links identified via forum indexes and upstream search. All are discovery/research inputs; no root, serial console operation, flash, unlock or reboot performed. Reference TV remains TCL 75Q750G G05/C05 T615T02 V305. T653T01 C855 reports are not applicable by assumption.

| Source | Status | Existing task IDs | Notes |
|---|---|---|---|
| [XDA Android TV](https://xdaforums.com/c/android-tv.4276/) | READ | 007, 031, 032, 036, 039, 040, 047, 048 | Android TV development, Google TV, Chromecast, Amlogic LineageOS and application discussions; source discovery only. |
| [TCL unbricking guide](https://xdaforums.com/t/guide-unbricking-tcl-tvs.4776759/#post-90461795) | REFERENCE_ONLY | 018, 020, 075, 076, 077, 080 | Author reports U-Boot/serial factory restoration on a 2024 C855. Explicitly limited test scope; reference Q750G T615T02 not demonstrated. No operational commands or image imported. |
| [TCL T653T01 rooting guide](https://xdaforums.com/t/guide-rooting-tcl-t653t01-models-eg-c855.4774098/) | SEPARATE_PLATFORM_HOLD | 004, 015, 018, 020, 077, 080 | Author reports Magisk on C855/T653T01. Separate platform from G05/C05/T615T02 reference. No root steps, payloads, or protected changes incorporated. |
| [Philips, Sony, TCL Android TV](https://xdaforums.com/f/philips-sony-tcl-android-tv.8551/) | READ | 004, 005, 006, 008, 018 | Manufacturer model-year threads, recovery incidents, firmware variants, native audio and debloat discussions. No device certification. |
| [TCL 2022 Google TVs](https://xdaforums.com/t/tcl-2022-google-tvs-p635-p735-c635-c735-c835-c935.4432635/) | DISCOVERED | 004, 008, 018 | P635/P735/C635/C735/C835/C935 |
| [TCL 2023 Google TVs](https://xdaforums.com/t/tcl-2023-google-tvs-p745-p755-c645-c745-c755-c805-c845-c855-c955-x955.4576005/) | DISCOVERED | 004, 008, 018 | P745/P755/C645/C745/C755/C805/C845/C855/C955/X955 |
| [TCL 2024 Google TVs](https://xdaforums.com/t/tcl-2024-google-tvs-p655-p755-c655-c655-pro-c765-t8b-c855-115x955.4666345/) | DISCOVERED | 004, 008, 018 | P655/P755/C655/C655 PRO/C765/T8B/C855/115X955 |
| [TCL 2025 Google TVs](https://xdaforums.com/t/tcl-2025-google-tvs-v6c-t6c-p6k-p7k-p8k-c6k-q6c-c7k-q7c-c8k-c9k-x11k.4712660/) | DISCOVERED | 004, 008, 018 | V6C/T6C/P6K/P7K/P8K/C6K/Q6C/C7K/Q7C/C8K/C9K/X11K |
| [TCL 2026 Google TVs](https://xdaforums.com/t/tcl-2026-google-tvs-v6d-t6d-p6l-p7l-p8l-c6l-c7l-q7d-rm7l-c8l-c9l-rm9l-x11l.4775734/) | DISCOVERED | 004, 008, 018 | V6D/T6D/P6L/P7L/P8L/C6L/C7L/Q7D/RM7L/C8L/C9L/RM9L/X11L |
| [TCL official recovery support](https://support.tcl.com/en_US/us-googletv-troubleshooting/how-to-troubleshoot-a-tcl-google-tv-in-recovery-mode) | READ | 018, 076, 077 | Exact-model support-supplied update required. |
| [LineageOS device index](https://lineageos.github.io/lineage_wiki/devices/) | DISCOVERED | 007, 011, 014, 020 | Device-specific Android TV builds; not generic TCL firmware. |
| [Fugueti TV](https://github.com/fugueti/tv) | DISCOVERED_UPSTREAM_UNREAD | 031, 032 | XDA/Reddit developer announcement describes Android 7+ launcher. Source accessibility and publisher still pending. |
| [eARC Volume](https://xdaforums.com/t/app-13-open-source-beta-earc-volume-restore-hdmi-arc-earc-volume-on-wake-numeric-volume-osd.4812123/) | DISCOVERED_API_GATE | 038 | Forum title specifies Android 13+. Current reference API30 incompatible with declared minimum; backport research only. |
| [TV Firewall](https://xdaforums.com/t/app-tv-firewall-block-any-apps-internet-access-and-the-tvs-own-ads-tracking-on-google-tv-android-tv-no-root.4812057/) | DISCOVERED | 050, 068 | Forum announcement; architecture, permissions, privacy and compatibility unverified. |
| [OpenShelf upstream](https://github.com/wingedpanther/openshelf) | DISCOVERED | 040, 109, 110 | Identified as upstream of inspected fork; remote-first GitHub APK discovery. Original upstream not yet reviewed. |
| [OpenShelf inspected fork](https://github.com/MaurizioCasciano/OpenShelf) | README_READ | 040, 069 | GitHub-sourced open-source app distribution; integrity, signatures and publisher checks required. |
| [Android TV Detox](https://github.com/Potowai/android-tv-detox) | README_READ | 053, 108 | MIT metadata, launcher/diagnostic/debloat workflow and agent prompts; no unreviewed package actions. |
| [Accueil](https://github.com/sway-agency/tv) | README_READ | 031, 032, 053 | Launcher, reversible debloat claims and agent documentation; no script executed. |
| [Lounge](https://github.com/Gingerbreadfork/lounge) | DISCOVERED | 031, 032 | Open-source TV launcher research lead. |

Existing assignment counters remain 8 PASS / 11 PARTIAL / 1 HOLD / 110 QUEUED. Links mapped to existing tasks, not additional completed assignments. Source-specific licenses, publisher identity, exact APK hashes, API, ABI and permissions require independent checks. No raw forum posts or operational security procedures copied.
