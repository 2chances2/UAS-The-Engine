#!/data/data/com.termux/files/usr/bin/bash
# TCL_ADVANCED_SYSTEM_DEP_MANAGER
# v0.6.4 | parent v0.6.3
set -uo pipefail
umask 077
SERIAL=127.0.0.1:5555
VERSION=0.6.4
ROOT="$HOME/.tcl-system"
REPORT_NAME="setup${VERSION#0.}"
REPORT_NAME="${REPORT_NAME//./}.txt"
REPORT="$ROOT/$REPORT_NAME"
REMOTE_REPORT="/sdcard/Download/TCL/$REPORT_NAME"
TARGET="${PREFIX:-}/bin/tcl"
SELF="${BASH_SOURCE[0]}"
MODE="${1:-setup}"
ACTION="${2:-}"
GROUP="${3:-standard}"
if [[ "$MODE" == setup ]]; then GROUP="${2:-standard}"; fi
if [[ "$MODE" == help || "$MODE" == menu || "$MODE" == --help ]]; then
  cat <<'MENU'
TCL Advanced System v0.6.4 — implemented terminal commands
  tcl menu                     Show commands
  tcl deps check               Check standard tools (no installs)
  tcl deps install             Install missing standard tools
  tcl deps install analysis    Standard tools plus Python
  tcl deps check analysis      Check standard tools plus Python
  tcl deps repair              Recheck; targeted reinstall of broken installed tools
  tcl adb                      Read-only Wi-Fi/QR/DSU support checks
  tcl status                   Latest compact report
  tcl report                   Latest compact report
Other Advanced System modules are planned; use existing one.sh for diagnostics.
MENU
  exit 0
fi
if [[ "$MODE" == status || "$MODE" == report ]]; then
  if [[ -f "$REPORT" ]]; then cat "$REPORT"; else echo 'No dependency report yet.'; exit 1; fi
  exit 0
fi
if [[ ! ${PREFIX:-} == /data/data/com.termux/files/usr && ! ${PREFIX:-} == /data/user/0/com.termux/files/usr ]]; then
  echo 'STOP: run in native Termux, not adb shell or a Linux proot.' >&2; exit 2
fi
case "$MODE:$ACTION" in setup:*|deps:check|deps:install|deps:repair|adb:*) ;; *) echo 'Use tcl menu'; exit 2;; esac
case "$GROUP" in standard|analysis) ;; *) echo 'Unknown dependency group'; exit 2;; esac
mkdir -p "$ROOT" || exit 1
if ! mkdir "$ROOT/lock" 2>/dev/null; then echo 'STOP: another setup may be running. Check before removing ~/.tcl-system/lock.'; exit 1; fi
TMP=$(mktemp "$ROOT/.report.XXXXXX") || { rmdir "$ROOT/lock"; exit 1; }
SIM=$(mktemp "$ROOT/.apt.XXXXXX") || { rm -f "$TMP"; rmdir "$ROOT/lock"; exit 1; }
trap 'rm -f "$TMP" "$SIM"; rmdir "$ROOT/lock" 2>/dev/null || :' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
# package:commands. Only install when a required executable is missing or broken.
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
  apt-get -o APT::Update::Error-Mode=any update || { echo 'STOP: package index refresh failed. Check network/mirror; no forced repair.'; return 1; }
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
    apt-get -y "${opts[@]}" install "${fresh[@]}" || { echo 'INSTALL FAILED: inspect package state; no forced rollback.'; return 1; }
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
      apt-get -y "${opts[@]}" --reinstall install "${repair[@]}" || { echo 'REPAIR FAILED: inspect package state.'; return 1; }
    fi
  fi
  return 0
}
adb_check(){
  if ! check_tool adb; then echo 'ADB unavailable'; return 1; fi
  local state model
  state=$(timeout 10 adb -s "$SERIAL" get-state 2>/dev/null || :)
  if [[ "$state" != device ]]; then timeout 15 adb connect "$SERIAL" || :; fi
  state=$(timeout 10 adb -s "$SERIAL" get-state 2>/dev/null || :)
  [[ "$state" == device ]] || { echo 'ADB connection not ready; no TV changes.'; return 1; }
  model=$(timeout 10 adb -s "$SERIAL" shell getprop ro.product.device | tr -d '\r' || :)
  [[ "$model" == G05 ]] || { echo "STOP: expected G05, got $model"; return 1; }
  echo 'G05 local ADB verified. Port 5555 retained.'
  timeout 25 adb -s "$SERIAL" shell 'echo "Android API:"; getprop ro.build.version.sdk; echo "Wi-Fi support:"; cmd adb is-wifi-supported; echo "QR support:"; cmd adb is-wifi-qr-supported; echo "Wireless enabled:"; settings get global adb_wifi_enabled; echo "TLS port:"; getprop service.adb.tls.port; echo "Wireless Settings resolver:"; cmd package resolve-activity --brief -a android.settings.WIRELESS_DEBUGGING_SETTINGS; echo "DSU service:"; service check dynamic_system; echo "DSU status:"; gsi_tool status; echo "Shizuku package:"; pm path moe.shizuku.privileged.api' || { echo 'One or more ADB probes unavailable; review above.'; return 1; }
}
register(){
  if [[ -e "$TARGET" || -L "$TARGET" ]]; then
    if [[ -L "$TARGET" ]] || ! grep -q '^# TCL_ADVANCED_SYSTEM_DEP_MANAGER$' "$TARGET" 2>/dev/null; then echo 'Existing tcl command is not ours; not overwritten. Use bash ~/setup64.sh.'; return 1; fi
  fi
  if [[ "$SELF" -ef "$TARGET" ]]; then echo 'tcl command already registered.'; return 0; fi
  local p
  p=$(mktemp "$PREFIX/bin/.tcl.XXXXXX") || return 1
  if cat "$SELF" > "$p" && chmod 700 "$p" && bash -n "$p" && mv -f "$p" "$TARGET"; then echo 'Registered tcl command in Termux only.'; else rm -f "$p"; return 1; fi
}
main(){
  local rc=0 install_rc=0
  printf 'TCL Advanced System v%s | parent v0.6.3\n' "$VERSION"
  printf 'Date: %s | Mode: %s %s | Group: %s\n' "$(date -Iseconds)" "$MODE" "$ACTION" "$GROUP"
  printf 'Termux ABI: %s\n' "$(dpkg --print-architecture 2>/dev/null || uname -m)"
  df -h "$PREFIX" || :
  if [[ "$MODE" != adb ]]; then
    echo '--- Dependency check ---'; check_deps
    if [[ "$MODE" == setup || "$ACTION" == install || "$ACTION" == repair ]]; then
      install_deps || install_rc=1
      echo '--- Final verification ---'; check_deps
    fi
    ((${#MISSING[@]} == 0 && install_rc == 0)) || rc=1
    if [[ "$MODE" == setup ]]; then register || rc=1; fi
  fi
  echo '--- Local TV capability check (read-only) ---'; adb_check || rc=1
  echo 'No Android settings, APKs, firmware, bootloader, or security policy changed.'
  echo 'No persistent background service requested. No restart required for this setup. DSU deployment HOLD.'
  if (( rc == 0 )); then echo 'RESULT: completed selected checks; inspect individual capability results.'; else echo 'RESULT: partial or blocked; inspect report before proceeding.'; fi
  return "$rc"
}
main 2>&1 | tee "$TMP"
pipeline_rc=("${PIPESTATUS[@]}")
rc=${pipeline_rc[0]}
if (( pipeline_rc[1] != 0 )); then echo "Report logging failed; no export." >&2; exit 1; fi
# Keep one latest compact report per version; prior versions and recovery files untouched.
if ! mv -f "$TMP" "$REPORT"; then echo 'Local report save failed'; exit 1; fi
if check_tool adb && [[ "$(timeout 10 adb -s "$SERIAL" shell getprop ro.product.device 2>/dev/null | tr -d '\r')" == G05 ]]; then
  if timeout 15 adb -s "$SERIAL" shell mkdir -p /sdcard/Download/TCL && timeout 30 adb -s "$SERIAL" push "$REPORT" "$REMOTE_REPORT"; then
    a=$(sha256sum "$REPORT" | awk '{print $1}')
    b=$(timeout 15 adb -s "$SERIAL" shell sha256sum "$REMOTE_REPORT" | tr -d '\r' | awk '{print $1}')
    if [[ -n "$a" && "$a" == "$b" ]]; then echo "VERIFIED: $REMOTE_REPORT"; else echo 'Export hash not verified; local report retained.'; rc=1; fi
  else echo 'Export unavailable; local report retained.'; rc=1; fi
else echo 'Export unavailable; local report retained.'; rc=1; fi
printf 'Local report: %s\n' "$REPORT"
exit "$rc"
