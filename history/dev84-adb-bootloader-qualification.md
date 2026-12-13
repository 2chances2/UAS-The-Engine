# dev84 qualification — ADB, Shizuku and bootloader
2026-12-13. Proposed engineering procedure; no device execution or unlock performed.
Reference: TCL 75Q750G, MT9615, T615T02, Android 11, project 9889.
Current checkpoint: dev83. Local ADB TCP 5555 previously configured; wireless debugging enabled but TLS port absent; client mDNS unavailable. Shizuku previously started; real boot receipt missing.
## ADB
Use TV Termux and authorized local target 127.0.0.1:5555. Check adb version, connect, get-state and shell id. Read adb_enabled, adb_wifi_enabled, service.adb.tcp.port, service.adb.tls.port, init.svc.adbd and ro.adb.secure. Recover with tcl shizuku, inspect tcl boot diagnose/status/proof. Never disable authentication or expose ADB to WAN. For wireless, use current TV-displayed pairing and connection endpoints separately; no pairing code recorded. Use current official Android platform-tools on external laptop.
## Bootloader qualification
Read ro.oem_unlock_supported, sys.oem_unlock_allowed, ro.boot.flash.locked, ro.boot.vbmeta.device_state, ro.boot.verifiedbootstate, ro.boot.veritymode, ro.boot.slot_suffix and ro.boot.dynamic_partitions. Blank is unknown, not false. Check Developer options for OEM unlocking; do not change it during inventory. Identify documented physical USB device-mode port and recovery route; TV USB host ports are not assumed to support fastboot. Obtain exact signed factory recovery package from TCL and establish independent recovery before entering bootloader. Only if compatible fastboot transport and OEM unlock support are established, qualify fastboot getvar unlocked and fastboot flashing get_unlock_ability. Standard unlock may erase data and affect DRM. No flash, unlock, relock or reboot at this checkpoint. No verified model-specific unlock method established.
## Sources
https://developer.android.com/tools/adb
https://shizuku.rikka.app/guide/setup/
https://source.android.com/docs/core/architecture/bootloader/locking_unlocking
https://support.tcl.com/en_US/how-to-troubleshoot-a-tcl-google-tv-in-recovery-mode
https://faserf.github.io/TCL-Discussion-Telegram/chipsets/ (community platform reference, not unlock proof)
