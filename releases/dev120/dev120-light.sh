#!/data/data/com.termux/files/usr/bin/bash
# DEV119 narrowly scoped boot service; manual DEV100 commands preserved.
set -u
umask 077
export HOME=/data/data/com.termux/files/home PREFIX=/data/data/com.termux/files/usr
export PATH="$PREFIX/bin:/system/bin"
D="$HOME/dev119-stage"; mkdir -p "$D" || exit 1
case "${1:-status}" in boot|test|status) ;; *) echo 'Unsupported mode'; exit 64;; esac
mode="${1:-status}"
A(){ timeout 6 adb -s 127.0.0.1:5555 "$@"; }
prop(){ A shell getprop "$1" | tr -d '\r'; }
guard(){
 [[ -z ${ADB_VENDOR_KEYS:-}${ADB_SERVER_SOCKET:-}${ANDROID_ADB_SERVER_PORT:-}${ANDROID_ADB_SERVER_ADDRESS:-} ]] || return 2
 local f="$HOME/.tcl-system/adb87-public.sha256" p="$HOME/.android/adbkey.pub"
 [[ -f "$f" && ! -L "$f" && -f "$p" && ! -L "$p" ]] || return 2
 [[ "$(sha256sum "$p" | cut -d' ' -f1)" == "$(cat "$f")" ]] || return 2
}
ready(){
 local s i
 for i in 1 2 3; do
  echo "ATTEMPT=$i/3"
  s=$(A get-state 2>/dev/null || :)
  if [[ $s == unauthorized ]]; then echo 'HOLD authorization'; return 2; fi
  if [[ $s != device && $mode == boot ]]; then timeout 5 adb connect 127.0.0.1:5555 || :; s=$(A get-state 2>/dev/null || :); fi
  if [[ $s == device ]]; then
   [[ "$(prop ro.product.device)" == G05 && "$(prop ro.build.version.incremental)" == AR71 && "$(prop ro.build.version.sdk)" == 30 && "$(prop ro.product.board)" == C05 && "$(prop ro.board.platform)" == mt5889 && "$(prop ro.product.name)" == G05_4K_US && "$(prop ro.software.version_id)" == V8-T615T02-LF1V305* && "$(A shell id -u | tr -d '\r')" == 2000 ]] || { echo 'HOLD identity'; return 2; }
   [[ "$(prop sys.boot_completed)" == 1 ]] && return 0
  fi
  [[ $i == 3 ]] || sleep 4
 done
 echo 'HOLD readiness'; return 2
}
run(){
 echo "DEV119 mode=$mode boot=$(cat /proc/sys/kernel/random/boot_id)"
 guard || { echo 'HOLD key continuity'; return 2; }
 ready || return $?
 local pid
 pid=$(A shell pidof shizuku_server 2>/dev/null | tr -d '\r' || :)
 if [[ -z $pid && $mode == boot ]]; then
  A shell 'p=$(pm path moe.shizuku.privileged.api | head -1 | cut -d: -f2); s="${p%/*}/lib/arm/libshizuku.so"; test -x "$s" && "$s"' || return 2
  for i in 1 2 3; do pid=$(A shell pidof shizuku_server 2>/dev/null | tr -d '\r' || :); [[ -z $pid ]] || break; sleep 1; done
 fi
 [[ -n $pid ]] || { echo 'HOLD Shizuku absent'; return 2; }
 echo "PASS shell service PID=$pid"
 echo 'PASS readiness; no boot-mode action'
}
if [[ $mode == status ]]; then run; exit $?; fi
exec 9>"$D/startup.lock"
flock -n 9 || { echo 'HOLD duplicate'; exit 2; }
B=$(cat /proc/sys/kernel/random/boot_id); R=$(mktemp "$D/startup-$mode-$B.XXXXXX.txt") || exit 1
run >"$R" 2>&1; rc=$?
printf 'RESULT_RC=%s\n' "$rc" >>"$R"; cat "$R"
if [[ $rc == 0 ]]; then
 n=$(basename "$R"); A push "$R" "/sdcard/Download/TCL/dev119-$n" >/dev/null && A shell sha256sum "/sdcard/Download/TCL/dev119-$n" || echo 'EXPORT pending'
fi
exit "$rc"
