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
