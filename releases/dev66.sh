#!/usr/bin/env bash
# TCL Advanced System v0.6.6 | parent v0.6.5
set -u -o pipefail
umask 077
MODE=${1:-setup}
case "$MODE" in setup|sources|status|shizuku|app) ;; *) echo 'Usage: dev66.sh [setup|sources|status|shizuku|app]'; exit 2;; esac
D=127.0.0.1:5555
W="$HOME/.tcl-system"
mkdir -p "$W" || exit 1
R="$W/dev66.txt"
touch "$R" || exit 1
exec 3>&1 4>&2
exec > >(tee -a "$R") 2>&1
TEEPID=$!
# Append runs of this version; preserve setup evidence when fetching sources.
A(){ timeout 60 adb -s "$D" "$@"; }
log(){ printf '\n--- %s ---\n' "$*"; }
failed=0
mark(){ echo "PARTIAL: $*"; failed=1; }
export ANDROID_SERIAL="$D"
printf "\n"
echo "TCL Advanced System v0.6.6 | parent v0.6.5 | $MODE | $(date -Iseconds)"
for c in adb curl git sha256sum timeout; do command -v "$c" >/dev/null || { echo "Missing $c; run tcl deps check"; exit 1; }; done
adb connect "$D" || :
[[ $(A get-state 2>/dev/null) == device ]] || { echo 'Local ADB unavailable'; exit 1; }
[[ $(A shell getprop ro.product.device | tr -d '\r') == G05 ]] || { echo 'Wrong device; stop'; exit 1; }
[[ $(A shell getprop ro.build.version.sdk | tr -d '\r') == 30 ]] || { echo 'Expected Android 11; stop'; exit 1; }
space(){ local k; k=$(df -Pk "$HOME" | awk 'END {print $4}'); [[ $k =~ ^[0-9]+$ ]] && (( k >= 2621440 )); }
shizuku(){
 log 'Shizuku startup (installed package only)'
 A shell 'dumpsys package moe.shizuku.privileged.api | grep -m 1 versionName' || :
 if A shell 'pidof shizuku_server' >/dev/null 2>&1; then echo 'Server process already present; verify app status'; return 0; fi
 # Official 13.6 startup library; do not guess a fixed randomized APK path.
 A shell 'p=$(pm path moe.shizuku.privileged.api | sed -n "s/^package://p" | head -n 1); [ -n "$p" ] || exit 3; for f in "${p%/*}"/lib/arm/libshizuku.so "${p%/*}"/lib/*/libshizuku.so; do if [ -x "$f" ]; then echo "Native starter: $f"; exec "$f"; fi; done; for f in /sdcard/Android/data/moe.shizuku.privileged.api/start.sh /sdcard/Android/data/moe.shizuku.privileged.api/files/start.sh; do if [ -r "$f" ]; then echo "Legacy starter: $f"; exec sh "$f"; fi; done; echo "No readable installed starter; open Shizuku or inspect official version"; exit 4' || { mark 'Shizuku starter failed'; return 1; }
 sleep 2
 A shell 'ps -A | grep -i shizuku' || mark 'Server process not confirmed'
 echo 'Confirm Shizuku running in app; process presence alone is not a functional API test.'
}
app(){
 log 'DevSwitch 1.4 (F-Droid, package app.devswitch)'
 if A shell pm path app.devswitch | grep -q '^package:'; then echo 'Already installed; keeping existing app.'; else
  space || { mark 'Storage below 2.5 GiB reserve'; return 1; }
  local apk="$W/devswitch-1.4.apk"
  curl --fail --location --proto '=https' --proto-redir '=https' --connect-timeout 20 --max-time 180 --max-filesize 15000000 -o "$apk.part" 'https://f-droid.org/repo/app.devswitch_6.apk' || { rm -f "$apk.part"; mark 'Download failed; use F-Droid app page through phone'; return 1; }
  mv -f "$apk.part" "$apk" || return 1
  sha256sum "$apk"; echo 'Local hash records bytes; independent signer comparison not performed.'
  A install "$apk" || { mark 'APK install failed'; return 1; }
 fi
 A shell 'pm path app.devswitch; dumpsys package app.devswitch | grep -m 1 versionName' || mark 'Package verification failed'
 echo 'Open app and approve Shizuku permission yourself. No debugging switch changed by this script.'
}
source_one(){
 local n=$1 u=$2 b=${3:-} p="$W/sources/$1"; local -a args=(clone --depth 1 --single-branch)
 log "Source: $n"
 if [[ -d "$p/.git" ]]; then echo 'Reusing existing checkout (not updating)'; git -C "$p" remote get-url origin; git -C "$p" rev-parse HEAD; return; fi
 [[ ! -e "$p" && ! -e "$p.partial" ]] || { mark "Existing partial checkout $p; review manually"; return; }
 space || { mark 'Storage below 2.5 GiB reserve'; return; }
 [[ -z "$b" ]] || args+=(--branch "$b")
 timeout 600 git "${args[@]}" "$u" "$p.partial" && mv "$p.partial" "$p" && git -C "$p" rev-parse HEAD || mark "Source checkout failed: $n"
}
case "$MODE" in
 setup) shizuku || :; app || :;;
 shizuku) shizuku || :;;
 app) app || :;;
 sources) mkdir -p "$W/sources"; source_one DevSwitch https://github.com/retransmit/DevSwitch.git; source_one TvSettings https://android.googlesource.com/platform/packages/apps/TvSettings android11-release; source_one Settings https://android.googlesource.com/platform/packages/apps/Settings android11-gsi; source_one Shizuku https://github.com/RikkaApps/Shizuku.git v13.6.0; echo 'Source reference only; no builds or system APK replacement.';;
 status) :;;
esac
log 'Final status'
A shell 'pm path moe.shizuku.privileged.api; pm path app.devswitch; cmd adb is-wifi-supported; cmd adb is-wifi-qr-supported; settings get global adb_wifi_enabled; getprop service.adb.tls.port; gsi_tool status' || mark 'Some status probes failed'
A get-state || mark 'ADB link not confirmed'
echo 'Legacy ADB retained; no firmware changes, no toggle or reboot. Pairing remains unqualified.'
echo "RESULT: $([[ $failed == 0 ]] && echo 'selected steps completed; inspect status' || echo 'partial; inspect errors')"
# tee receives EOF when the main stdout/stderr descriptors are closed.
exec 1>&3 2>&4
wait "$TEEPID" || { echo "Report write failed: $R"; exit 1; }
bytes=$(wc -c < "$R" | tr -d ' ')
hash=$(sha256sum "$R" | awk '{print $1}')
echo "REPORT: dev66.txt | FILE SIZE: $bytes bytes | SHA256: $hash"
O=/sdcard/Download/TCL/dev66.txt
A shell mkdir -p /sdcard/Download/TCL && A push "$R" "$O.part" && [[ $(A shell sha256sum "$O.part" | awk '{print $1}') == "$hash" ]] && A shell mv "$O.part" "$O" && echo "VERIFIED: $O" || { echo "Export failed; local report retained: $R"; failed=1; }
exit "$failed"
