# UAS master checkpoint — 2026-12-13
## Device and current release
Reference TCL 75Q750G (Q7, North America), project 9889, TCL-NA-MT9615-S1, firmware V8-T615T02-LF1V305.000880, TV+ OS V5.2.0, Android 11/API 30. Preserve 1080p/60 UI and native 4K media, HDR, Dolby, HDMI, remote and DRM paths.
Latest physical controller: v0.8.3, run 20261213-120339-sMYeT8, 12:03:39–12:05:05 local. SHA-256 58e77e3a43071bc350c5aa8ceded1eef6c81eb61e91c511b6d4258ab4b78aaf1. Previous physical checkpoint dev78, same kernel boot. dev79–82 merged into dev83, not independently device-tested.
## State
27 PASS / 37 PARTIAL / 1 HOLD, total 65; zero failures/skips. Local TCP ADB 5555 configured, daemon running and authorized shell observed. Wireless debugging enabled, but TLS listener not reported; client mDNS unsupported. Shizuku native starter recovered PID 18535 in dev78; live server detected in dev83. App-level functional authorization pending. Termux:Boot hook registered and both Termux packages allowed vendor auto-start; actual automatic boot delivery not proven. Do not claim persistence.
## Next release
dev84 proposed, not implemented or tested. First revalidate local ADB, Shizuku health, wireless TLS and real boot evidence. No forced pairing, automatic reboot, clock changes, swap activation, flash, unlock or system APK replacement.
## Commands
On reference TV Termux: tcl ai status; tcl adb; tcl shizuku; tcl boot diagnose; tcl boot autostart; tcl boot repair; tcl boot status; tcl boot proof; tcl queue status; tcl factory status. Use the real kernel boot ID and automatic receipt after an operator-authorized reboot.
## Continuation rule
Read master state, changelog and release history first. Revalidate the reference model, dependencies and current device state. Keep existing releases immutable; record evidence, observed versus expected outcomes, blockers and rollback. Max 3 passes, 2 attempts for repair tasks, retry only when state changes. A production gate requires actual regression and recovery proof.
