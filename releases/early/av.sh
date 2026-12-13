#!/usr/bin/env bash
# TCL G05 Sound & Picture Studio v0.1.0; read-only capture, native menu tuning.
set -euo pipefail
VERSION=0.1.0
SERIAL=127.0.0.1:5555
A=(adb -s "$SERIAL")
ROOT="$HOME/TCL-AV"
usage(){ cat <<'HELP'
TCL Sound & Picture Studio v0.1.0
  bash ~/av.sh profiles          Show sound and picture presets
  bash ~/av.sh sony              Show Sony-inspired cinema and open settings
  bash ~/av.sh apple             Show Apple-inspired balanced and open settings
  bash ~/av.sh samsung           Show Samsung-inspired dynamic and open settings
  bash ~/av.sh hybrid            Show premium bass + clarity and open settings
  bash ~/av.sh night             Show night/dialogue and open settings
  bash ~/av.sh picture           Show picture presets and open settings
  bash ~/av.sh scan              Capture audio/display diagnostics
  bash ~/av.sh before hybrid     Capture original settings before manual tuning
  bash ~/av.sh after hybrid      Capture tuned settings and compare/export
No audio settings are written. Native TCL menus are used to apply settings.
No root, firmware changes, background process, reboot, or volume test tones.
HELP
}
profile(){
  local label="$1" eq mode dialogue surround volume
  case "$label" in
    sony) eq='+1 +3 0 0 +1 +2 +2 +1 0'; mode='Movie/Cinema or Custom'; dialogue='Low to medium'; surround='Auto; Atmos for supported tracks'; volume='Off for cinema';;
    apple) eq='0 +2 0 0 +1 +2 +1 0 0'; mode='Standard or Custom'; dialogue='Low to medium'; surround='Auto'; volume='Off; enable only if peaks bother you';;
    samsung) eq='+1 +3 0 -1 +1 +3 +2 +2 +1'; mode='Dynamic or Custom'; dialogue='Medium'; surround='Auto'; volume='Off initially';;
    hybrid) eq='+1 +3 0 -1 +1 +3 +2 +1 +1'; mode='Custom or Movie'; dialogue='Medium'; surround='Auto; Atmos for supported tracks'; volume='Off initially';;
    night) eq='0 0 -1 -1 +1 +3 +1 0 0'; mode='Voice/Night or Custom'; dialogue='Medium'; surround='Auto'; volume='On or Night/DRC if available';;
    *) return 2;;
  esac
  printf '\n=== %s-inspired TCL sound ===\n' "$label"
  printf 'Native mode: %s\nDialogue: %s\nProcessing: %s\nAuto volume: %s\nBalance: centered\n' "$mode" "$dialogue" "$surround" "$volume"
  printf 'Frequency (Hz): 63 125 250 500 1000 2000 4000 8000 16000\nTarget dB:      %s\n' "$eq"
  echo 'If only Bass/Treble sliders: start Bass 1-2 small steps above neutral, Treble 1 step above neutral.'
  echo 'Use matching available bands only. Do not assume the slider units are dB.'
  echo 'Use moderate listening volume; reduce bass if rattling, clipping or pumping occurs.'
  echo 'Do not stack maximum Bass Enhancer and EQ. Preserve existing audio output and digital passthrough.'
  echo 'Profile is a guide; it is NOT automatically applied.'
}
picture(){ cat <<'PIC'
=== Picture profiles (manual TCL controls) ===
Sony-inspired cinema: Movie/Cinema; Warm color; low/off motion smoothing; low/off sharpening; local dimming factory or preferred.
Apple-inspired reference: Movie/Cinema; Warm color; neutral color/contrast; motion smoothing off for films; avoid dynamic contrast initially.
Samsung-inspired vivid: Standard; modest color increase; neutral/warm temperature; modest motion processing for sports only.
Game: Native Game mode/ALLM when supported; keep existing HDMI settings; reduce motion processing.
Preserve SDR/HDR/Dolby Vision separate presets. Adjust panel brightness for the room. Do not alter service-menu calibration, white balance, or HDMI format.
PIC
}
connect(){
 command -v adb >/dev/null || { echo 'ADB not found. Install android-tools in Termux.'; exit 1; }
 adb connect "$SERIAL"
 [[ $("${A[@]}" get-state) == device ]] || { echo 'No authorized local TCL connection'; exit 1; }
 local dev fw
 dev=$(tv getprop ro.product.device | tr -d '\r'); fw=$(tv getprop ro.build.version.incremental | tr -d '\r')
 [[ $dev == G05 && $fw == AR71 ]] || { echo "Expected G05 AR71; found $dev $fw. STOP."; exit 1; }
 USER_ID=$(tv am get-current-user | tr -d '\r'); [[ $USER_ID =~ ^[0-9]+$ ]] || exit 1
}
tv(){ "${A[@]}" shell -n "$@"; }
open_menu(){
 local action="$1" result
 result=$(tv am start --user "$USER_ID" -a "$action" 2>&1) || true
 printf '%s\n' "$result"
 if [[ $result == *Error* || $result == *Exception* || $result == *unable* || $result == *'No Activity'* || -z $result ]]; then
   echo 'Dedicated settings action unavailable. Opening general settings.'
   tv am start --user "$USER_ID" -a android.settings.SETTINGS || true
 fi
 echo 'Use original TCL Settings > Display & Sound > Audio or Picture. Remote settings button also works.'
}
# Capture only audio/picture-related keys, not the full secure settings database.
settings_snapshot(){
 local dir="$1" ns raw
 for ns in system global secure; do
   if raw=$(tv settings --user "$USER_ID" list "$ns" 2>"$dir/$ns-errors.txt"); then
     printf '%s\n' "$raw" | tr -d '\r' | awk -F= 'tolower($1) ~ /(audio|sound|dolby|dts|bass|treble|equaliz|dialog|surround|loudness|volume|earc|hdmi|picture|backlight|brightness|contrast|gamma|color_temp|local_dimming|motion|hdr)/ && tolower($1) !~ /(url|token|secret|password|cert|key|account|device_id|address|serial|mac|ringtone|notification_sound)/ {print}' | LC_ALL=C sort > "$dir/$ns-av.txt"
   else echo "UNAVAILABLE: $ns settings" > "$dir/$ns-av.txt"; fi
 done
}
read_dump(){ local f="$1"; shift; echo "Collecting $(basename "$f")"; if ! tv "$@" > "$f" 2>&1; then echo 'UNAVAILABLE (nonfatal)' >> "$f"; fi; }
capture(){
 local dir="$1"
 mkdir -p "$dir"
 printf 'version=%s\nboard=G05\nfirmware=AR71\nuser=%s\ntime=%s\n' "$VERSION" "$USER_ID" "$(date -Iseconds)" > "$dir/meta.txt"
 settings_snapshot "$dir"
 read_dump "$dir/audio.txt" dumpsys audio
 read_dump "$dir/audio-flinger.txt" dumpsys media.audio_flinger
 read_dump "$dir/audio-policy.txt" dumpsys media.audio_policy
 read_dump "$dir/display.txt" dumpsys display
 read_dump "$dir/hdmi.txt" dumpsys hdmi_control
 read_dump "$dir/memory.txt" cat /proc/meminfo
 read_dump "$dir/audio-config-list.txt" 'ls -l /vendor/etc/audio* /odm/etc/audio* /system/etc/audio* 2>/dev/null'
 echo 'Diagnostics can contain app names, audio routes and connected device identifiers. Review before sharing.'
}
export_dir(){
 local dir="$1" out="/sdcard/Download/TCL-AV/$(basename "$1")" f
 (cd "$dir"; find . -maxdepth 1 -type f ! -name SHA256SUMS -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS)
 tv mkdir -p "$out"
 for f in "$dir"/*; do "${A[@]}" push "$f" "$out/"; done
 echo "Export: $out"
 echo "Local checkpoint: $dir"
}
cmd=${1:-help}
case "$cmd" in
 help|-h|--help) usage;;
 profiles) for p in sony apple samsung hybrid night; do profile "$p"; done; picture;;
 sony|apple|samsung|hybrid|night) profile "$cmd"; connect; open_menu android.settings.SOUND_SETTINGS;;
 picture) picture; connect; open_menu android.settings.DISPLAY_SETTINGS;;
 scan) connect; mkdir -p "$ROOT"; d=$(mktemp -d "$ROOT/scan-$(date +%Y%m%d-%H%M%S)-XXXX"); capture "$d"; export_dir "$d";;
 before|after)
   p=${2:-hybrid}; case "$p" in sony|apple|samsung|hybrid|night|picture) ;; *) echo 'Invalid profile'; exit 2;; esac
   connect; mkdir -p "$ROOT"; d=$(mktemp -d "$ROOT/$p-$cmd-$(date +%Y%m%d-%H%M%S)-XXXX");
   if [[ $cmd == after ]]; then b=$(readlink "$ROOT/$p-baseline" 2>/dev/null || true); [[ -n $b && -d $b ]] || { echo "Run before $p first"; exit 1; }; grep -Fxq "user=$USER_ID" "$b/meta.txt" || { echo 'User differs from baseline'; exit 1; }; fi
   capture "$d"
   if [[ $cmd == before ]]; then ln -sfn "$d" "$ROOT/$p-baseline"; else
     for ns in system global secure; do echo "=== $ns ==="; diff -u "$b/$ns-av.txt" "$d/$ns-av.txt" || { rc=$?; [[ $rc == 1 ]] || exit "$rc"; }; done > "$d/settings-diff.txt"
     cat "$d/settings-diff.txt"
     echo 'No diff does not mean no change: TCL may store settings in private databases or native services.'
   fi
   export_dir "$d";
   if [[ $cmd == before ]]; then if [[ $p == picture ]]; then picture; else profile "$p"; fi; echo "Adjust manually in TCL settings, then run: bash ~/av.sh after $p"; fi;;
 *) usage; exit 2;;
esac
