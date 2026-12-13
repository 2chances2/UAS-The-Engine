#!/data/data/com.termux/files/usr/bin/bash
# TCL_ADVANCED_SYSTEM_DEP_MANAGER
# TCL Advanced System v0.6.7 | parents 0.6.4, 0.6.5, 0.6.6
# AIO terminal integration. No replacement system APKs, no flash/unlock.
set -uo pipefail
umask 077
VERSION=0.6.7
MODE=${1:-setup}; ACTION=${2:-}; GROUP=${3:-standard}
ROOT="$HOME/.tcl-system"; SERIAL=127.0.0.1:5555
REPORT="$ROOT/dev67.txt"; REMOTE=/sdcard/Download/TCL/dev67.txt
SELF=${BASH_SOURCE[0]}
export ANDROID_SERIAL="$SERIAL"
menu(){ cat <<'MENU'
TCL Advanced System v0.6.7 — all-in-one terminal controller
  tcl setup                  Dependencies + wireless audit + Shizuku + DevSwitch + four sources
  tcl setup fast             Same without source downloads
  tcl deps check             Check installed tools only
  tcl deps install           Repair/install necessary Termux tools
  tcl deps install analysis  Also install Python (optional)
  tcl adb                    Wireless/DSU audit; no toggle
  tcl shizuku                Start existing Shizuku using supported alternatives
  tcl app                    Install pinned DevSwitch, or verify existing
  tcl app grant              Verify installed APK, grant documented settings permission
  tcl open                   Open installed DevSwitch (user grants Shizuku)
  tcl sources                Fetch/reuse four development source repositories
  tcl scan                   Compact hardware, RAM, app, audio/display summary
  tcl sound [warm|sony|apple|samsung|night|hybrid]  Manual native sound guide
  tcl display                Native picture guide
  tcl av before|after        Compare accessible AV settings around manual change
  tcl optimize               Read-only debloat screening; no automatic disable
  tcl upgrade                Read-only boot/DSU qualification summary
  tcl status / report        Read latest accumulated dev67.txt
  tcl menu                   This menu
No system APK replacement, forced pairing, firmware flashing or unlock.
MENU
}
case "$MODE" in help|menu|--help|-h) menu; exit 0;; status|report) cat "$REPORT"; exit $?;; esac
case "$MODE" in setup|deps|adb|shizuku|app|open|sources|scan|sound|display|av|optimize|upgrade) ;; *) menu; exit 2;; esac
case "$MODE:$ACTION" in app:|app:grant|deps:check|deps:install|deps:repair|setup:|setup:fast|av:before|av:after) ;; app:*|deps:*|setup:*|av:*) menu; exit 2;; esac
case "$GROUP" in standard|analysis) ;; *) menu; exit 2;; esac
[[ ${PREFIX:-} == /data/data/com.termux/files/usr || ${PREFIX:-} == /data/user/0/com.termux/files/usr ]] || { echo 'Run in native Termux.'; exit 2; }
mkdir -p "$ROOT" || exit 1
LOCK="$ROOT/lock67"
mkdir "$LOCK" 2>/dev/null || { echo "Controller lock exists: $LOCK. Check no run active before removing it."; exit 1; }
printf '%s\n' "$$" > "$LOCK/pid"
TMP=$(mktemp "$ROOT/.dev67.XXXXXX") || { rm -f "$LOCK/pid"; rmdir "$LOCK"; exit 1; }
SIM=$(mktemp "$ROOT/.apt67.XXXXXX") || { rm -f "$LOCK/pid"; rmdir "$LOCK"; exit 1; }
trap 'rm -f "$SIM" "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null || :; [[ ! -f "$TMP" ]] || echo "Local unfinished report: $TMP"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
SPECS=( 'bash:bash' 'coreutils:sha256sum,timeout,df' 'android-tools:adb,fastboot' 'curl:curl' 'wget:wget' 'git:git' 'jq:jq' 'binutils:elf-reader' 'file:file' 'tar:tar' 'gzip:gzip' 'xz-utils:xz' 'zstd:zstd' 'openssl-tool:openssl' 'nano:nano' )
[[ "$GROUP" == analysis ]] && SPECS+=( 'python:python' )
MISSING=()
# Probe commands explicitly inside Termux; never accept an Android toybox fallback.
# GNU binutils 2.47 in Termux installs greadelf, not readelf.
# Probe a real ELF header; do not create global symlinks or install LLVM unnecessarily.
elf_reader(){
  local p out
  for p in "$PREFIX/bin/greadelf" "$PREFIX/bin/readelf" "$PREFIX/bin/llvm-readelf" "$PREFIX/libexec/binutils/readelf"; do
    [[ -x "$p" ]] || continue
    out=$(LC_ALL=C "$p" -h "$PREFIX/bin/bash" 2>/dev/null) || continue
    if grep -q 'ELF Header' <<< "$out" && grep -q 'Machine:' <<< "$out"; then
      printf '%s\n' "$p"; return 0
    fi
  done
  return 1
}
check_tool(){
  local c=$1 p="$PREFIX/bin/$1"
  if [[ "$c" == elf-reader ]]; then elf_reader >/dev/null; return $?; fi
  [[ -x "$p" ]] || return 1
  case "$c" in
    adb) "$p" version >/dev/null 2>&1 ;;
    fastboot) "$p" --version >/dev/null 2>&1 ;;
    openssl) "$p" version >/dev/null 2>&1 ;;
    *) "$p" --version >/dev/null 2>&1 ;;
  esac
}
check_deps(){
  local spec pkg cmds c ok ver
  local -a cs
  MISSING=()
  for spec in "${SPECS[@]}"; do
    pkg=${spec%%:*}; cmds=${spec#*:}; ok=1
    IFS=, read -r -a cs <<< "$cmds"
    for c in "${cs[@]}"; do
      if ! check_tool "$c"; then printf '  unavailable: %s\n' "$c"; ok=0; fi
    done
    ver=$(dpkg-query -W -f='${Version}' "$pkg" 2>/dev/null || :)
    if [[ "$pkg" == binutils && "$ok" == 1 ]]; then printf '  ELF reader: %s (header test passed)\n' "$(elf_reader)"; fi
    if (( ok )); then printf '[OK] %-16s %s\n' "$pkg" "${ver:-version not recorded}";
    else printf '[MISSING/BROKEN] %s %s\n' "$pkg" "$ver"; MISSING+=("$pkg"); fi
  done
  printf 'Dependency groups ready: %s/%s\n' "$((${#SPECS[@]}-${#MISSING[@]}))" "${#SPECS[@]}"
}
install_deps(){
  local free
  ((${#MISSING[@]})) || { echo 'All selected dependencies already functional; no downloads.'; return 0; }
  command -v apt-get >/dev/null && command -v dpkg-query >/dev/null || { echo 'STOP: APT unavailable.'; return 1; }
  free=$(df -Pk "$PREFIX" | awk 'END {print $4}')
  if [[ ! "$free" =~ ^[0-9]+$ ]] || (( free < 2621440 )); then echo 'STOP: require at least 2.5 GiB available before installing.'; return 1; fi
  echo 'Recording installed Termux package versions before changes.'
  dpkg-query -W -f='${Package} ${Version}\n' > "$ROOT/packages-before.txt" || { echo 'STOP: could not record package inventory.'; return 1; }
  echo 'Refreshing configured signed APT indexes; no repository changes.'
  timeout 120 apt-get -o APT::Update::Error-Mode=any -o Acquire::Retries=2 update || { echo 'STOP: package index refresh failed. Check network/mirror; no forced repair.'; return 1; }
  local -a opts=(--no-install-recommends --no-remove)
  local -a fresh=() broken=()
  local pkg
  for pkg in "${MISSING[@]}"; do
    if [[ $(dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null || :) == 'install ok installed' ]]; then
      if [[ "$pkg" == binutils ]]; then
        echo 'ELF reader unavailable despite installed binutils. Inspect package paths; no repeated reinstall.'
        dpkg -L binutils 2>/dev/null | grep -E '/[^/]*readelf$' || :
      else
        broken+=("$pkg")
      fi
    else
      fresh+=("$pkg")
    fi
  done
  echo 'Simulating targeted dependency changes; required upgrades allowed, no removals.'
  if ((${#fresh[@]})); then
    if ! LC_ALL=C apt-get -s "${opts[@]}" install "${fresh[@]}" >"$SIM" 2>&1; then cat "$SIM"; return 1; fi
    cat "$SIM"
    if grep -Eq '^Remv ' "$SIM"; then echo 'STOP: removal proposed.'; return 1; fi
    apt-get -o Acquire::Retries=2 -y "${opts[@]}" install "${fresh[@]}" || { echo 'INSTALL FAILED: inspect package state; no forced rollback.'; return 1; }
  fi
  if ((${#broken[@]})); then
    echo 'Rechecking installed tools before targeted repair.'
    check_deps
    local -a repair=()
    for pkg in "${broken[@]}"; do
      local m
      for m in "${MISSING[@]}"; do [[ "$m" != "$pkg" ]] || repair+=("$pkg"); done
    done
    if ((${#repair[@]})); then
      if ! LC_ALL=C apt-get -s "${opts[@]}" --reinstall install "${repair[@]}" >"$SIM" 2>&1; then cat "$SIM"; return 1; fi
      cat "$SIM"
      if grep -Eq '^Remv ' "$SIM"; then echo 'STOP: removal proposed during repair.'; return 1; fi
      apt-get -o Acquire::Retries=2 -y "${opts[@]}" --reinstall install "${repair[@]}" || { echo 'REPAIR FAILED: inspect package state.'; return 1; }
    fi
  fi
  return 0
}

OK=0; PART=0; FAIL=0; SKIP=0; TV=0
section(){ printf '\n--- %s ---\n' "$*"; }
step(){ local label=$1 rc=0; shift; section "$label"; "$@" || rc=$?; case $rc in 0) OK=$((OK+1)); echo "PASS: $label";; 10) SKIP=$((SKIP+1)); echo "SKIP: $label";; 2) PART=$((PART+1)); echo "PARTIAL: $label";; *) FAIL=$((FAIL+1)); echo "FAILED: $label (exit=$rc)";; esac; return 0; }
A(){ timeout 45 adb -s "$SERIAL" "$@"; }
prop(){ A shell getprop "$1" | tr -d '\r'; }
connect_tv(){
 local n state board fw sdk
 command -v adb >/dev/null || { echo 'ADB client missing'; return 1; }
 for n in 1 2 3; do
   state=$(timeout 8 adb -s "$SERIAL" get-state 2>/dev/null || :)
   [[ $state == device ]] && break
   echo "Connection attempt $n/3"; timeout 12 adb connect "$SERIAL" || :; sleep 2
 done
 state=$(timeout 8 adb -s "$SERIAL" get-state 2>/dev/null || :)
 [[ $state == device ]] || { echo 'Local authorized ADB not available; approve debugging if prompted. Offline modules continue.'; return 1; }
 board=$(prop ro.product.device); fw=$(prop ro.build.version.incremental); sdk=$(prop ro.build.version.sdk)
 echo "Device=$board firmware=$fw API=$sdk"
 [[ $board == G05 && $fw == AR71 && $sdk == 30 ]] || { echo 'Device mismatch; no Android actions.'; return 1; }
 TV=1; return 0
}
require_tv(){ (( TV )) || { echo 'TV operation skipped: validated local connection missing.'; return 10; }; }
space(){ local k; k=$(df -Pk "$ROOT" | awk 'END{print $4}'); [[ $k =~ ^[0-9]+$ ]] && (( k >= 2621440 )); }
deps(){ local rc=0; check_deps; if [[ $MODE != deps || $ACTION != check ]]; then install_deps || rc=1; check_deps; fi; ((${#MISSING[@]}==0 && rc==0)); }
probe(){ local label=$1 rc=0; shift; printf '\n[%s]\n' "$label"; "$@" || rc=$?; (( rc == 0 )) || echo "Probe unavailable/partial (exit $rc)"; return "$rc"; }
wireless(){
 require_tv || return $?
 local partial=0
 probe 'Wireless native state' A shell 'cmd adb is-wifi-supported; cmd adb is-wifi-qr-supported; settings get global adb_wifi_enabled; getprop service.adb.tls.port; getprop service.adb.tcp.port; getprop ro.adb.secure' || partial=1
 local ui; ui=$(A shell cmd package resolve-activity --brief -a android.settings.WIRELESS_DEBUGGING_SETTINGS 2>&1) || partial=1; printf "\n[Settings intent resolver]\n%s\n" "$ui"; if [[ -z $ui || $ui == *"No activity found"* ]]; then echo "Native UI unavailable; use DevSwitch if compatible."; partial=1; fi
 probe 'Pairing and native library names' A shell 'for d in /system/lib /system/lib64 /apex/com.android.adbd/lib /apex/com.android.adbd/lib64; do [ -d "$d" ] || continue; echo "$d"; ls "$d" | grep -iE "libadb|libssl|libcrypto" || :; done' || partial=1
 probe 'Shell permission' A shell 'dumpsys package com.android.shell | grep MANAGE_DEBUGGING' || partial=1
 if ! timeout 12 adb mdns check; then echo 'Client mDNS unavailable; use explicit IP:pairing-port and IP:TLS-port with a real pairing code. No automatic discovery required.'; fi
 echo 'No TLS toggle or pairing attempted. Preserve legacy port; do not expose it to the internet.'
 (( partial == 0 )) || return 2
}
shizuku_running(){ A shell 'ps -A -o NAME | grep -E "(^|/)shizuku_server$"' >/dev/null 2>&1 || A shell 'pidof shizuku_server' >/dev/null 2>&1; }
shizuku(){
 require_tv || return $?
 A shell pm path moe.shizuku.privileged.api | grep -q '^package:' || { echo 'Shizuku not installed; use official release. No automatic replacement.'; return 2; }
 A shell 'dumpsys package moe.shizuku.privileged.api | grep -m 1 versionName' || :
 if shizuku_running; then echo 'Shizuku server process already present; app authorization still needs verification.'; return 0; fi
 local starter rc
 for starter in native legacy init; do
   echo "Attempt: $starter"
   case $starter in
     native) A shell 'p=$(pm path moe.shizuku.privileged.api | sed -n "s/^package://p" | head -n 1); [ -n "$p" ] || exit 3; for f in "${p%/*}"/lib/arm/libshizuku.so "${p%/*}"/lib/arm64/libshizuku.so; do if [ -x "$f" ]; then echo "Native starter found"; exec "$f"; fi; done; exit 4' || :;;
     legacy) A shell 'for f in /sdcard/Android/data/moe.shizuku.privileged.api/start.sh /sdcard/Android/data/moe.shizuku.privileged.api/files/start.sh; do if [ -r "$f" ]; then exec sh "$f"; fi; done; exit 4' || :;;
     init) # Launch existing app only to allow initialization of version-specific starter.
       A shell 'monkey -p moe.shizuku.privileged.api -c android.intent.category.LAUNCHER 1' || :; sleep 3
       A shell 'p=$(pm path moe.shizuku.privileged.api | sed -n "s/^package://p" | head -n 1); [ -n "$p" ] || exit 3; for f in "${p%/*}"/lib/arm/libshizuku.so /sdcard/Android/data/moe.shizuku.privileged.api/start.sh /sdcard/Android/data/moe.shizuku.privileged.api/files/start.sh; do if [ -x "$f" ] && [ "${f##*/}" = libshizuku.so ]; then exec "$f"; elif [ -r "$f" ] && [ "${f##*/}" = start.sh ]; then exec sh "$f"; fi; done; exit 4' || :;;
   esac
   sleep 2
   if shizuku_running; then echo 'Shizuku server process detected. Verify permission in DevSwitch.'; return 0; fi
 done
 echo 'Shizuku process not confirmed; no blind reinstall or force-stop. DevSwitch direct ADB grant is a separate alternative.'; return 2
}
APK_HASH=b5cd55286e3c106266ad2adc4971287e482734443d370cd4ee200375ab82c64b
# F-Droid reproducibility report remote SHA-256 for version code 6, Dec 12 2026.
# https://verification.f-droid.org/unsigned/unsigned/app.devswitch_6.apk.json
apk_ok(){ [[ -f $1 ]] && [[ $(sha256sum "$1" | awk '{print $1}') == "$APK_HASH" ]]; }
app(){
 require_tv || return $?
 local apk="$ROOT/devswitch-1.4.apk" temp="$ROOT/.devswitch67.part" url
 if A shell pm path app.devswitch | grep -q '^package:'; then
   echo 'DevSwitch already installed; no replacement.'; A shell 'dumpsys package app.devswitch | grep -m 1 versionName' || :
   echo 'Existing APK provenance not independently checked; no automated permission grant.'; return 0
 fi
 space || { echo 'Storage below reserve'; return 2; }
 if ! apk_ok "$apk"; then
   for url in https://f-droid.org/repo/app.devswitch_6.apk https://cloudflare.f-droid.org/repo/app.devswitch_6.apk; do
     rm -f "$temp"; echo "Download: $url"
     if curl --fail --location --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 120 --retry 1 --max-filesize 15000000 -o "$temp" "$url" && apk_ok "$temp"; then mv -f "$temp" "$apk" || return 1; break; fi
     echo 'Download or pinned hash failed; not installing this copy.'; rm -f "$temp"
   done
 fi
 # Offline X-plore fallback, with the same pinned checksum.
 if ! apk_ok "$apk"; then
   A pull /sdcard/Download/app.devswitch_6.apk "$temp" || :
   if apk_ok "$temp"; then mv -f "$temp" "$apk" || return 1; else rm -f "$temp"; fi
 fi
 apk_ok "$apk" || { echo 'No verified APK. Use official F-Droid app page and transfer app.devswitch_6.apk via X-plore.'; return 2; }
 echo "APK SHA256 verified: $APK_HASH"
 if ! A install "$apk"; then
   # Stream-install failure may be transport-specific. Retry using ADB non-streaming only if absent.
   if ! A shell pm path app.devswitch | grep -q '^package:'; then A install --no-streaming "$apk" || { echo 'APK rejected; not bypassing Android verification.'; return 1; }; fi
 fi
 A shell pm path app.devswitch | grep -q '^package:' || return 1
 local ver; ver=$(A shell 'dumpsys package app.devswitch | grep -m 1 versionName' | tr -d '\r')
 echo "$ver"; [[ $ver == *'versionName=1.4'* ]] || return 2
 echo 'Install verified. Open app and approve Shizuku, or use its documented ADB grant if desired. No automatic global privilege grant.'
}
grant_app(){
 require_tv || return $?
 local paths path tmp
 paths=$(A shell pm path app.devswitch | tr -d '\r') || return 1
 [[ $(grep -c '^package:' <<< "$paths") == 1 ]] || { echo 'Expected a single official APK; not granting.'; return 2; }
 path=${paths#package:}
 [[ $path == /data/app/*/base.apk ]] || { echo 'Unexpected APK path; not granting.'; return 2; }
 tmp=$(mktemp "$ROOT/.grant67.XXXXXX") || return 1
 if ! A pull "$path" "$tmp" || ! apk_ok "$tmp"; then rm -f "$tmp"; echo 'Installed APK not independently matched to pinned F-Droid build; no grant.'; return 2; fi
 rm -f "$tmp"
 A shell pm grant app.devswitch android.permission.WRITE_SECURE_SETTINGS || return 1
 A shell 'dumpsys package app.devswitch | grep "android.permission.WRITE_SECURE_SETTINGS: granted=true"' || return 2
 echo 'Verified documented settings grant. Pairing still needs Shizuku or native privileged API authorization.'
}
open_app(){ require_tv || return $?; A shell 'monkey -p app.devswitch -c android.intent.category.LAUNCHER 1' || { echo 'Open DevSwitch via Koolest app list.'; return 2; }; }
source_one(){
 local n=$1 u=$2 b=$3 fallback=${4:-} p="$ROOT/sources/$1" tmp ref origin
 if [[ -d "$p/.git" ]]; then
   origin=$(git -C "$p" remote get-url origin 2>/dev/null || :)
   [[ ${origin%.git} == "${u%.git}" ]] || { echo "Unexpected existing source origin for $n; keeping unchanged."; return 2; }
   local commit; commit=$(git -C "$p" rev-parse HEAD) || return 2; echo "Reuse $n: $commit"; return 0
 fi
 [[ ! -e $p ]] || { echo "Existing non-checkout $p, not overwritten"; return 2; }
 space || { echo 'Storage reserve reached'; return 2; }
 for ref in "$b" "$fallback"; do
   [[ -n $ref ]] || continue
   tmp=$(mktemp -d "$ROOT/sources/.${n}.XXXXXX") || return 1
   echo "Source $n / $ref (shallow, no tags)"
   if timeout 240 git -c http.lowSpeedLimit=1024 -c http.lowSpeedTime=30 clone --depth 1 --single-branch --no-tags --branch "$ref" "$u" "$tmp"; then
     if space && git -C "$tmp" rev-parse HEAD && mv -T "$tmp" "$p"; then return 0; fi
   fi
   rm -rf -- "$tmp"; echo 'Checkout failed or reserve reached; own incomplete checkout removed.'
 done
 return 2
}
sources(){
 command -v git >/dev/null || { echo 'Git missing'; return 1; }
 mkdir -p "$ROOT/sources" || return 1
 local errors=0 branch
 # Resolve default branch rather than assuming main/master; do not switch to untrusted mirrors.
 branch=$(timeout 25 git ls-remote --symref https://github.com/retransmit/DevSwitch.git HEAD 2>/dev/null | awk '/^ref:/{sub("refs/heads/","",$2);print $2;exit}')
 source_one DevSwitch https://github.com/retransmit/DevSwitch.git "${branch:-main}" master || errors=1
 source_one TvSettings https://android.googlesource.com/platform/packages/apps/TvSettings android11-release android-11.0.0_r48 || errors=1
 source_one Settings https://android.googlesource.com/platform/packages/apps/Settings android11-gsi android-11.0.0_r48 || errors=1
 source_one Shizuku https://github.com/RikkaApps/Shizuku.git v13.6.0 || errors=1
 echo 'Development references only; no automatic builds or system file replacement.'
 ((errors==0)) || return 2
}
scan(){ require_tv || return $?; local partial=0
 probe 'Device and display' A shell 'getprop ro.product.model; getprop ro.product.board; getprop ro.product.cpu.abilist; uname -a; wm size; wm density; df -h /data' || partial=1
 probe 'Memory / CPU' A shell 'grep -E "^(MemTotal|MemAvailable|MemFree|SwapTotal|SwapFree):" /proc/meminfo; cat /proc/loadavg; cat /proc/stat | head -n 5; sleep 3; cat /proc/stat | head -n 5' || partial=1
 probe 'Disabled apps and Home' A shell 'pm list packages -d --user 0; cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME' || partial=1
 probe 'Native services' A shell 'service list | grep -iE "audio|hdmi|tcl|tvkit|dynamic_system"' || partial=1
 probe 'Audio effects' A shell 'dumpsys media.audio_flinger | grep -iE "Equalizer|Bass Boost|Virtualizer|Dolby|soundfx" | head -n 60' || partial=1
 ((partial==0)) || return 2
}
upgrade(){ require_tv || return $?; local rc=0; A shell 'for k in ro.boot.vbmeta.device_state ro.boot.verifiedbootstate ro.boot.slot_suffix ro.build.ab_update ro.boot.dynamic_partitions ro.vndk.version; do echo "$k=$(getprop "$k")"; done; service check dynamic_system; gsi_tool status; pm path com.android.dynsystem' || rc=2; echo 'Deployment HOLD: trusted image and independent recovery not qualified.'; return "$rc"; }
optimize(){ require_tv || return $?; A shell 'pm list packages -U --user 0 | grep -E "com.google.android.katniss|com.google.android.tts|com.tcl.usercenter|com.tcl.dashboard|com.tcl.ocean.instructions|com.tcl.gallery|com.google.android.syncadapters.calendar|com.android.printspooler"' || return 2; echo 'Candidates only. Shared UID, voice/accessibility and TCL hardware dependencies need checks before disabling. No mutations.'; }
sound(){ local eq; case ${ACTION:-warm} in warm) eq='0 +2 -1 -2 +1 +4 +3 +1 0';; sony) eq='0 +3 0 -1 +1 +2 +2 +1 0';; apple) eq='0 +1 0 0 +1 +2 +1 0 0';; samsung) eq='+1 +3 0 -1 +1 +3 +2 +2 +1';; hybrid) eq='+1 +3 0 -1 +1 +3 +2 +1 0';; night) eq='0 0 -1 -1 +1 +3 +1 0 0';; *) return 2;; esac
 echo "Sound ${ACTION:-warm}: 63/125/250/500/1k/2k/4k/8k/16k Hz"; echo "Target dB: $eq"; echo 'Custom/Standard, moderate bass, dialogue high if present, native Dolby auto. Matching bands only, moderate volume. Not applied.'; }
display(){ echo 'RTINGS Q750G SDR reference: Movie, brightness 28 (adjust room), contrast 96, black level 50, gamma 2.2, local contrast High, color 50, tint 50, Warm, sharpness 0. Preserve HDR/Dolby Vision and HDMI gaming modes. Manual targets only.'; }
av_snapshot(){ require_tv || return $?; local out="$ROOT/av67-$ACTION.txt" ns tmp rc=0
 tmp=$(mktemp "$ROOT/.av67.XXXXXX") || return 1
 for ns in system global secure; do
   echo "[$ns]" >> "$tmp"
   A shell settings list "$ns" | tr -d '\r' | awk -F= 'tolower($1) ~ /(audio|sound|dolby|dts|bass|treble|equaliz|dialog|surround|loudness|volume|earc|hdmi|picture|backlight|brightness|contrast|gamma|color_temp|local_dimming|motion|hdr)/ && tolower($1) !~ /(url|token|secret|password|cert|key|account|device_id|address|serial|mac|ringtone|notification_sound)/' | sort >> "$tmp" || rc=1
 done
 if ((rc)); then echo 'Snapshot incomplete; keeping previous valid snapshot'; rm -f "$tmp"; return 2; fi
 mv -f "$tmp" "$out" || return 1
 if [[ $ACTION == after ]]; then [[ -f $ROOT/av67-before.txt ]] || { echo 'Baseline unavailable'; return 2; }; diff -u "$ROOT/av67-before.txt" "$out"; local d=$?; (( d<=1 )) || return 1; else echo 'Baseline captured; adjust manually, then tcl av after.'; fi
 echo 'Private native controls may not appear in Settings database.'
}
register(){ local dest="$PREFIX/bin/tcl" tmp
 if [[ -e $dest || -L $dest ]]; then [[ ! -L $dest ]] && grep -qx '# TCL_ADVANCED_SYSTEM_DEP_MANAGER' "$dest" || { echo 'Existing unrelated tcl command preserved'; return 2; }; fi
 [[ "$SELF" -ef "$dest" ]] && return 0
 tmp=$(mktemp "$PREFIX/bin/.tcl67.XXXXXX") || return 1
 if cat "$SELF" > "$tmp" && chmod 700 "$tmp" && bash -n "$tmp" && mv -f "$tmp" "$dest"; then echo 'Registered tcl v0.6.7'; else rm -f "$tmp"; return 1; fi
}
main(){
 printf 'TCL Advanced System v%s | parent v0.6.6 | integrated v0.6.4–0.6.6\nDate: %s | mode=%s %s\n' "$VERSION" "$(date -Iseconds)" "$MODE" "$ACTION"
 df -h "$ROOT" || :
 case $MODE in setup|deps) step 'Terminal dependencies' deps;; esac
 if [[ $MODE != sound && $MODE != display ]]; then step 'Local ADB reconnection / model guard' connect_tv; fi
 case $MODE in
 setup) step 'Register controller' register; step 'Wireless audit' wireless; step 'Shizuku' shizuku; step 'DevSwitch' app; if [[ $ACTION != fast ]]; then step 'Four development sources' sources; fi; step 'Compact baseline' scan; step 'Upgrade gates' upgrade;;
 deps) :;; adb) step 'Wireless audit' wireless;; shizuku) step 'Shizuku' shizuku;; app) step 'DevSwitch' app; if [[ $ACTION == grant ]]; then step 'Verified direct settings grant' grant_app; fi;; open) step 'Open DevSwitch' open_app;; sources) step 'Four development sources' sources;; scan) step 'Compact baseline' scan;; sound) step 'Sound profile' sound;; display) step 'Display profile' display;; av) step 'AV comparison' av_snapshot;; optimize) step 'Debloat screening' optimize;; upgrade) step 'Upgrade gates' upgrade;; esac
 printf '\nSUMMARY: PASS=%s PARTIAL=%s FAILED=%s SKIPPED=%s\n' "$OK" "$PART" "$FAIL" "$SKIP"
 echo 'No automatic wireless toggle, pairing, system APK replacement, flash, unlock or reboot.'
 (( PART+FAIL+SKIP==0 ))
}
main 2>&1 | tee "$TMP"
psrc=("${PIPESTATUS[@]}"); rc=${psrc[0]}; (( psrc[1]==0 )) || { echo 'Logging failed'; exit 1; }
# Accumulate compact runs in one version-matched report, not recursive legacy dumps.
if [[ -f $REPORT ]]; then cat "$REPORT" "$TMP" > "$TMP.join" && mv -f "$TMP.join" "$TMP" || exit 1; fi
mv -f "$TMP" "$REPORT" || exit 1
bytes=$(wc -c < "$REPORT" | tr -d ' '); hash=$(sha256sum "$REPORT" | awk '{print $1}')
printf 'REPORT: dev67.txt\nFILE SIZE: %s bytes\nSHA256: %s\n' "$bytes" "$hash"
awk -v n="$bytes" 'BEGIN{printf "SIZE: %.3f KB | %.3f KiB | %.6f MB\n",n/1000,n/1024,n/1000000}'
# Hash-verified atomic remote replacement; previous report untouched on failed push.
if [[ $(prop ro.product.device 2>/dev/null) == G05 && $(prop ro.build.version.incremental 2>/dev/null) == AR71 && $(prop ro.build.version.sdk 2>/dev/null) == 30 ]]; then
  if A shell mkdir -p /sdcard/Download/TCL && A push "$REPORT" "$REMOTE.part" && [[ $(A shell sha256sum "$REMOTE.part" | tr -d '\r' | awk '{print $1}') == "$hash" ]] && A shell mv "$REMOTE.part" "$REMOTE"; then echo "VERIFIED: $REMOTE"; else echo "Export failed; report retained locally: $REPORT"; rc=1; fi
else echo "ADB unavailable; local report retained: $REPORT"; rc=1; fi
exit "$rc"
