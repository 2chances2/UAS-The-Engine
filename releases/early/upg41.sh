#!/usr/bin/env bash
# TCL Upgrade Manager v0.4.1 / parent v0.4.0
# Read-only TV preflight and offline artifact intake. No deployment implementation.
set -euo pipefail
VERSION=0.4.1
BASE=${TCL_UPGRADE_HOME:-"$HOME/TCL-Upgrade"}
SELF=$(cd -- "$(dirname -- "$0")" && pwd)/$(basename -- "$0")
umask 077
mkdir -p "$BASE" "$BASE/intake" "$BASE/scans"
fail(){ printf 'ERROR: %s\n' "$*" >&2; exit 1; }
need(){ command -v "$1" >/dev/null || fail "Missing $1"; }
newdir(){ mktemp -d "$1/$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX"; }
status(){
  printf 'TCL Upgrade Manager %s\nParent: v0.4.0\nWorkspace: %s\n' "$VERSION" "$BASE"
  printf 'Deployment: HOLD (no flash, unlock, reboot or DSU installation implemented)\n'
  printf 'Target: G05 / AR71 / Android 14 TV / 1080p UI / factory 4K media\n'
  for f in "$BASE"/latest-scan "$BASE"/latest-stock "$BASE"/latest-gsi; do
    if [[ -f "$f" ]]; then printf '%s: %s\n' "$(basename "$f")" "$(cat "$f")"; else printf '%s: pending\n' "$(basename "$f")"; fi
  done
}
scan(){
  need adb; need sha256sum
  local serial=${1:-127.0.0.1:5555} d p board fw state
  local -a a=(adb -s "$serial")
  if [[ "$serial" == *:* ]]; then adb connect "$serial"; fi
  [[ $("${a[@]}" get-state 2>/dev/null) == device ]] || fail 'ADB connection not authorized or unavailable'
  tv(){ "${a[@]}" shell -n "$@"; }
  board=$(tv getprop ro.product.device | tr -d '\r')
  fw=$(tv getprop ro.build.version.incremental | tr -d '\r')
  [[ "$board" == G05 && "$fw" == AR71 ]] || fail "Unexpected board/firmware: $board / $fw"
  d=$(newdir "$BASE/scans")
  printf '[1/5] Platform and boot policy\n'
  for p in ro.product.device ro.product.board ro.board.platform ro.hardware ro.build.version.incremental ro.build.version.sdk ro.product.cpu.abilist ro.product.cpu.abilist64 ro.zygote ro.vndk.version ro.treble.enabled ro.bootloader ro.boot.flash.locked ro.boot.vbmeta.device_state ro.boot.verifiedbootstate ro.boot.veritymode ro.boot.slot_suffix ro.boot.dynamic_partitions ro.build.ab_update ro.oem_unlock_supported sys.oem_unlock_allowed ro.gsid.image_running; do printf '%s=' "$p"; tv getprop "$p" | tr -d '\r'; done > "$d/platform.txt"
  capture(){ local name=$1; shift; if tv "$@" > "$d/$name" 2>&1; then printf 'COLLECTED %s (content not yet validated)\n' "$name"; else printf 'UNAVAILABLE %s\n' "$name"; fi; }
  printf '[2/5] Kernel, storage and DSU\n'
  capture kernel.txt uname -a
  capture kernel-config.txt 'if [ -r /proc/config.gz ]; then zcat /proc/config.gz | grep -E "CONFIG_(64BIT|ARM64|ANDROID_BINDER|COMPAT|MODULES|DM_VERITY)"; else echo UNAVAILABLE; fi'
  capture storage.txt df -k /data /system /vendor
  capture partitions.txt 'ls -l /dev/block/by-name; bootctl get-current-slot; bootctl get-number-slots'
  capture dsu.txt 'pm list features | grep -i dynamic; service list | grep -iE "dynamic|gsi"; ls -l /system/bin/*gsi* /system/etc/security/avb /avb 2>/dev/null'
  printf '[3/5] Hardware and menus\n'
  capture hals.txt lshal
  capture vintf-paths.txt 'ls -lR /vendor/etc/vintf /odm/etc/vintf /system/etc/vintf /product/etc/vintf /system_ext/etc/vintf 2>/dev/null'
  capture keylayouts.txt 'ls -l /vendor/usr/keylayout /odm/usr/keylayout /system/usr/keylayout 2>/dev/null'
  capture packages.txt pm list packages -f
  capture disabled.txt pm list packages -d
  capture protected-packages.txt 'for p in dev.koolest com.tcl.settings com.android.tv.settings com.tcl.system.server com.tcl.tvinput com.tcl.suspension com.tcl.gamebar com.tcl.keyhelp com.tcl.autopair com.tcl.tcl_bt_rcu_service com.tcl.providers.config com.tcl.ttvs com.dolby.android.audio.service; do echo "$p"; pm path "$p"; done'
  printf '[4/5] Performance and display baseline\n'
  capture ram.txt cat /proc/meminfo
  capture load.txt cat /proc/loadavg
  capture display.txt 'wm size; wm density; dumpsys display'
  capture graphics.txt dumpsys gfxinfo dev.koolest
  capture media-config-paths.txt 'ls -l /vendor/etc/media* /odm/etc/media* /vendor/etc/audio* /odm/etc/audio* 2>/dev/null'
  printf '[5/5] Record and hash reports\n'
  printf 'version=%s\nboard=%s\nfirmware=%s\nscan_only=yes\ndeployment=HOLD\n' "$VERSION" "$board" "$fw" > "$d/result.txt"
  (cd "$d" && sha256sum -- *.txt > SHA256SUMS && sha256sum -c SHA256SUMS)
  printf '%s\n' "$d" > "$BASE/latest-scan"
  printf 'Saved: %s\n' "$d"
  local out="/sdcard/Download/TCL-Upgrade/$(basename "$d")" f
  if tv mkdir -p "$out"; then
    for f in "$d"/*; do "${a[@]}" push "$f" "$out/" || fail "Report export incomplete; local reports: $d"; done
    tv "cd '$out' && sha256sum -c SHA256SUMS" || fail "Export checksum verification failed; local reports: $d"
    printf 'Exported: %s\n' "$out"
  else
    fail "Cannot create export folder; local reports: $d"
  fi
  printf 'Reports are diagnostic only; no compatibility or recovery gate is automatically passed.\n'
}
intake(){
  need sha256sum; need wc
  [[ $# -ge 2 && $# -le 4 ]] || fail 'Usage: intake stock|gsi FILE [EXPECTED_SHA256] [SOURCE]'
  local kind=$1 f=$2 expected=${3:-} source=${4:-unspecified} d actual bytes result
  [[ "$kind" == stock || "$kind" == gsi ]] || fail 'Type must be stock or gsi'
  [[ -f "$f" && -r "$f" ]] || fail 'Readable regular input file required'
  [[ -z "$expected" || "$expected" =~ ^[[:xdigit:]]{64}$ ]] || fail 'Invalid expected SHA-256'
  f=$(cd -- "$(dirname -- "$f")" && pwd)/$(basename -- "$f")
  d=$(newdir "$BASE/intake")
  printf 'Hashing original (read-only): %s\n' "$f"
  actual=$(sha256sum < "$f"); actual=${actual%% *}
  bytes=$(wc -c < "$f" | tr -d '[:space:]')
  result=REFERENCE_ONLY
  if [[ -n "$expected" ]]; then if [[ "$actual" == "${expected,,}" ]]; then result=MATCH_SUPPLIED_HASH; else result=HASH_MISMATCH; fi; fi
  printf 'kind=%s\nfile=%s\nbytes=%s\nsha256=%s\nexpected=%s\nsource=%s\nresult=%s\nauthenticity=NOT_ESTABLISHED\ndeployment=HOLD\n' "$kind" "$f" "$bytes" "$actual" "$expected" "$source" "$result" > "$d/intake.txt"
  cat "$d/intake.txt"
  [[ "$result" != HASH_MISMATCH ]] || fail "Hash mismatch; record saved at $d"
  printf '%s\n' "$d" > "$BASE/latest-$kind"
  printf 'Original unchanged. Preserve independent copies. Matching a supplied hash does not establish authenticity.\n'
}
usb(){
  need sha256sum; [[ $# == 1 && -d "$1" && -w "$1" ]] || fail 'Specify existing writable USB mount directory'
  local out; out=$(newdir "$1")
  cp -- "$SELF" "$out/upg.sh"
  cat > "$out/READ-ME.txt" <<'NOTE'
TCL G05 Upgrade Manager v0.4.1 - USB diagnostic workspace ONLY.
This is not a TCL update or recovery image. No firmware is included.
No autorun, flashing, reboot, unlock or DSU installation is implemented.
Run upg.sh with Bash on Linux or Termux. Use status and help first.
Keep this folder separate from official TCL recovery files.
Do not select Apply update from USB for this folder.
NOTE
  (cd "$out" && sha256sum upg.sh READ-ME.txt > SHA256SUMS && sha256sum -c SHA256SUMS)
  printf 'USB workspace: %s\n' "$out"
}
helpmsg(){ cat <<'HELP'
Usage: bash upg.sh COMMAND [arguments]
  status                         Show project and saved checkpoints
  scan [ADB_SERIAL_OR_IP:PORT]    Read-only TV scan (default local 127.0.0.1:5555)
  intake stock FILE [HASH] [SOURCE]  Hash original TCL firmware
  intake gsi FILE [HASH] [SOURCE]    Hash original GSI
  usb EXISTING_MOUNT_DIRECTORY    Create portable diagnostic workspace
  help                           Show commands
No commands change TV settings or packages, install firmware, or unlock/reboot.
On PC use an explicit authorized TV ADB endpoint; do not expose ADB to internet.
HELP
}
case ${1:-status} in status) status;; scan) shift; scan "$@";; intake) shift; intake "$@";; usb) shift; usb "$@";; help|-h|--help) helpmsg;; *) helpmsg; exit 2;; esac
