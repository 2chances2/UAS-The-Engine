#!/usr/bin/env bash
# TCL Unified Controller v0.5.0 | parents G05 0.3.0 / PORT 0.1.0 / UPG 0.4.1 / AV 0.1.0 / Debloat 1.8.3
# Diagnostic consolidation only. No package mutations, reboot, flash, unlock, root or raw partition reads.
set -u -o pipefail
umask 077
MODE=${1:-all}; SERIAL=127.0.0.1:5555; A=(adb -s "$SERIAL")
case "$MODE" in all|scan|drivers|merge|full) ;; *) echo 'Usage: bash one.sh [all|scan|drivers|merge|full]'; echo 'all=scan+legacy reports; full=all+static archive; drivers=scan+static archive; merge=legacy only'; exit 2;; esac
[[ $# -le 1 ]] || exit 2
for c in adb timeout sha256sum mktemp awk grep find; do command -v "$c" >/dev/null || { echo "Missing $c"; exit 1; }; done
adb connect "$SERIAL" || true
[[ $(timeout 12 "${A[@]}" get-state 2>/dev/null) == device ]] || { echo 'STOP: local ADB not authorized or connected'; exit 1; }
tv(){ timeout 60 "${A[@]}" shell -n "$@"; }
prop(){ tv getprop "$1" | tr -d '\r'; }
BOARD=$(prop ro.product.device); FW=$(prop ro.build.version.incremental); SDK=$(prop ro.build.version.sdk)
[[ $BOARD == G05 && $FW == AR71 && $SDK == 30 ]] || { echo "STOP: expected G05 AR71 API30, found $BOARD $FW $SDK"; exit 1; }
U=$(tv am get-current-user | tr -d '\r'); [[ $U =~ ^[0-9]+$ ]] || { echo 'STOP: unknown current user'; exit 1; }
D=$(mktemp -d "$HOME/.tcl-one-XXXXXX") || exit 1
ID=$(date +%Y%m%d-%H%M%S)-${D##*-}; R="$D/report.txt"; O=/sdcard/Download/TCL; DEST="$O/report-$ID.txt"
OK=0; PART=0; BAD=0; N=0; OLD=0; DUP=0; LOST=0
# Retain local working report on interruption/export failure, remove own temp files only after verified export.
trap 'echo "Interrupted; local work: $D"; exit 130' INT
trap 'echo "Interrupted; local work: $D"; exit 143' TERM
say(){ printf '%s\n' "$*"; printf '%s\n' "$*" >> "$R"; }
section(){ printf '\n========== %s ==========\n' "$*" >> "$R"; }
classify(){ local rc=$1 f=$2; if (( rc != 0 )); then if [[ -s $f ]] && grep -qvEi 'permission denied|access denied|not found|not permitted|^error:|^timeout|^unavailable|^$' "$f"; then echo PARTIAL; else echo UNAVAILABLE; fi; elif [[ ! -s $f ]]; then echo UNAVAILABLE; elif grep -qiE 'permission denial|permission denied|access denied|operation not permitted|securityexception|can.t find service|cannot find service|not accessible|^UNAVAILABLE|^.*: not found|^.*: No such file or directory|^.*: failed to|^.*timed out|^.*not supported' "$f"; then echo PARTIAL; else echo COLLECTED; fi; }
# Record stdout/stderr together, with independent timeout for each command; never abort on optional errors.
probe(){ local name=$1 rc=0 status; shift; N=$((N+1)); printf '[%02d] %s ... ' "$N" "$name"; tv "$@" > "$D/probe" 2>&1 || rc=$?; status=$(classify "$rc" "$D/probe"); case $status in COLLECTED) OK=$((OK+1));; PARTIAL) PART=$((PART+1));; *) BAD=$((BAD+1));; esac; printf '%s (exit %s)\n' "$status" "$rc"; section "$N $name"; printf 'status=%s exit=%s\n' "$status" "$rc" >> "$R"; cat "$D/probe" >> "$R"; printf '\n' >> "$R"; }
cat > "$R" <<HEAD
TCL UNIFIED CONTROLLER v0.5.0 | G05 / AR71 / API30 | $ID | user $U
Mode: $MODE. Read-only device diagnostics, except writing reports and optional static archive.
COLLECTED = output received, NOT proof of compatibility. PARTIAL = errors or nonzero exit with output. UNAVAILABLE = empty or failed probe. Timeout=60 seconds per probe. No permission bypass.
Deployment HOLD: no unlock, flash, reboot, DSU install, package disable or service modification.
Review before sharing: reports can contain application names, device/audio route identifiers, and legacy data.
HEAD
if [[ $MODE != merge ]]; then
probe 'Platform, ABI, boot policy' 'for p in ro.product.device ro.product.model ro.product.board ro.board.platform ro.hardware ro.boot.hardware ro.build.display.id ro.build.version.incremental ro.build.version.release ro.build.version.sdk ro.build.version.security_patch ro.product.first_api_level ro.vendor.api_level ro.vendor.build.version.sdk ro.product.cpu.abi ro.product.cpu.abilist ro.product.cpu.abilist32 ro.product.cpu.abilist64 ro.vendor.product.cpu.abilist ro.zygote ro.vndk.version ro.vndk.lite ro.treble.enabled ro.bootloader ro.boot.vbmeta.device_state ro.boot.verifiedbootstate ro.boot.veritymode ro.boot.flash.locked ro.oem_unlock_supported sys.oem_unlock_allowed ro.boot.slot_suffix ro.build.ab_update ro.boot.dynamic_partitions ro.boot.avb_version ro.gsid.image_running; do v=$(getprop "$p"); printf "%s=%s\n" "$p" "${v:-[not reported]}"; done; uname -a; getenforce'
probe 'ELF headers / Binder devices' 'for f in /system/bin/app_process32 /system/bin/app_process64 /system/bin/linker /system/bin/linker64 /vendor/bin/hw/android.hardware.graphics.composer@2.4-service; do if [ -r "$f" ]; then echo "=== $f ==="; od -An -tx1 -N20 "$f"; else echo "UNAVAILABLE: $f"; fi; done; ls -l /dev/binder /dev/hwbinder /dev/vndbinder'
probe 'Kernel configuration and Binder ABI' 'if [ -r /proc/config.gz ]; then zcat /proc/config.gz | grep -E "^(CONFIG_(64BIT|ARM64|ARM|COMPAT|ANDROID_BINDER|IKCONFIG|MODULES|DM_VERITY)|# CONFIG_(ARM64|ARM|COMPAT|ANDROID_BINDER_IPC_32BIT) is not set)"; else echo "UNAVAILABLE: kernel config; Binder bitness remains unknown"; fi'
probe 'Storage / system mounts' 'df -k /data /sdcard /system /vendor; cat /proc/mounts | grep -E " /system | /vendor | /odm | /product | /system_ext | / "'
probe 'Partition names only' 'ls -l /dev/block/by-name /dev/block/bootdevice/by-name'
probe 'Boot slots' 'if command -v bootctl >/dev/null; then bootctl get-number-slots; bootctl get-current-slot; else echo "UNAVAILABLE: bootctl"; fi'
probe 'Dynamic partition metadata' 'if command -v lpdump >/dev/null; then lpdump; else echo "UNAVAILABLE: lpdump"; fi'
probe 'DSU and TV feature inventory' 'pm list features; pm path com.android.dynsystem; for f in /system/bin/gsid /system/bin/gsi_tool /system/bin/fastbootd /vendor/bin/fastbootd /system/bin/recovery /system/etc/security/avb /avb; do if [ -e "$f" ]; then ls -ld "$f"; else echo "UNAVAILABLE: $f"; fi; done'
probe 'Service registry (fallback when lshal denied)' service list
probe 'HAL inventory' lshal
probe 'VINTF XML declarations' 'n=0; for d in /system/etc/vintf /vendor/etc/vintf /odm/etc/vintf /product/etc/vintf /system_ext/etc/vintf; do [ -d "$d" ] || continue; n=$((n+1)); find "$d" -type f -name "*.xml" | sort | while IFS= read -r f; do echo "=== $f ==="; cat "$f" || echo "UNAVAILABLE: $f"; done; done; for f in /vendor/manifest.xml /vendor/compatibility_matrix.xml /odm/manifest.xml; do [ ! -f "$f" ] || { echo "=== $f ==="; cat "$f"; }; done; [ "$n" -gt 0 ] || echo "UNAVAILABLE: VINTF directories"'
probe 'Static driver paths / framework files' 'for d in /vendor/lib/hw /vendor/lib64/hw /odm/lib/hw /odm/lib64/hw /vendor/bin/hw /odm/bin/hw /vendor/lib/modules /odm/lib/modules /vendor/firmware /odm/firmware /vendor/etc/init /odm/etc/init /system/framework /system_ext/framework /product/framework /vendor/framework; do [ ! -d "$d" ] || { echo "=== $d ==="; find "$d" -type f | sort; }; done'
probe 'Kernel modules' cat /proc/modules
probe 'Codec / audio policy XML' 'for d in /system/etc /vendor/etc /odm/etc /product/etc /system_ext/etc; do for f in "$d"/media_codecs*.xml "$d"/media_profiles*.xml "$d"/audio_policy*.xml "$d"/audio_effects*.xml "$d"/mixer_paths*.xml; do [ ! -f "$f" ] || { echo "=== $f ==="; cat "$f" || echo "UNAVAILABLE: $f"; }; done; done'
probe 'Display size, density, modes' 'wm size; wm density; dumpsys display'
probe 'GPU and panel timing' 'dumpsys SurfaceFlinger | grep -iE "GLES:|EGL implementation|curTimingWidth|panelWidth|display region|1920 x 1080 @|3840 x 2160 @|HWC Support:|refresh-rate|FramebufferSurface:|RenderEngine supports protected context"'
probe 'Remote keylayout definitions' 'for d in /system/usr/keylayout /vendor/usr/keylayout /odm/usr/keylayout /product/usr/keylayout /system_ext/usr/keylayout; do for f in "$d"/*.kl; do [ ! -f "$f" ] || { echo "=== $f ==="; cat "$f" || echo "UNAVAILABLE: $f"; }; done; done'
probe 'Input devices (no live input recording)' getevent -lp
probe 'Packages and APK paths / UID' "pm list packages -f -U --user $U"
probe 'Enabled packages' "pm list packages -e --user $U"
probe 'Disabled packages' "pm list packages -d --user $U"
probe 'Default Home' "cmd package resolve-activity --brief --user $U -a android.intent.action.MAIN -c android.intent.category.HOME"
probe 'TCL menu / hardware package paths' 'for p in dev.koolest com.tcl.settings com.android.tv.settings com.tcl.system.server com.tcl.tvinput com.tcl.suspension com.tcl.gamebar com.tcl.keyhelp com.tcl.autopair com.tcl.tcl_bt_rcu_service com.tcl.providers.config com.tcl.ttvs com.tcl.initsetup com.tcl.ui_mediaCenter com.dolby.android.audio.service; do echo "=== $p ==="; pm path "$p" || echo "UNAVAILABLE: $p"; done; pm list libraries'
probe 'Selected debloat dependency evidence (no changes)' 'for p in com.google.android.katniss com.google.android.tts com.tcl.usercenter com.tcl.dashboard com.tcl.ocean.instructions com.tcl.gallery com.google.android.syncadapters.calendar com.android.printspooler; do echo "=== $p ==="; dumpsys package "$p" | grep -iE "userId=|sharedUser|User [0-9]+:|usesLibraries|usesOptionalLibraries|TV_INPUT|BIND_DEVICE_ADMIN"; dumpsys activity services "$p"; done'
probe 'Accessibility and TTS safeguards' "settings --user $U get secure enabled_accessibility_services; settings --user $U get secure tts_default_synth; cmd package query-services --brief --user $U -a android.intent.action.TTS_SERVICE"
probe 'Audio service' dumpsys audio
probe 'Audio mixer / effects' dumpsys media.audio_flinger
probe 'Audio routing / policy' dumpsys media.audio_policy
probe 'HDMI / CEC' dumpsys hdmi_control
for ns in system global secure; do probe "Filtered AV settings: $ns" "settings --user $U list $ns | awk -F= 'tolower(\$1) ~ /(audio|sound|dolby|dts|bass|treble|equaliz|dialog|surround|loudness|volume|earc|hdmi|picture|backlight|brightness|contrast|gamma|color_temp|local_dimming|motion|hdr|refresh_rate)/ && tolower(\$1) !~ /(url|token|secret|password|cert|key|account|device_id|address|serial|mac|ringtone|notification_sound)/' | sort"; done
probe 'Media and hardware process inventory' 'ps -A | grep -iE "drm|widevine|dolby|hdcp|netflix|airplay|mediashell|media.codec|audio|hdmi|tvinput|remote|bluetooth|tcl|sitatv|mstar"'
probe 'RAM and swap counters (no /proc/swaps required)' cat /proc/meminfo
probe 'Memory by process (PSS / RSS)' dumpsys meminfo
probe 'CPU baseline' dumpsys cpuinfo
probe 'CPU interval (two samples, 5 seconds)' 'cat /proc/stat; sleep 5; cat /proc/stat; cat /proc/loadavg'
probe 'Thread states' ps -A -T -o PID,TID,STAT,NAME
probe 'Thermal status' dumpsys thermalservice
probe 'CPU governors' 'for f in /sys/devices/system/cpu/cpu*/cpufreq/scaling_available_frequencies /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do [ ! -e "$f" ] || { echo "$f"; cat "$f"; }; done'
probe 'Koolest graphics counters (cumulative)' dumpsys gfxinfo dev.koolest
probe 'Static hardware code hashes' 'for d in /vendor/lib/hw /vendor/lib64/hw /odm/lib/hw /odm/lib64/hw /vendor/bin/hw /odm/bin/hw /vendor/etc/vintf /odm/etc/vintf; do [ ! -d "$d" ] || find "$d" -type f | sort | while IFS= read -r f; do sha256sum "$f" || echo "UNAVAILABLE: $f"; done; done'
fi
# Historical reports: only known old output roots. No old archive extraction or execution.
legacy(){ local label=$1 file=$2 hash; if [[ ! -r $file ]]; then LOST=$((LOST+1)); say "LEGACY UNAVAILABLE: $label"; return; fi; hash=$(sha256sum < "$file") || { LOST=$((LOST+1)); say "LEGACY UNAVAILABLE: $label"; return; }; hash=${hash%% *}; if grep -Fxq "$hash" "$D/seen"; then DUP=$((DUP+1)); printf 'DUPLICATE %s %s\n' "$hash" "$label" >> "$D/index"; return; fi; printf '%s\n' "$hash" >> "$D/seen"; OLD=$((OLD+1)); printf 'INCLUDED %s %s\n' "$hash" "$label" >> "$D/index"; section "LEGACY $label"; cat "$file" >> "$R"; printf '\n' >> "$R"; }
if [[ $MODE == all || $MODE == merge || $MODE == full ]]; then
 say 'Consolidating older reports; originals stay untouched.'; : > "$D/seen"; : > "$D/index"
 for root in "$HOME/TCL-Recovery" "$HOME/TCL-AV" "$HOME/TCL-Upgrade"; do
  [[ -d $root ]] || continue
  find "$root" -type f \( -name '*.txt' -o -name '*.log' -o -name '*.sha256' -o -name SHA256SUMS -o -name restore.sh \) -print0 > "$D/local-list" 2>> "$R" || say "Partial local listing: $root"
  while IFS= read -r -d '' f; do legacy "local:${f#$HOME/}" "$f"; done < "$D/local-list"
 done
 tv 'for d in /sdcard/Download/TCL-G05 /sdcard/Download/TCL-Port /sdcard/Download/TCL-Upgrade /sdcard/Download/TCL-AV /sdcard/Download/TCL-v182 /sdcard/Download/TCL-v183 /sdcard/Download/TCL-v180 /sdcard/Download/TCL-v181; do [ ! -d "$d" ] || find "$d" -type f \( -name "*.txt" -o -name "*.log" -o -name "*.sha256" -o -name SHA256SUMS -o -name restore.sh \); done' > "$D/remote-list" 2>> "$R" || say 'Partial remote legacy listing'
 while IFS= read -r f; do
  f=${f%$'\r'}; [[ $f == /sdcard/Download/TCL-* ]] || continue
  printf '\rLegacy files: %d unique, %d duplicate, %d unavailable' "$OLD" "$DUP" "$LOST"
  if timeout 30 "${A[@]}" pull "$f" "$D/legacy-file" >/dev/null 2>&1; then legacy "shared:$f" "$D/legacy-file"; else LOST=$((LOST+1)); printf 'UNAVAILABLE %s\n' "$f" >> "$D/index"; fi
 done < "$D/remote-list"
 printf '\n'; section 'Legacy deduplication index'; cat "$D/index" >> "$R"
fi
if [[ $MODE == drivers || $MODE == full ]]; then
 say 'Optional archive: static vendor libraries, HALs, VINTF, init, keymaps, selected TCL menu APKs and framework JARs. No private data or raw partition reads.'
 if tv mkdir -p "$O"; then
  ARCH="$O/drivers-$ID.tar.gz"; section 'Driver archive'; printf 'Creating %s (no duplicate local binary archive)\n' "$ARCH"
  # Remote script uses only fixed system locations and validated APK paths. No symlink dereference.
  RC=0
  timeout 1200 "${A[@]}" shell -T "sh -s '$ARCH'" > "$D/archive-log" 2>&1 <<'REMOTE' || RC=$?
out=$1; cd / || exit 1; set --
for x in vendor/lib vendor/lib64 vendor/bin/hw vendor/etc/vintf vendor/etc/init vendor/usr/keylayout odm/lib odm/lib64 odm/bin/hw odm/etc/vintf odm/etc/init odm/usr/keylayout system/etc/vintf system_ext/etc/vintf product/etc/vintf; do [ ! -d "$x" ] || set -- "$@" "$x"; done
for d in system/framework system_ext/framework product/framework vendor/framework; do for x in "$d"/*.jar; do [ ! -f "$x" ] || set -- "$@" "$x"; done; done
for p in com.tcl.settings com.android.tv.settings com.tcl.system.server com.tcl.tvinput com.tcl.suspension com.tcl.gamebar com.tcl.keyhelp com.tcl.autopair com.tcl.tcl_bt_rcu_service com.tcl.providers.config com.tcl.ttvs com.tcl.initsetup com.tcl.ui_mediaCenter com.dolby.android.audio.service; do
 for x in $(pm path "$p" | sed 's/^package://'); do case "$x" in /system/*.apk|/system_ext/*.apk|/product/*.apk|/vendor/*.apk|/odm/*.apk) [ ! -f "$x" ] || set -- "$@" "${x#/}";; *) echo "UNAVAILABLE or excluded non-factory APK: $p $x";; esac; done
done
[ "$#" -gt 0 ] || exit 2
sizes=$(du -sk "$@") || exit 3; n=$(printf "%s\n" "$sizes" | awk '{s+=$1} END{print s+0}'); f=$(df -k /data | tail -1 | awk '{print $4}'); case "$f" in ''|*[!0-9]*) exit 3;; esac
printf 'Estimated source KiB=%s free KiB=%s\n' "$n" "$f"
[ "$n" -gt 0 ] && [ "$f" -ge "$((n+2228224))" ] || { echo 'Insufficient space or unknown size; preserve 2 GiB + 128 MiB'; exit 4; }
# Avoid overwriting any prior artifact. Partial file is not qualified.
[ ! -e "$out" ] && [ ! -e "$out.partial" ] || exit 5
printf 'Archiving %s paths\n' "$#"
if ! tar -czf "$out.partial" "$@"; then echo 'Archive incomplete'; rm -f "$out.partial"; exit 6; fi
if ! tar -tzf "$out.partial" >/dev/null; then echo 'Archive validation failed'; rm -f "$out.partial"; exit 7; fi
mv "$out.partial" "$out" || exit 8
sha256sum "$out" || exit 9
REMOTE
  cat "$D/archive-log" >> "$R"; say "Archive command exit=$RC"
  if (( RC == 0 )); then say 'Archive readable and SHA-256 recorded; completeness and driver portability NOT established.'; else say 'Archive not qualified; report continues. Any interrupted .partial is not usable.'; fi
 else say 'Archive unavailable: cannot create output directory'; fi
fi
section 'Summary and qualification gates'
say "Probes: $N | collected: $OK | partial: $PART | unavailable: $BAD"
say "Legacy unique: $OLD | duplicate copies omitted: $DUP | unreadable: $LOST"
say 'Deployment HOLD: Binder ABI if kernel configuration absent, bootloader unlock, independent recovery, GSI boot, TCL menu dependencies, actual HDR/DRM/audio playback all require separate qualification.'
say 'No package states changed; prior restore journals remain in place. No actual AV tuning performed.'
say 'Warm Crystal HD proposed EQ at 63/125/250/500/1k/2k/4k/8k/16k: 0/+2/-1/-2/+1/+4/+3/+1/0 dB; use only matching controls, moderate volume, no forced DSP.'
say 'Old scripts and folders deliberately retained; delete only after reviewing and independently backing up originals.'
# Save one report on shared storage. Verify exact bytes via remote SHA-256; local copy is retained on failure.
H=$(sha256sum < "$R"); H=${H%% *}
if tv mkdir -p "$O" && timeout 120 "${A[@]}" push "$R" "$DEST" >/dev/null; then
 REM=$(tv sha256sum "$DEST" 2>/dev/null | tr -d '\r'); REM=${REM%% *}
 if [[ $REM == "$H" ]]; then printf 'VERIFIED: %s\nSHA256: %s\n' "$DEST" "$H"; rm -rf -- "$D"; exit 0; fi
fi
printf 'Export unavailable or checksum unverified. Local report retained: %s\nSHA256: %s\n' "$R" "$H"; exit 1
