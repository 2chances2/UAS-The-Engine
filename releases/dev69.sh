#!/data/data/com.termux/files/usr/bin/bash
# TCL_ADVANCED_SYSTEM_DEP_MANAGER
# TCL Advanced System v0.6.9 | parent 0.6.8 | reporting revision 2
# AIO terminal integration. No replacement system APKs, no flash/unlock.
set -uo pipefail
umask 077
VERSION=0.6.9
MODE=${1:-startup}; ACTION=${2:-}; GROUP=${3:-standard}
ROOT="$HOME/.tcl-system"; SERIAL=127.0.0.1:5555
REPORT_DIR="$ROOT/reports"; REMOTE_DIR=/sdcard/Download/TCL
NAME=dev69.txt; REPORT="$ROOT/$NAME"; REMOTE="$REMOTE_DIR/$NAME"
SELF=${BASH_SOURCE[0]}
export ANDROID_SERIAL="$SERIAL"
menu(){ cat <<'MENU'
TCL Advanced System v0.6.9 — all-in-one terminal controller
  tcl startup                Install missing boot add-on, register and test startup
  tcl setup                  Dependencies + wireless audit + Shizuku + DevSwitch + sources + startup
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
  tcl status / report        Read consolidated v0.6.9 report
  tcl boot run               Resume only authorized ADB / Shizuku; no downloads
  tcl boot enable            Install compatible Termux:Boot and register hook
  tcl boot disable           Remove our startup hook only
  tcl boot status            Show startup hook and boot state
  tcl profile save           Capture existing working defaults (read-only)
  tcl profile check          Compare current state with captured defaults
  tcl menu                   This menu
No system APK replacement, forced pairing, firmware flashing or unlock.
MENU
}
case "$MODE" in help|menu|--help|-h) menu; exit 0;; status|report) [[ -f "$REPORT" ]] || { echo 'No consolidated dev69.txt yet'; exit 1; }; cat -- "$REPORT"; exit $?;; esac
case "$MODE" in startup|setup|deps|adb|shizuku|app|open|sources|scan|sound|display|av|optimize|upgrade|boot|profile) ;; *) menu; exit 2;; esac
case "$MODE:$ACTION" in app:|app:grant|deps:check|deps:install|deps:repair|setup:|setup:fast|av:before|av:after|boot:run|boot:enable|boot:disable|boot:status|profile:save|profile:check) ;; app:*|deps:*|setup:*|av:*|boot:*|profile:*) menu; exit 2;; esac
case "$GROUP" in standard|analysis) ;; *) menu; exit 2;; esac
[[ ${PREFIX:-} == /data/data/com.termux/files/usr || ${PREFIX:-} == /data/user/0/com.termux/files/usr ]] || { echo 'Run in native Termux.'; exit 2; }
mkdir -p "$ROOT" "$REPORT_DIR" || exit 1
for old in "$ROOT/lock" "$ROOT/lock67" "$ROOT/lock68"; do
 [[ ! -d "$old" ]] || { echo "Earlier controller lock present: $old; stop concurrent controller first."; exit 1; }
done
LOCK="$ROOT/lock69"
mkdir "$LOCK" 2>/dev/null || { echo "Controller lock exists: $LOCK. Check no run active before removing it."; exit 1; }
printf '%s\n' "$$" > "$LOCK/pid"
TMP=$(mktemp "$REPORT_DIR/.dev69.XXXXXX") || { rm -f "$LOCK/pid"; rmdir "$LOCK"; exit 1; }
SIM=$(mktemp "$ROOT/.apt69.XXXXXX") || { rm -f "$LOCK/pid"; rmdir "$LOCK"; exit 1; }
trap 'rm -f "$SIM" "$LOCK/pid"; rmdir "$LOCK" 2>/dev/null || :; [[ ! -f "$TMP" ]] || echo "Local unfinished report: $TMP"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
OP="$MODE${ACTION:+-$ACTION}"
OP=${OP//[^a-zA-Z0-9_-]/_}
RUN_ID="$(date +%Y%m%d-%H%M%S)-${TMP##*.}"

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
  dpkg-query -W -f='${Package} ${Version}\n' > "$ROOT/packages-before-69-$RUN_ID.txt" || { echo 'STOP: could not record package inventory.'; return 1; }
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
 local -a starters=(native legacy init)
 [[ $MODE != boot ]] || starters=(native legacy)
 for starter in "${starters[@]}"; do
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
 tmp=$(mktemp "$ROOT/.grant69.XXXXXX") || return 1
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
av_snapshot(){ require_tv || return $?; local out="$ROOT/av69-$ACTION.txt" ns tmp rc=0
 tmp=$(mktemp "$ROOT/.av69.XXXXXX") || return 1
 for ns in system global secure; do
   echo "[$ns]" >> "$tmp"
   A shell settings list "$ns" | tr -d '\r' | awk -F= 'tolower($1) ~ /(audio|sound|dolby|dts|bass|treble|equaliz|dialog|surround|loudness|volume|earc|hdmi|picture|backlight|brightness|contrast|gamma|color_temp|local_dimming|motion|hdr)/ && tolower($1) !~ /(url|token|secret|password|cert|key|account|device_id|address|serial|mac|ringtone|notification_sound)/' | sort >> "$tmp" || rc=1
 done
 if ((rc)); then echo 'Snapshot incomplete; keeping previous valid snapshot'; rm -f "$tmp"; return 2; fi
 mv -f "$tmp" "$out" || return 1
 if [[ $ACTION == after ]]; then [[ -f $ROOT/av69-before.txt ]] || { echo 'Baseline unavailable'; return 2; }; diff -u "$ROOT/av69-before.txt" "$out"; local d=$?; (( d<=1 )) || return 1; else echo 'Baseline captured; adjust manually, then tcl av after.'; fi
 echo 'Private native controls may not appear in Settings database.'
}
register(){ local dest="$PREFIX/bin/tcl" tmp
 if [[ -e $dest || -L $dest ]]; then [[ ! -L $dest ]] && grep -qx '# TCL_ADVANCED_SYSTEM_DEP_MANAGER' "$dest" || { echo 'Existing unrelated tcl command preserved'; return 2; }; fi
 [[ "$SELF" -ef "$dest" ]] && return 0
 tmp=$(mktemp "$PREFIX/bin/.tcl69.XXXXXX") || return 1
 if cat "$SELF" > "$tmp" && chmod 700 "$tmp" && bash -n "$tmp" && mv -f "$tmp" "$dest"; then echo 'Registered tcl v0.6.9'; else rm -f "$tmp"; return 1; fi
}

BOOT_HOOK="$HOME/.termux/boot/90-tcl-advanced-system"
PROFILE="$ROOT/default-profile.txt"
boot_connect(){
 local n
 for n in 1 2 3 4 5 6; do
   echo "Boot connection attempt $n/6"
   if [[ $(timeout 8 adb -s "$SERIAL" get-state 2>/dev/null || :) != device ]]; then
     timeout 10 adb connect "$SERIAL" || :
   fi
   if [[ $(timeout 8 adb -s "$SERIAL" get-state 2>/dev/null || :) == device ]]; then
     connect_tv || return 1
     if [[ $(prop sys.boot_completed) == 1 ]]; then return 0; fi
     TV=0
   fi
   [[ $n == 6 ]] || sleep 10
 done
 echo 'Boot incomplete or existing authorized ADB unavailable; no debugging settings changed.'
 return 1
}
boot_uid(){
 local pkg=$1
 A shell pm list packages -U --user 0 "$pkg" | tr -d '\r' | awk -v p="package:$pkg" '$1==p && $2 ~ /^uid:[0-9]+$/ {sub(/^uid:/,"",$2);print $2;exit}'
}
boot_compatible(){
 local t b
 t=$(boot_uid com.termux) || return 1; b=$(boot_uid com.termux.boot) || return 1
 [[ $t =~ ^[0-9]+$ && $b == "$t" ]] || { echo 'Termux:Boot shared UID not verified; no hook registered.'; return 1; }
 echo 'Termux and Termux:Boot share Android UID; platform compatibility verified.'
}
boot_apk(){
 require_tv || return $?
 local fdhash=6f7cf9b94f539d3efd4af3544ff819947b49395275d8cfa7e5f80de14f3d9cf8
 local ghhash=97e6d336f05b59f7cb25e8efa7173e0a6e665f3022b75c6d55a69b6399ecacc8
 local source hint order shared variant expected apk tmp url result
 local -a urls
 if A shell pm path com.termux.boot | grep -q '^package:'; then
   echo 'Existing Termux:Boot retained.'; boot_compatible || return 2
   return 0
 fi
 space || { echo 'Storage below 2.5 GiB reserve'; return 2; }
 shared=$(A shell dumpsys package com.termux | grep -E 'sharedUser(Id)?[=:].*com\.termux([/ }]|$)' | head -n 1 || :)
 if [[ -z $shared ]]; then echo 'Cannot verify original Termux sharedUserId=com.termux; no plugin installation.'; return 2; fi
 hint=${TERMUX_APK_RELEASE:-unknown}; echo "Termux release hint: $hint (not proof of signing key)"
 case ${hint,,} in *github*) order='github fdroid';; *play*) echo 'Google Play build may use incompatible signing; preserve it. No automatic plugin installation.'; return 2;; *) order='fdroid github';; esac
 for variant in $order; do
   case $variant in
    fdroid) expected=$fdhash; urls=(https://f-droid.org/repo/com.termux.boot_1000.apk https://cloudflare.f-droid.org/repo/com.termux.boot_1000.apk);;
    github) expected=$ghhash; urls=('https://github.com/termux/termux-boot/releases/download/v0.8.1/termux-boot-app_v0.8.1+github.debug.apk');;
   esac
   apk="$ROOT/termux-boot-081-$variant.apk"
   if [[ ! -f $apk || $(sha256sum "$apk" | awk '{print $1}') != "$expected" ]]; then
     tmp=$(mktemp "$ROOT/.bootapk69.XXXXXX") || return 1
     for url in "${urls[@]}"; do
       echo "Fetch official $variant build: $url"
       if curl --fail --location --proto '=https' --proto-redir '=https' --connect-timeout 12 --max-time 90 --retry 1 --max-filesize 2000000 -o "$tmp" "$url" && [[ $(sha256sum "$tmp" | awk '{print $1}') == "$expected" ]]; then
         mv -f "$tmp" "$apk" || return 1; break
       fi
       echo 'Download failed or hash mismatch; not installing those bytes.'
     done
     if [[ -f $tmp ]]; then
       A pull "/sdcard/Download/termux-boot-081-$variant.apk" "$tmp" || :
       if [[ $(sha256sum "$tmp" | awk '{print $1}') == "$expected" ]]; then mv -f "$tmp" "$apk" || return 1; else rm -f "$tmp"; fi
     fi
   fi
   [[ -f $apk && $(sha256sum "$apk" | awk '{print $1}') == "$expected" ]] || { echo "$variant verified APK unavailable"; continue; }
   echo "Pinned APK hash verified: $expected"
   result=$(A install "$apk" 2>&1); printf '%s\n' "$result"
   if A shell pm path com.termux.boot | grep -q '^package:'; then boot_compatible || return 2; echo 'Termux:Boot installed and shared UID verified.'; return 0; fi
   if [[ $result == *INSTALL_FAILED_SHARED_USER_INCOMPATIBLE* || $result == *INSTALL_FAILED_UPDATE_INCOMPATIBLE* ]]; then echo 'Android rejected signing compatibility; trying other pinned source if available.'; continue; fi
   if [[ $result == *'failed to connect'* || $result == *'device offline'* || $result == *'not found'* ]]; then connect_tv || return 2; fi
   echo 'Trying non-streaming installation once (no uninstall, downgrade or signature bypass).'
   result=$(A install --no-streaming "$apk" 2>&1); printf '%s\n' "$result"
   if A shell pm path com.termux.boot | grep -q '^package:'; then boot_compatible || return 2; echo 'Termux:Boot installed and shared UID verified.'; return 0; fi
 done
 echo 'No compatible verified Termux:Boot installed. Existing Termux unchanged.'; return 2
}
boot_initialize(){
 require_tv || return $?
 boot_compatible || return 2
 local state result
 state=$(A shell dumpsys package com.termux.boot | grep -m 1 'User 0:' || :)
 echo "Initial boot add-on user state: $state"
 if [[ $state != *'stopped=false'* || $state == *'notLaunched=true'* ]]; then
   result=$(A shell am start -W -n com.termux.boot/.BootActivity 2>&1); printf '%s\n' "$result"
   if [[ $result == *Error* || $result == *Exception* || $result == *'unable to resolve'* ]]; then
     A shell monkey -p com.termux.boot -c android.intent.category.LAUNCHER 1 || return 2
   fi
   sleep 2
   state=$(A shell dumpsys package com.termux.boot | grep -m 1 'User 0:' || :)
   echo "After launch: $state"
   A shell am start -n com.termux/.app.TermuxActivity >/dev/null 2>&1 || :
 fi
 [[ $state == *'stopped=false'* && $state != *'notLaunched=true'* ]] || { echo 'First launch not verified; hook not registered.'; return 2; }
 echo 'Termux:Boot initialization state verified (actual boot broadcast still untested).'
}

boot_enable(){
 require_tv || return $?
 local temp
 boot_apk || return $?
 boot_initialize || return $?
 shizuku_running || shizuku || { echo 'Shizuku manual start unverified; no boot hook enabled.'; return 2; }
 register || return 1
 mkdir -p "$HOME/.termux/boot" || return 1
 if [[ -e "$BOOT_HOOK" || -L "$BOOT_HOOK" ]]; then
   [[ ! -L "$BOOT_HOOK" ]] && grep -qx '# TCL_ADVANCED_SYSTEM_BOOT_HOOK' "$BOOT_HOOK" || { echo 'Unrelated hook preserved'; return 2; }
 fi
 temp=$(mktemp "$ROOT/.boot-hook.XXXXXX") || return 1
 {
   printf '#!%s/bin/bash\n' "$PREFIX"
   printf '# TCL_ADVANCED_SYSTEM_BOOT_HOOK\n'
   printf 'export PREFIX=%q HOME=%q\n' "$PREFIX" "$HOME"
   printf 'export PATH="$PREFIX/bin:/system/bin"\n'
   printf 'exec "$PREFIX/bin/tcl" boot run\n'
 } >"$temp"
 if bash -n "$temp" && chmod 700 "$temp" && mv -f "$temp" "$BOOT_HOOK"; then
   echo 'Hook installed. Termux:Boot initialized. Actual boot delivery not yet tested.'
 else rm -f "$temp"; return 1; fi
}
boot_disable(){
 if [[ -e "$BOOT_HOOK" || -L "$BOOT_HOOK" ]]; then
   [[ ! -L "$BOOT_HOOK" ]] && grep -qx '# TCL_ADVANCED_SYSTEM_BOOT_HOOK' "$BOOT_HOOK" || { echo 'Unrelated hook preserved'; return 2; }
   rm -f "$BOOT_HOOK" || return 1
 fi
 echo 'Our boot hook disabled; installed applications and settings unchanged.'
}
boot_status(){
 local rc=0 state
 if [[ -f "$BOOT_HOOK" && ! -L "$BOOT_HOOK" ]] && grep -qx '# TCL_ADVANCED_SYSTEM_BOOT_HOOK' "$BOOT_HOOK"; then echo 'TCL boot hook registered'; else echo 'TCL boot hook not registered'; rc=2; fi
 if (( TV )); then
   boot_compatible || rc=2
   state=$(A shell dumpsys package com.termux.boot | grep -m 1 'User 0:' || :)
   echo "Boot add-on state: $state"
   if [[ $state != *'stopped=false'* || $state == *'notLaunched=true'* ]]; then rc=2; fi
   if ! A shell pm list packages -e --user 0 com.termux.boot | grep -qx 'package:com.termux.boot'; then echo 'Boot add-on not verified enabled'; rc=2; fi
   echo "Boot completed=$(prop sys.boot_completed)"
   if shizuku_running; then echo 'Shizuku server process detected'; else echo 'Shizuku server not detected'; rc=2; fi
 else echo 'Live device status unavailable'; return 2; fi
 echo 'Registration and live status only; actual reboot delivery requires a controlled reboot test.'
 return "$rc"
}
profile_capture(){
 require_tv || return $?
 local out=$1 ns tmp
 tmp=$(mktemp "$ROOT/.profile-av.XXXXXX") || return 1
 # Restrict values to numeric AV settings and exclude identifiers.
 (
  printf '[home]\n'
  A shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tr -d '\r' | tail -n 1 || exit 1
  printf '[display]\n'
  A shell wm size || exit 1
  A shell wm density || exit 1
  printf '[disabled packages]\n'
  A shell pm list packages -d --user 0 | tr -d '\r' | LC_ALL=C sort || exit 1
  for ns in system global secure; do
   printf '[%s AV settings]\n' "$ns"
   A shell settings list "$ns" | tr -d '\r' | awk -F= 'tolower($1) ~ /(audio|sound|dolby|dts|bass|treble|equaliz|dialog|surround|loudness|volume|earc|hdmi|picture|backlight|brightness|contrast|gamma|color_temp|local_dimming|motion|hdr)/ && tolower($1) !~ /(url|token|secret|password|cert|key|account|device_id|address|serial|mac|ringtone|notification_sound)/ && $2 ~ /^-?[0-9]+([.][0-9]+)?$/ && NF==2' | LC_ALL=C sort || exit 1
  done
 ) >"$tmp" || { rm -f "$tmp"; return 1; }
 mv -f "$tmp" "$out" || { rm -f "$tmp"; return 1; }
}
profile_save(){
 require_tv || return $?
 if [[ -f "$PROFILE" ]]; then cp -n -- "$PROFILE" "$ROOT/default-profile-before-69-$RUN_ID.txt" || return 1; fi
 if (profile_capture "$PROFILE"); then echo 'Working profile recorded. Read-only; only visible settings captured, not proprietary TCL calibration data.'; else echo 'Profile capture failed; previous snapshot retained'; return 2; fi
}
profile_check(){
 require_tv || return $?
 [[ -f "$PROFILE" ]] || { echo 'No saved profile; run tcl profile save after setting preferred defaults.'; return 10; }
 local current rc
 current=$(mktemp "$ROOT/.profile-current.XXXXXX") || return 1
 if ! (profile_capture "$current"); then rm -f "$current"; return 2; fi
 diff -u "$PROFILE" "$current"; rc=$?
 rm -f "$current"
 case $rc in 0) echo 'Visible saved defaults match';; 1) echo 'Configuration drift detected; no automatic overrides'; return 2;; *) return 1;; esac
}

main(){
 printf '\n========== RUN %s | %s ==========\nTCL Advanced System v%s | parent v0.6.8 | reporting revision 2\nDate: %s | mode=%s %s\n' "$RUN_ID" "$OP" "$VERSION" "$(date -Iseconds)" "$MODE" "$ACTION"
 df -h "$ROOT" || :
 case $MODE in startup|setup|deps) step 'Terminal dependencies' deps;; esac
 if [[ $MODE == boot && $ACTION == run ]]; then
   step 'Bounded boot readiness / authorized local ADB' boot_connect
 elif [[ $MODE != sound && $MODE != display && ! ( $MODE == boot && $ACTION == disable ) ]]; then
   step 'Local ADB reconnection / model guard' connect_tv
 fi
 case $MODE in
 startup) step 'Register controller' register; step 'Install missing boot APK / initialize / register hook' boot_enable; step 'Resume Shizuku' shizuku; step 'Boot status' boot_status; if [[ -f "$PROFILE" ]]; then step 'Compare saved defaults' profile_check; fi;;
 setup) step 'Register controller' register; step 'Wireless audit' wireless; step 'Shizuku' shizuku; step 'DevSwitch' app; if [[ $ACTION != fast ]]; then step 'Four development sources' sources; fi; step 'Compact baseline' scan; step 'Upgrade gates' upgrade; step 'Install missing boot APK / initialize / register hook' boot_enable;;
 boot) case $ACTION in run) step 'Resume Shizuku without opening apps' shizuku; if [[ -f "$PROFILE" ]]; then step 'Compare saved defaults' profile_check; fi;; enable) step 'Register boot hook' boot_enable;; disable) step 'Disable our boot hook' boot_disable;; status) step 'Boot status' boot_status;; esac;;
 profile) if [[ $ACTION == save ]]; then step 'Capture working profile' profile_save; else step 'Compare working profile' profile_check; fi;;
 deps) :;; adb) step 'Wireless audit' wireless;; shizuku) step 'Shizuku' shizuku;; app) step 'DevSwitch' app; if [[ $ACTION == grant ]]; then step 'Verified direct settings grant' grant_app; fi;; open) step 'Open DevSwitch' open_app;; sources) step 'Four development sources' sources;; scan) step 'Compact baseline' scan;; sound) step 'Sound profile' sound;; display) step 'Display profile' display;; av) step 'AV comparison' av_snapshot;; optimize) step 'Debloat screening' optimize;; upgrade) step 'Upgrade gates' upgrade;; esac
 printf '\nSUMMARY: PASS=%s PARTIAL=%s FAILED=%s SKIPPED=%s\n' "$OK" "$PART" "$FAIL" "$SKIP"
 echo 'No automatic wireless toggle, pairing, system APK replacement, flash, unlock or reboot.'
 (( PART+FAIL+SKIP==0 ))
}
main 2>&1 | tee "$TMP"
psrc=("${PIPESTATUS[@]}"); rc=${psrc[0]}; (( psrc[1]==0 )) || { echo 'Logging failed'; exit 1; }
# One append-only logical history per controller release. Atomic local publish.
# A remote copy may be ahead after a Termux restore; recover its prefix if safe.
# Never overwrite an independently edited or divergent remote report.
export_ready=0; remote_old=ABSENT; base="$REPORT"; remote_copy=''; remote_part=''
if [[ $(prop ro.product.device 2>/dev/null) == G05 && $(prop ro.build.version.incremental 2>/dev/null) == AR71 && $(prop ro.build.version.sdk 2>/dev/null) == 30 ]]; then
  remote_state=$(A shell "if [ -f '$REMOTE' ]; then echo PRESENT; elif [ ! -e '$REMOTE' ]; then echo ABSENT; else echo INVALID; fi" | tr -d '\r') || remote_state=UNKNOWN
  case "$remote_state" in
   ABSENT) export_ready=1;;
   PRESENT)
     remote_copy=$(mktemp "$ROOT/.dev69-remote.XXXXXX") || exit 1
     if A pull "$REMOTE" "$remote_copy"; then
       remote_old=$(sha256sum "$remote_copy" | awk '{print $1}')
       if [[ ! -e "$REPORT" ]]; then
         # Only restore a report that identifies itself as this controller.
         if grep -m 1 -q 'TCL Advanced System v0\.6\.9' "$remote_copy"; then base="$remote_copy"; export_ready=1; fi
       elif [[ -f "$REPORT" && ! -L "$REPORT" ]]; then
         local_n=$(wc -c < "$REPORT"); remote_n=$(wc -c < "$remote_copy")
         if ((remote_n <= local_n)) && cmp -s -n "$remote_n" "$remote_copy" "$REPORT"; then export_ready=1
         elif ((local_n < remote_n)) && cmp -s -n "$local_n" "$REPORT" "$remote_copy"; then base="$remote_copy"; export_ready=1
         fi
       fi
     fi;;
  esac
fi
[[ ! -L "$REPORT" && ( ! -e "$REPORT" || -f "$REPORT" ) ]] || { echo 'Invalid local report path; run log retained'; exit 1; }
joined=$(mktemp "$ROOT/.dev69-joined.XXXXXX") || exit 1
if ( if [[ -f "$base" ]]; then cat -- "$base" || exit 1; fi; cat -- "$TMP" ) > "$joined" && mv -f -- "$joined" "$REPORT"; then
  rm -f -- "$TMP"; [[ -z "$remote_copy" ]] || rm -f -- "$remote_copy"
else echo "Report append failed; run log retained: $TMP"; exit 1; fi
bytes=$(wc -c < "$REPORT" | tr -d ' '); hash=$(sha256sum "$REPORT" | awk '{print $1}')
printf 'REPORT: %s\nFILE SIZE: %s bytes\nSHA256: %s\n' "$NAME" "$bytes" "$hash"
awk -v n="$bytes" 'BEGIN{printf "SIZE: %.3f KB | %.3f KiB | %.6f MB\n",n/1000,n/1024,n/1000000}'
if (( export_ready )); then
  remote_part="$REMOTE_DIR/.dev69-$RUN_ID.part"
  # Stage, verify, and check that the shared copy has not changed since inspection.
  # Hash comparison uses a fresh read; do not embed shell substitutions in guard strings.
  remote_unchanged(){
    if [[ $remote_old == ABSENT ]]; then A shell "test ! -e '$REMOTE'"; else [[ $(A shell sha256sum "$REMOTE" | tr -d '\r' | awk '{print $1}') == "$remote_old" ]]; fi
  }
  if A shell mkdir -p "$REMOTE_DIR" && A shell "test ! -e '$remote_part'" && A push "$REPORT" "$remote_part" && [[ $(A shell sha256sum "$remote_part" | tr -d '\r' | awk '{print $1}') == "$hash" ]] && remote_unchanged && A shell "mv -f '$remote_part' '$REMOTE'" && [[ $(A shell sha256sum "$REMOTE" | tr -d '\r' | awk '{print $1}') == "$hash" ]]; then
    echo "VERIFIED: $REMOTE (consolidated history)"
  else echo "Export failed or shared report changed; local history retained: $REPORT"; rc=1; fi
  A shell "rm -f '$remote_part'" >/dev/null 2>&1 || :
else echo "ADB unavailable or report histories differ; shared report left intact. Local history: $REPORT"; rc=1; fi
exit "$rc"
