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
