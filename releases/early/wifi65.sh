#!/data/data/com.termux/files/usr/bin/bash
# TCL Advanced System v0.6.5 / parent v0.6.4 — targeted read-only wireless audit
set -u -o pipefail
umask 077
S=127.0.0.1:5555
D="$HOME/.tcl-system"
R="$D/wifi65.txt"
O=/sdcard/Download/TCL/wifi65.txt
mkdir -p "$D" || exit 1
command -v adb >/dev/null && command -v timeout >/dev/null && command -v sha256sum >/dev/null || { echo 'Missing verified Termux dependency'; exit 1; }
A=(adb -s "$S")
timeout 10 adb connect "$S" || :
board=$(timeout 10 "${A[@]}" shell getprop ro.product.device | tr -d '\r')
[ "$board" = G05 ] || { echo 'G05 not reachable; no changes made'; exit 1; }
probe(){
  printf '\n--- %s ---\n' "$1"; shift
  timeout 20 "$@" 2>&1; local rc=$?
  printf 'exit=%s (missing paths may be normal)\n' "$rc"
}
{
  printf 'TCL Advanced System v0.6.5 | parent v0.6.4\nMode: wireless read-only qualification | %s\n' "$(date -Iseconds)"
  probe 'ADB client' adb version
  probe 'Native support and state' "${A[@]}" shell 'cmd adb is-wifi-supported; cmd adb is-wifi-qr-supported; for k in ro.adb.secure ro.debuggable init.svc.adbd init.svc.mdnsd persist.adb.tls_server.enable service.adb.tls.port service.adb.tcp.port; do printf "%s=" "$k"; getprop "$k"; done; printf "adb_wifi_enabled="; settings get global adb_wifi_enabled'
  probe 'Candidate UI components (resolution only)' "${A[@]}" shell 'for c in "com.android.systemui/.wifi.WifiDebuggingActivity" "com.android.settings/.Settings\$WirelessDebuggingActivity"; do echo "$c"; cmd package resolve-activity --brief -n "$c"; done; cmd package resolve-activity --brief -a android.settings.WIRELESS_DEBUGGING_SETTINGS; for p in com.android.tv.settings com.android.settings com.android.systemui com.tcl.settings; do echo "$p"; pm path "$p"; done'
  probe 'Daemon / pairing / TLS / mDNS filenames (not contents)' "${A[@]}" shell 'for d in /system/bin /system/lib /system/lib64 /apex/com.android.adbd/bin /apex/com.android.adbd/lib /apex/com.android.adbd/lib64; do [ -d "$d" ] || continue; echo "$d"; ls "$d" | grep -iE "(^adbd$|adb.*(pair|tls|auth|mdns)|libadb|libssl|libcrypto|mdnsd)" || :; done; ls -d /apex/*adbd* 2>/dev/null || :'
  probe 'Shell debugging permission evidence' "${A[@]}" shell 'dumpsys package com.android.shell | grep -i MANAGE_DEBUGGING'
  probe 'Client mDNS backend' adb mdns check
  probe 'Shizuku installation and process presence' "${A[@]}" shell 'pm path moe.shizuku.privileged.api; ps -A | grep -i shizuku || :'
  echo 'No toggles, pairing, APK installs, key reads, framework writes or reboots performed.'
  echo 'File names and feature flags do not prove successful pairing; static libraries may be linked into binaries. Deployment HOLD.'
} | tee "$R"
[ "${PIPESTATUS[1]}" -eq 0 ] || { echo 'Report write failed'; exit 1; }
bytes=$(wc -c < "$R" | tr -d ' ')
hash=$(sha256sum "$R" | cut -d ' ' -f 1)
printf '\nReport: wifi65.txt\nBytes: %s\nSHA256: %s\n' "$bytes" "$hash"
if timeout 10 "${A[@]}" shell mkdir -p /sdcard/Download/TCL && timeout 20 "${A[@]}" push "$R" "$O"; then
  remote=$(timeout 15 "${A[@]}" shell sha256sum "$O" | tr -d '\r' | cut -d ' ' -f 1)
  if [ "$hash" = "$remote" ]; then echo "VERIFIED: $O"; else echo 'Export checksum not verified'; exit 1; fi
else echo "Export failed; local report: $R"; exit 1; fi
