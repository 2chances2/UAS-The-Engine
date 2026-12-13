#!/usr/bin/env bash
# TCL toolkit bundle v0.4.1 / debloat v1.8.3
set -euo pipefail
umask 077
base="$HOME/TCL-Toolkit"
mkdir -p "$base"
d=$(mktemp -d "$base/bundle-XXXXXX")
cat > "$d/g05.sh" <<'END_TCL_G05_SH'
#!/usr/bin/env bash
# TCL G05 PORT v0.3.0 - read-only device qualification
# Writes reports only; never reads raw partitions, private keys or app data.
set -u -o pipefail
umask 077
PULL=0
case "${1:-}" in "") ;; --drivers) PULL=1;; *) echo "Usage: bash g05.sh [--drivers]"; exit 2;; esac
[[ $# -le 1 ]] || exit 2
A=(adb -s 127.0.0.1:5555)
command -v adb >/dev/null || { echo 'ADB unavailable'; exit 1; }
adb connect 127.0.0.1:5555 || exit 1
[[ $("${A[@]}" get-state 2>/dev/null) == device ]] || exit 1
tv(){ "${A[@]}" shell -n "$@"; }
[[ $(tv getprop ro.product.device | tr -d '\r') == G05 ]] || { echo 'Not G05; stop'; exit 1; }
[[ $(tv getprop ro.build.version.incremental | tr -d '\r') == AR71 ]] || { echo 'Not AR71; stop'; exit 1; }
B="$HOME/TCL-Recovery"; mkdir -p "$B" || exit 1
D=$(mktemp -d "$B/G05-$(date +%Y%m%d-%H%M%S)-XXXX") || exit 1
O="/storage/emulated/0/Download/TCL-G05/$(basename "$D")"
L="$D/summary.txt"
log(){ printf '%s\n' "$*" | tee -a "$L"; }
scan(){ local f="$1"; shift; log "Collecting $f"; local rc=0; if command -v timeout >/dev/null; then timeout 45 "${A[@]}" shell -n "$@" > "$D/$f" 2>&1 || rc=$?; else tv "$@" > "$D/$f" 2>&1 || rc=$?; fi; log "  command exit=$rc (inspect output for unavailable/denied data)"; }
log 'TCL PORT v0.3.0 - NO FLASH / NO REBOOT / NO RAW PARTITIONS'
log '[1/9] Board, kernel, ABI and verified boot'
scan board.txt 'for p in ro.product.device ro.product.board ro.board.platform ro.hardware ro.boot.hardware ro.build.display.id ro.build.version.incremental ro.build.version.release ro.build.version.sdk ro.build.version.security_patch ro.product.first_api_level ro.vendor.api_level ro.product.cpu.abilist ro.product.cpu.abilist32 ro.product.cpu.abilist64 ro.zygote ro.vndk.version ro.vndk.lite ro.treble.enabled ro.bootloader ro.boot.vbmeta.device_state ro.boot.verifiedbootstate ro.boot.veritymode ro.boot.flash.locked ro.oem_unlock_supported ro.boot.slot_suffix ro.build.ab_update ro.boot.dynamic_partitions ro.boot.avb_version; do printf "%s=" "$p"; getprop "$p"; done; uname -a; ls -l /dev/binder /dev/hwbinder /dev/vndbinder 2>/dev/null; if [ -r /proc/config.gz ]; then zcat /proc/config.gz | grep -E "^CONFIG_(ARM64|ARM|COMPAT|ANDROID_BINDER|BLK_DEV_DM|DM_VERITY|IKCONFIG|MODULES)"; fi; cat /proc/meminfo; df -k /data /system /vendor /product /system_ext 2>/dev/null'
scan binder-abi.txt 'uname -m; for f in /system/bin/app_process32 /system/bin/app_process64 /system/bin/linker /system/bin/linker64 /vendor/bin/hw/android.hardware.graphics.composer@2.4-service; do if [ -r "$f" ]; then echo "=== ELF $f (first 20 bytes) ==="; od -An -tx1 -N20 "$f"; fi; done; if [ -r /proc/config.gz ]; then zcat /proc/config.gz | grep -E "^(CONFIG_(ARM64|ARM|COMPAT|ANDROID_BINDER_IPC_32BIT|ANDROID_BINDER_IPC|ANDROID_BINDERFS|ANDROID_BINDER_DEVICES)=|# CONFIG_(ARM64|ARM|COMPAT|ANDROID_BINDER_IPC_32BIT|ANDROID_BINDER_IPC|ANDROID_BINDERFS) is not set)"; else echo "Kernel config unavailable; Binder bitness not established"; fi; for k in ro.product.cpu.abi ro.product.cpu.abilist ro.product.cpu.abilist64 ro.vendor.product.cpu.abilist ro.zygote ro.vndk.version ro.vndk.lite ro.product.first_api_level ro.vendor.build.version.sdk ro.oem_unlock_supported sys.oem_unlock_allowed ro.boot.flash.locked ro.boot.vbmeta.device_state; do printf "%s=" "$k"; getprop "$k"; done; cat /proc/mounts | grep -E " /system | /vendor | /odm | /product | /system_ext | / "'
scan load-thermal.txt 'cat /proc/loadavg; cat /proc/swaps; ps -A -T -o PID,TID,STAT,NAME 2>&1; dumpsys thermalservice; for f in /sys/devices/system/cpu/cpu*/cpufreq/scaling_available_frequencies /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do if [ -r "$f" ]; then echo "$f"; cat "$f"; fi; done'
log '[2/9] Partition names and DSU capability (no partition reads)'
scan boot.txt 'ls -l /dev/block/by-name /dev/block/bootdevice/by-name 2>/dev/null; command -v bootctl; if command -v bootctl >/dev/null; then bootctl get-number-slots; bootctl get-current-slot; fi; pm list features | grep -iE "dynamic|leanback|television|vulkan"; service list | grep -iE "dynamic|gsi|boot|oem_lock"; ls -l /system/bin/gsid /system/bin/gsi_tool /system/bin/fastbootd /system/bin/recovery /vendor/bin/fastbootd 2>/dev/null; getprop ro.gsid.image_running; ls -l /avb /system/etc/security/avb /vendor/etc/security/avb 2>/dev/null; command -v lpdump; if command -v lpdump >/dev/null; then lpdump; fi'
log '[3/9] VINTF declarations and HAL inventory'
scan vintf.txt 'for d in /system/etc/vintf /vendor/etc/vintf /odm/etc/vintf /product/etc/vintf /system_ext/etc/vintf; do if [ -d "$d" ]; then find "$d" -type f -name "*.xml" | sort | while IFS= read -r f; do echo "=== $f ==="; cat "$f"; done; fi; done; for f in /vendor/manifest.xml /vendor/compatibility_matrix.xml /odm/manifest.xml; do if [ -r "$f" ]; then echo "=== $f ==="; cat "$f"; fi; done'
scan hal.txt 'lshal; service list'
log '[4/9] Driver inventory (names only, no proprietary binaries copied)'
scan drivers.txt 'for d in /vendor/lib/hw /vendor/lib64/hw /odm/lib/hw /odm/lib64/hw /vendor/bin/hw /odm/bin/hw /vendor/lib/modules /odm/lib/modules /vendor/firmware /odm/firmware /vendor/etc/init /odm/etc/init; do if [ -d "$d" ]; then echo "=== $d ==="; find "$d" -type f | sort; fi; done; ls -ld /vendor/lib /vendor/lib64 /odm/lib /odm/lib64; cat /proc/modules 2>/dev/null'
log '[5/9] Media codecs and audio/video capabilities'
scan codecs.txt 'for d in /system/etc /vendor/etc /odm/etc /product/etc; do for f in "$d"/media_codecs*.xml "$d"/media_profiles*.xml "$d"/audio_policy_configuration*.xml "$d"/audio_policy_volumes*.xml; do if [ -r "$f" ]; then echo "=== $f ==="; cat "$f"; fi; done; done; service list | grep -iE "media|audio|drm|hdmi|tv_input"; lshal | grep -iE "media|audio|drm|hdmi|tv|graphics"'
scan display.txt 'wm size; wm density; dumpsys display'
# Filter compositor dump to avoid collecting active content/app layer names.
scan gpu.txt 'dumpsys SurfaceFlinger | grep -iE "GLES:|EGL implementation|curTimingWidth|panelWidth|display region|1920 x 1080 @|3840 x 2160 @|HWC Support:|refresh-rate|FramebufferSurface:|RenderEngine supports protected context"'
log '[6/9] Remote and input maps (no live keystroke recording)'
scan remote.txt 'for d in /system/usr/keylayout /vendor/usr/keylayout /odm/usr/keylayout /product/usr/keylayout /system_ext/usr/keylayout; do for f in "$d"/*.kl; do if [ -r "$f" ]; then echo "=== $f ==="; cat "$f"; fi; done; done; getevent -lp 2>&1'
log '[7/9] Package and media service availability (not playback tests)'
scan packages.txt 'pm list packages -s; echo ===USER_APPS===; pm list packages -3; echo ===DISABLED===; pm list packages -d'
scan media-services.txt 'ps -A | grep -iE "drm|widevine|dolby|hdcp|netflix|airplay|mediashell|media.codec|audio|hdmi|tvinput|remote|bluetooth"'
log '[8/9] Hash readable static driver binaries and configuration'
# Only fixed code/config directories; never hash or read device provisioning stores.
scan static-sha256.txt 'for d in /vendor/lib/hw /vendor/lib64/hw /odm/lib/hw /odm/lib64/hw /vendor/bin/hw /odm/bin/hw /vendor/etc/vintf /odm/etc/vintf; do if [ -d "$d" ]; then find "$d" -type f | sort | while IFS= read -r f; do sha256sum "$f"; done; fi; done'
log '[9/9] Export and local report integrity'
if [[ "$PULL" = 1 ]]; then
  log 'Static driver archive requested. No raw partitions, provisioning stores, app data, or DRM keys are selected.'
  # Archive known static code/config directories only. No dereference of symlinks.
  # Directly create on shared storage to avoid storing two copies on the TV.
  tv mkdir -p "$O" || exit 1
  log 'Measuring storage and collecting static driver files; reserve is 2 GiB plus 128 MiB overhead.'
  tv "cd / || exit 1; set --; for x in vendor/lib vendor/lib64 vendor/bin/hw vendor/etc/vintf vendor/etc/init vendor/usr/keylayout odm/lib odm/lib64 odm/bin/hw odm/etc/vintf odm/etc/init odm/usr/keylayout system/etc/vintf system_ext/etc/vintf product/etc/vintf; do [ ! -d \"\$x\" ] || set -- \"\$@\" \"\$x\"; done; [ \"\$#\" -gt 0 ] || exit 2; du -sk \"\$@\" > '$O/driver-sizes.txt' || exit 3; n=\$(awk '{s+=\$1} END{print s+0}' '$O/driver-sizes.txt'); f=\$(df -k /data | tail -n 1 | awk '{print \$4}'); case \"\$f\" in ''|*[!0-9]*) exit 4;; esac; echo required_kib=\$n free_kib=\$f; [ \"\$f\" -ge \"\$((n+2228224))\" ] || { echo 'Insufficient storage'; exit 5; }; tar -cf '$O/drivers.tar.partial' \"\$@\" > '$O/driver-tar.log' 2>&1 || { echo 'Archive incomplete; see driver-tar.log'; exit 6; }; tar -tf '$O/drivers.tar.partial' > '$O/driver-contents.txt' || exit 7; mv '$O/drivers.tar.partial' '$O/drivers.tar' || exit 8; cd '$O' && sha256sum drivers.tar > drivers.sha256 && sha256sum -c drivers.sha256" > "$D/driver-export.txt" 2>&1
  rc=$?
  cat "$D/driver-export.txt" | tee -a "$L"
  if [[ "$rc" != 0 ]]; then log "DRIVER ARCHIVE NOT QUALIFIED (exit=$rc); diagnostic export continues. Do not use partial archive."; else log 'Static driver archive created and checksum verified on TV. Transfer to Linux and recheck drivers.sha256.'; fi
else
  log 'Static binary archive not requested; rerun with --drivers to copy code/config files.'
fi
log 'Playback, DRM security level, remote function, DSU trusted keys and recovery remain UNTESTED.'
log 'No device partition, boot setting, application state or security policy was changed.'
log "Local reports: $D"
log "Export destination: $O"
(cd "$D" && sha256sum ./*.txt > SHA256SUMS && sha256sum -c SHA256SUMS) || { echo 'Local checksum failed'; exit 1; }
tv mkdir -p "$O" || { echo 'Export directory failed; local reports retained'; exit 1; }
for F in "$D"/*; do "${A[@]}" push "$F" "$O/" || { echo "Export failed; local reports retained: $D"; exit 1; }; done
if tv "cd '$O' && sha256sum -c SHA256SUMS"; then echo 'Export checksums verified'; else echo 'WARNING: export checksum verification failed or tool unavailable'; exit 1; fi
printf 'COMPLETE: %s\n' "$O"
END_TCL_G05_SH
printf "%s  %s\n" "6fa5ab3170addbe9c47494099689f2eb3321792c3124a47ebcb6c0a888ea4daa" "g05.sh" >> "$d/SHA256SUMS"
cat > "$d/port.sh" <<'END_TCL_PORT_SH'
#!/usr/bin/env bash
# TCL G05 PORT v0.1.0 - read-only device qualification
# Writes reports only; never reads raw partitions, private keys or app data.
set -u -o pipefail
umask 077
A=(adb -s 127.0.0.1:5555)
command -v adb >/dev/null || { echo 'ADB unavailable'; exit 1; }
adb connect 127.0.0.1:5555 || exit 1
[[ $("${A[@]}" get-state 2>/dev/null) == device ]] || exit 1
tv(){ "${A[@]}" shell -n "$@"; }
[[ $(tv getprop ro.product.device | tr -d '\r') == G05 ]] || { echo 'Not G05; stop'; exit 1; }
[[ $(tv getprop ro.build.version.incremental | tr -d '\r') == AR71 ]] || { echo 'Not AR71; stop'; exit 1; }
B="$HOME/TCL-Recovery"; mkdir -p "$B" || exit 1
D=$(mktemp -d "$B/PORT-$(date +%Y%m%d-%H%M%S)-XXXX") || exit 1
O="/storage/emulated/0/Download/TCL-Port/$(basename "$D")"
L="$D/summary.txt"
log(){ printf '%s\n' "$*" | tee -a "$L"; }
scan(){ local f="$1"; shift; log "Collecting $f"; local rc=0; if command -v timeout >/dev/null; then timeout 45 "${A[@]}" shell -n "$@" > "$D/$f" 2>&1 || rc=$?; else tv "$@" > "$D/$f" 2>&1 || rc=$?; fi; log "  command exit=$rc (inspect output for unavailable/denied data)"; }
log 'TCL PORT v0.1.0 - NO FLASH / NO REBOOT / NO RAW PARTITIONS'
log '[1/9] Board, kernel, ABI and verified boot'
scan board.txt 'for p in ro.product.device ro.product.board ro.board.platform ro.hardware ro.boot.hardware ro.build.display.id ro.build.version.incremental ro.build.version.release ro.build.version.sdk ro.build.version.security_patch ro.product.first_api_level ro.vendor.api_level ro.product.cpu.abilist ro.product.cpu.abilist32 ro.product.cpu.abilist64 ro.zygote ro.vndk.version ro.vndk.lite ro.treble.enabled ro.bootloader ro.boot.vbmeta.device_state ro.boot.verifiedbootstate ro.boot.veritymode ro.boot.flash.locked ro.oem_unlock_supported ro.boot.slot_suffix ro.build.ab_update ro.boot.dynamic_partitions ro.boot.avb_version; do printf "%s=" "$p"; getprop "$p"; done; uname -a; ls -l /dev/binder /dev/hwbinder /dev/vndbinder 2>/dev/null; if [ -r /proc/config.gz ]; then zcat /proc/config.gz | grep -E "^CONFIG_(ARM64|ARM|COMPAT|ANDROID_BINDER|BLK_DEV_DM|DM_VERITY|IKCONFIG|MODULES)"; fi; cat /proc/meminfo; df -k /data /system /vendor /product /system_ext 2>/dev/null'
log '[2/9] Partition names and DSU capability (no partition reads)'
scan boot.txt 'ls -l /dev/block/by-name /dev/block/bootdevice/by-name 2>/dev/null; command -v bootctl; if command -v bootctl >/dev/null; then bootctl get-number-slots; bootctl get-current-slot; fi; pm list features | grep -iE "dynamic|leanback|television|vulkan"; service list | grep -iE "dynamic|gsi|boot|oem_lock"; ls -l /system/bin/gsid /system/bin/gsi_tool /system/bin/fastbootd /system/bin/recovery /vendor/bin/fastbootd 2>/dev/null; getprop ro.gsid.image_running; ls -l /avb /system/etc/security/avb /vendor/etc/security/avb 2>/dev/null; command -v lpdump; if command -v lpdump >/dev/null; then lpdump; fi'
log '[3/9] VINTF declarations and HAL inventory'
scan vintf.txt 'for d in /system/etc/vintf /vendor/etc/vintf /odm/etc/vintf /product/etc/vintf /system_ext/etc/vintf; do if [ -d "$d" ]; then find "$d" -type f -name "*.xml" | sort | while IFS= read -r f; do echo "=== $f ==="; cat "$f"; done; fi; done; for f in /vendor/manifest.xml /vendor/compatibility_matrix.xml /odm/manifest.xml; do if [ -r "$f" ]; then echo "=== $f ==="; cat "$f"; fi; done'
scan hal.txt 'lshal; service list'
log '[4/9] Driver inventory (names only, no proprietary binaries copied)'
scan drivers.txt 'for d in /vendor/lib/hw /vendor/lib64/hw /odm/lib/hw /odm/lib64/hw /vendor/bin/hw /odm/bin/hw /vendor/lib/modules /odm/lib/modules /vendor/firmware /odm/firmware /vendor/etc/init /odm/etc/init; do if [ -d "$d" ]; then echo "=== $d ==="; find "$d" -type f | sort; fi; done; ls -ld /vendor/lib /vendor/lib64 /odm/lib /odm/lib64; cat /proc/modules 2>/dev/null'
log '[5/9] Media codecs and audio/video capabilities'
scan codecs.txt 'for d in /system/etc /vendor/etc /odm/etc /product/etc; do for f in "$d"/media_codecs*.xml "$d"/media_profiles*.xml "$d"/audio_policy_configuration*.xml "$d"/audio_policy_volumes*.xml; do if [ -r "$f" ]; then echo "=== $f ==="; cat "$f"; fi; done; done; service list | grep -iE "media|audio|drm|hdmi|tv_input"; lshal | grep -iE "media|audio|drm|hdmi|tv|graphics"'
scan display.txt 'wm size; wm density; dumpsys display'
# Filter compositor dump to avoid collecting active content/app layer names.
scan gpu.txt 'dumpsys SurfaceFlinger | grep -iE "GLES:|EGL implementation|curTimingWidth|panelWidth|display region|1920 x 1080 @|3840 x 2160 @|HWC Support:|refresh-rate|FramebufferSurface:|RenderEngine supports protected context"'
log '[6/9] Remote and input maps (no live keystroke recording)'
scan remote.txt 'for d in /system/usr/keylayout /vendor/usr/keylayout /odm/usr/keylayout /product/usr/keylayout /system_ext/usr/keylayout; do for f in "$d"/*.kl; do if [ -r "$f" ]; then echo "=== $f ==="; cat "$f"; fi; done; done; getevent -lp 2>&1'
log '[7/9] Package and media service availability (not playback tests)'
scan packages.txt 'pm list packages -s; echo ===USER_APPS===; pm list packages -3; echo ===DISABLED===; pm list packages -d'
scan media-services.txt 'ps -A | grep -iE "drm|widevine|dolby|hdcp|netflix|airplay|mediashell|media.codec|audio|hdmi|tvinput|remote|bluetooth"'
log '[8/9] Hash readable static driver binaries and configuration'
# Only fixed code/config directories; never hash or read device provisioning stores.
scan static-sha256.txt 'for d in /vendor/lib/hw /vendor/lib64/hw /odm/lib/hw /odm/lib64/hw /vendor/bin/hw /odm/bin/hw /vendor/etc/vintf /odm/etc/vintf; do if [ -d "$d" ]; then find "$d" -type f | sort | while IFS= read -r f; do sha256sum "$f"; done; fi; done'
log '[9/9] Export and local report integrity'
log 'Playback, DRM security level, remote function, DSU trusted keys and recovery remain UNTESTED.'
log 'No device partition, boot setting, application state or security policy was changed.'
log "Local reports: $D"
log "Export destination: $O"
(cd "$D" && sha256sum ./*.txt > SHA256SUMS && sha256sum -c SHA256SUMS) || { echo 'Local checksum failed'; exit 1; }
tv mkdir -p "$O" || { echo 'Export directory failed; local reports retained'; exit 1; }
for F in "$D"/*; do "${A[@]}" push "$F" "$O/" || { echo "Export failed; local reports retained: $D"; exit 1; }; done
if tv "cd '$O' && sha256sum -c SHA256SUMS"; then echo 'Export checksums verified'; else echo 'WARNING: export checksum verification failed or tool unavailable'; exit 1; fi
printf 'COMPLETE: %s\n' "$O"
END_TCL_PORT_SH
printf "%s  %s\n" "d397e756a3144bb0ce27354f2373d8ea36affa14081789d7c550272c9a2ce653" "port.sh" >> "$d/SHA256SUMS"
cat > "$d/upg41.sh" <<'END_TCL_UPG41_SH'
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
END_TCL_UPG41_SH
printf "%s  %s\n" "9876d6579e617efabad499177efe99b0962baf24195c049dbebbf8baf41eac14" "upg41.sh" >> "$d/SHA256SUMS"
cat > "$d/t183.sh" <<'END_TCL_T183_SH'
#!/usr/bin/env bash
# TCL Advanced Debloat v1.8.3 / file edition
set -Eeuo pipefail
A=(adb -s 127.0.0.1:5555)
tv(){ "${A[@]}" shell -n "$@"; }
clean(){ tr -d '\r'; }
adb connect 127.0.0.1:5555
[[ $("${A[@]}" get-state) == device ]]
[[ $(tv getprop ro.product.device | clean) == G05 ]]
[[ $(tv getprop ro.build.version.incremental | clean) == AR71 ]]
[[ $(tv getprop ro.build.version.sdk | clean) == 30 ]]
U=$(tv am get-current-user | clean); [[ $U =~ ^[0-9]+$ ]]
B="$HOME/TCL-Recovery"; mkdir -p "$B"
D=$(mktemp -d "$B/V183-$(date +%Y%m%d-%H%M%S)-XXXX")
O="/storage/emulated/0/Download/TCL-v183/$(basename "$D")"
exec > >(tee -a "$D/run.log") 2>&1
LIST=(com.google.android.katniss com.google.android.tts com.tcl.usercenter com.tcl.dashboard com.tcl.ocean.instructions com.tcl.gallery com.google.android.syncadapters.calendar com.android.printspooler)
ARMED=0
export_reports(){
  local F
  tv mkdir -p "$O" || return 1
  for F in "$D"/*; do "${A[@]}" push "$F" "$O/" >/dev/null || return 1; done
}
rollback(){
  echo 'Attempting rollback of journaled package states'
  { sed '/^exit "\$rc"$/d' "$D/restore.sh"; printf 'exit "$rc"\n'; } | "${A[@]}" shell -T sh
}
finish(){
  local rc=$?
  trap - EXIT
  if (( ARMED )); then rollback || echo 'WARNING: rollback incomplete; use restore.sh'; fi
  if (( rc )); then if [[ -f $D/restore.sh ]] && ! grep -Fxq 'exit "$rc"' "$D/restore.sh"; then printf 'exit "$rc"\n' >> "$D/restore.sh"; fi; echo "FAILED: exit $rc. Local checkpoint: $D"; export_reports || echo 'Export incomplete'; fi
  exit "$rc"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
home(){ tv cmd package resolve-activity --brief --user "$U" -a android.intent.action.MAIN -c android.intent.category.HOME | clean | tail -n 1; }
check(){
  tv pm list packages -e --user "$U" | clean > "$D/enabled-now.txt" || return 1
  local X
  while IFS= read -r X; do grep -Fxq "$X" "$D/enabled-now.txt" || { echo "Protected package changed: $X"; return 1; }; done < "$D/protected-before.txt"
  [[ $(home) == "$H" ]] || { echo 'HOME resolution changed'; return 1; }
}
bench(){
  local T=$1 I
  echo "Benchmark $T: leave TV idle in Termux"
  tv cat /proc/stat > "$D/cpustart-$T.txt"
  : > "$D/ram-$T.txt"
  for I in 1 2 3; do echo "RAM sample $I/3"; tv cat /proc/meminfo >> "$D/ram-$T.txt"; sleep 5; done
  tv cat /proc/stat > "$D/cpuend-$T.txt"
  tv dumpsys meminfo > "$D/memory-$T.txt"
  tv dumpsys cpuinfo > "$D/cpu-$T.txt"
  if ! tv cat /proc/swaps > "$D/swap-$T.txt" 2>&1; then
    echo 'Optional /proc/swaps unavailable; using meminfo swap counters' | tee -a "$D/swap-$T.txt"
    grep -E '^Swap(Total|Free|Cached):' "$D/ram-$T.txt" >> "$D/swap-$T.txt" || true
  fi
  tv dumpsys gfxinfo dev.koolest > "$D/koolest-$T.txt" 2>&1 || echo 'Optional graphics report unavailable'
  tv dumpsys display > "$D/display-$T.txt" 2>&1 || echo 'Optional display report unavailable' 
}
result(){ printf '%s\n' "$*" | tee -a "$D/results.txt"; }
echo '=== TCL ADVANCED DEBLOAT v1.8.3 (file edition) ==='
echo "[1/8] Back up user $U"
tv mkdir -p "$O"
tv pm list packages -e --user "$U" | clean > "$D/enabled-before.txt"
tv pm list packages -d --user "$U" | clean > "$D/disabled-before.txt"
tv pm list packages -U --user "$U" | clean > "$D/uids.txt"
# Do not export full settings databases: they may contain private values.
printf 'rc=0\n' > "$D/restore.sh"
printf '%s\n' "${LIST[@]/#/package:}" > "$D/selected.txt"
grep -Fvx -f "$D/selected.txt" "$D/enabled-before.txt" > "$D/protected-before.txt"
grep -Fxq package:dev.koolest "$D/enabled-before.txt"
grep -Fxq package:com.tcl.system.server "$D/enabled-before.txt"
H=$(home); [[ $H == dev.koolest/* ]]; printf '%s\n' "$H" > "$D/home-before.txt"
ln -sfn "$D" "$B/latest-v183"
"${A[@]}" push "$D/restore.sh" "$O/restore.sh" >/dev/null
: > "$D/results.txt"
echo '[2/8] Baseline'; bench before
ACC=$(tv settings --user "$U" get secure enabled_accessibility_services | clean)
TTS=$(tv settings --user "$U" get secure tts_default_synth | clean)
tv cmd package query-services --brief --user "$U" -a android.intent.action.TTS_SERVICE > "$D/tts-engines.txt" 2>&1 || true
# Bindings and permissions are screening signals, not proof of no dependencies.
echo '[3/8] Dependency screening and package changes'; ARMED=1
for P in "${LIST[@]}"; do
  echo "Review: $P"; WHY=''
  if ! grep -Fxq "package:$P" "$D/enabled-before.txt"; then result "SKIP $P: absent/already disabled"; continue; fi
  if ! tv dumpsys package "$P" | clean > "$D/pkg-$P.txt"; then result "SKIP $P: package inspection failed"; continue; fi
  if ! tv dumpsys activity services "$P" > "$D/services-$P.txt" 2>&1; then result "SKIP $P: service inspection failed"; continue; fi
  ID=$(awk -v p="package:$P" '$1==p && $2 ~ /^uid:[0-9]+$/ {sub(/^uid:/,"",$2); print $2}' "$D/uids.txt")
  if ! [[ $ID =~ ^[0-9]+$ ]]; then WHY='unknown UID'; elif (( ID % 100000 < 10000 )); then WHY='system UID'; elif [[ $(grep -c " uid:$ID$" "$D/uids.txt") != 1 ]]; then WHY='shared UID'; fi
  if [[ -z $WHY ]] && grep -qiE 'TV_INPUT_HARDWARE|BIND_TV_INPUT|BIND_DEVICE_ADMIN' "$D/pkg-$P.txt"; then WHY='TV input or administration dependency'; fi
  if [[ -z $WHY ]] && grep -iE 'Client AppBindRecord|ConnectionRecord|client=|binding=' "$D/services-$P.txt" | grep -iE 'dev\.koolest|com\.tcl\.system\.server|com\.tcl\.tvinput|com\.android\.systemui|com\.tcl\.settings|com\.google\.android\.tv\.remote\.service' >/dev/null; then WHY='active protected service binding'; fi
  if [[ -z $WHY && $ACC == *"$P/"* ]]; then WHY='active accessibility service'; fi
  if [[ -z $WHY && $P == com.google.android.tts ]]; then
    if [[ -n $ACC && $ACC != null ]]; then WHY='accessibility active';
    elif [[ -z $TTS || $TTS == null || $TTS == "$P" ]]; then WHY='no confirmed alternate default TTS';
    elif ! grep -Fq "$TTS/" "$D/tts-engines.txt" || ! grep -Fxq "package:$TTS" "$D/enabled-before.txt"; then WHY='alternate engine not verified'; fi
  fi
  if [[ -n $WHY ]]; then result "SKIP $P: $WHY"; continue; fi
  S=$(sed -nE "s/^[[:space:]]*User $U:.*[[:space:]]enabled=([01])([[:space:]].*)?$/\1/p" "$D/pkg-$P.txt" | sed -n '1p')
  case $S in 0) R=default-state;; 1) R=enable;; *) result "SKIP $P: unknown original state"; continue;; esac
  printf 'pm %s --user %s %s || rc=1\n' "$R" "$U" "$P" >> "$D/restore.sh"
  # Keep the exported rollback journal current BEFORE the mutation.
  { cat "$D/restore.sh"; printf 'exit "$rc"\n'; } > "$D/rollback.tmp"
  "${A[@]}" push "$D/rollback.tmp" "$O/restore.sh" >/dev/null
  if tv pm disable-user --user "$U" "$P" && tv pm list packages -d --user "$U" | clean | grep -Fx "package:$P"; then
    check || exit 1; result "DISABLED $P"
  else
    tv pm "$R" --user "$U" "$P"; check || exit 1; result "SKIP $P: disable rejected"
  fi
done
printf 'exit "$rc"\n' >> "$D/restore.sh"; rm -f "$D/rollback.tmp"
echo '[4/8] Stabilization'; sleep 20
check
 echo '[5/8] Final benchmark'; bench after
check
tv pm list packages -d --user "$U" | clean > "$D/disabled-after.txt"
tv pm list packages -e --user "$U" | clean > "$D/enabled-after.txt"
home > "$D/home-after.txt"
{ tv wm size; tv wm density; } > "$D/display-state.txt"
echo '[6/8] Summary'
{
  echo 'TCL v1.8.3 file edition'; echo "User: $U"
  for T in before after; do
    echo "=== $T ==="
    grep -E 'Total RAM:|Free RAM:|Used RAM:|ZRAM:' "$D/memory-$T.txt" || true
    awk '/^MemAvailable:/{s+=$2;n++} END{if(n)printf "Mean MemAvailable: %.1f MiB\n",s/n/1024}' "$D/ram-$T.txt"
    awk 'FNR==1 && $1=="cpu" {t=0;for(i=2;i<=9;i++)t+=$i;a=$5+$6;if(NR==1){b=t;c=a}else if(t>b)printf "Interval CPU busy: %.1f%%\n",100*(1-(a-c)/(t-b))}' "$D/cpustart-$T.txt" "$D/cpuend-$T.txt"
    grep -E 'Total frames rendered:|Janky frames:|Pipeline=' "$D/koolest-$T.txt" || true
  done
  echo 'Graphics counters are cumulative; no fresh navigation benchmark implied.'
  cat "$D/results.txt"
  echo 'Final newly disabled selected packages:'
  for P in "${LIST[@]}"; do if grep -Fxq "package:$P" "$D/enabled-before.txt" && grep -Fxq "package:$P" "$D/disabled-after.txt"; then echo "$P"; fi; done
} | tee "$D/summary.txt"
echo '[7/8] Export'; export_reports
ARMED=0
echo "[8/8] COMPLETE: $O"; echo "Recovery: $D/restore.sh"; echo 'No reboot or firmware changes.'
"${A[@]}" push "$D/run.log" "$O/run.log" >/dev/null
END_TCL_T183_SH
printf "%s  %s\n" "9fc41a43f5df64e0f88303e98bab1ebf36bb2cfbbfc553b025ff397f59624993" "t183.sh" >> "$d/SHA256SUMS"
(cd "$d" && sha256sum -c SHA256SUMS)
for f in "$d"/*.sh; do bash -n "$f"; done
case "${1:-help}" in
  scan) bash "$d/g05.sh" ;;
  drivers) bash "$d/g05.sh" --drivers ;;
  port) bash "$d/port.sh" ;;
  upgrade) bash "$d/upg41.sh" scan "${2:-127.0.0.1:5555}" ;;
  debloat) bash "$d/t183.sh" ;;
  status) bash "$d/upg41.sh" status ;;
  help) printf '%s\n' 'TCL Toolkit: scan | drivers | port | upgrade [serial] | debloat | status' 'Read-only scans first. debloat explicitly changes selected optional packages. No firmware flashing.' ;;
  *) echo 'Unknown action; use help'; exit 2 ;;
esac
