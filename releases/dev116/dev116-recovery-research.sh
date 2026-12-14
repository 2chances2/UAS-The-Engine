#!/data/data/com.termux/files/usr/bin/bash
set -u
D="$HOME/dev116-report-stage"
mkdir -p "$D" || exit 1
R="$D/dev116-recovery-research-$(date +%Y%m%d-%H%M%S).txt"
A=127.0.0.1:5555
run(){ printf '\n--- %s ---\n' "$1"; shift; timeout 8 "$@" 2>&1; printf 'exit=%s\n' "$?"; }
{
echo 'UAS DEV116 | read-only qualification | no reboot, install or partition writes'
date -Iseconds
run '1. prior evidence files' bash -c 'ls -lt /sdcard/Download/TCL/dev11* 2>/dev/null | head -25'
run '2. local boot ID' cat /proc/sys/kernel/random/boot_id
run '3. ADB version' adb version
run '4. ADB transport' adb devices -l
run '5. fastboot version' fastboot --version
run '6. fastboot transport' fastboot devices
run '7. shell identity' adb -s "$A" shell id
run '8. hardware and firmware' adb -s "$A" shell 'for p in ro.product.model ro.product.device ro.product.board ro.board.platform ro.build.fingerprint ro.build.display.id ro.build.version.release ro.build.version.sdk ro.boot.hardware; do echo "$p=$(getprop "$p")"; done'
run '9. boot reason and state' adb -s "$A" shell 'for p in sys.boot.reason ro.boot.bootreason sys.boot_completed ro.bootmode ro.boot.verifiedbootstate ro.boot.flash.locked ro.boot.vbmeta.device_state; do echo "$p=$(getprop "$p")"; done'
run '10. ADB boot ID' adb -s "$A" shell cat /proc/sys/kernel/random/boot_id
run '11. uptime' adb -s "$A" shell uptime
run '12. Shizuku process' adb -s "$A" shell 'ps -A | grep -i shizuku'
run '13. recovery related packages' adb -s "$A" shell 'pm list packages | grep -Ei "reboot|recovery|shizuku|tsuyu|tvpilot|omni|termux|update"'
run '14. available power interface' adb -s "$A" shell 'svc power'
run '15. recovery service names' adb -s "$A" shell 'service list | grep -Ei "recovery|power|update"'
run '16. Termux boot hooks' bash -c 'ls -l "$HOME/.termux/boot" 2>/dev/null'
run '17. display state' adb -s "$A" shell 'dumpsys power | grep -E "mWakefulness=|Display Power: state="'
run '18. foreground activity' adb -s "$A" shell 'dumpsys activity activities | grep -E "mResumedActivity|topResumedActivity" | head -5'
echo '19. source research candidates: RebootNya (Shizuku), OmniShizuku (TV), TVPilot (TV), Tsuyu (alternative service); not installed or certified.'
echo '20. disposition: stock recovery visual proof pending; external transport not established; no automatic reboot.'
} > "$R" 2>&1
sha256sum "$R" > "$R.sha256"
cat "$R"; cat "$R.sha256"
