#!/data/data/com.termux/files/usr/bin/bash
# DEV120 candidate companion, manual invocation only until cold-boot qualification.
set -uo pipefail
umask 077
D="$HOME/dev120-qualification"
case "${1:-status}" in status|test) ;; *) exit 64;; esac
exec 9>"$D/companion.lock"; flock -n 9 || exit 2
R=$(mktemp "$D/dev120-companion-XXXXXX.txt") || exit 1
A(){ timeout 8 adb -s 127.0.0.1:5555 "$@"; }
{
 echo 'MANUAL_TEST=1; not a boot receipt'
 timeout 65 bash "$HOME/dev119-stage/dev119-startup.sh" status
 s=$?; echo "STARTUP_RC=$s"
 if ((s==0)); then timeout 50 bash "$D/dev120-profile-audit.sh"; p=$?; echo "PROFILE_RC=$p"; else echo 'PROFILE_SKIPPED'; fi
} > "$R" 2>&1
cat "$R"
hash=$(sha256sum "$R" | cut -d' ' -f1); name=$(basename "$R")
for i in 1 2; do
 if A push "$R" "/sdcard/Download/TCL/$name" >/dev/null && remote=$(A shell sha256sum "/sdcard/Download/TCL/$name" | tr -d '\r' | cut -d' ' -f1) && [[ "$remote" == "$hash" ]]; then echo "VERIFIED_EXPORT $name $hash"; exit 0; fi
done
echo 'EXPORT_PENDING: original retained privately'; exit 2
