#!/data/data/com.termux/files/usr/bin/bash
set -uo pipefail
ROOT="$HOME/.tcl-system"; PROFILE="$ROOT/default-profile.txt"
A(){ timeout 8 adb -s 127.0.0.1:5555 "$@"; }
require_tv(){ bash "$HOME/dev119-stage/dev119-startup.sh" status >/dev/null; }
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
profile_check(){
 require_tv || return $?
 [[ -f "$PROFILE" ]] || { echo 'No saved profile; run tcl profile save after setting preferred defaults.'; return 10; }
 local current rc
 current=$(mktemp "$ROOT/.profile-current.XXXXXX") || return 1
 if ! (profile_capture "$current"); then rm -f "$current"; return 2; fi
 echo 'Full visible difference (ordinary playback volume is not a fixed system default):'
 diff -u "$PROFILE" "$current"; rc=$?
 if (( rc > 1 )); then rm -f "$current"; return 1; fi
 # Keep volume values in saved/raw evidence; exclude only volume_* from stable profile comparison.
 diff -u <(grep -vE '^volume_[a-zA-Z0-9_]+=' "$PROFILE") <(grep -vE '^volume_[a-zA-Z0-9_]+=' "$current"); rc=$?
 rm -f "$current"
 case $rc in 0) echo 'Stable visible defaults match; routine volume differences are informational.';; 1) echo 'Stable configuration drift detected; no automatic overrides'; return 2;; *) return 1;; esac
}

profile_check
