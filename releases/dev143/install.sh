#!/usr/bin/env bash
# EvoXTV installation controller. An authorized ADB target is always explicit.
set -euo pipefail
umask 077
TAG=v1.0.0-alpha.7
REPO=2chances2/UAS-The-Engine
CERT=60e396162a1e4744a9e1133d519b86ae1e5f857ced311cbf8d520bdc7a7635a4
edition=full; device=; directory=; remote=0; yes=0; verify=0
usage(){ printf '%s\n' 'Usage: bash install.sh --device SERIAL [--full|--lite] [--local DIR|--github] [--verify-only|--yes]' 'GitHub requires gh auth login and private-repository access. Local requires SHA256SUMS and the matching signed APK.'; }
while [ "$#" -gt 0 ]; do
 case "$1" in
 --device) [ "$#" -ge 2 ]; device=$2; shift 2;;
 --local) [ "$#" -ge 2 ]; directory=$2; shift 2;;
 --full) edition=full; shift;;
 --lite|--light) edition=light; shift;;
 --github) remote=1; shift;;
 --verify-only) verify=1; shift;;
 --yes) yes=1; shift;;
 --help|-h) usage; exit 0;;
 *) usage >&2; exit 64;;
 esac
done
[ -n "$device" ] || { usage >&2; exit 64; }
[[ "$device" =~ ^[A-Za-z0-9._:-]+$ ]] || exit 64
[ "$remote" -eq 0 ] || [ -z "$directory" ] || exit 64
for tool in adb apksigner python3; do command -v "$tool" >/dev/null || { echo "Required: $tool" >&2; exit 69; }; done
file="dev143-evoxtv-v1.0.0-alpha.7-$edition-universal.apk"
temp=
if [ "$remote" -eq 1 ]; then
 command -v gh >/dev/null || { echo 'Required: GitHub CLI (gh)' >&2; exit 69; }
 gh auth status --hostname github.com >/dev/null 2>&1 || { echo 'Sign in with gh auth login first.' >&2; exit 77; }
 temp=$(mktemp -d); trap 'rm -rf -- "$temp"' EXIT
 gh release download "$TAG" --repo "$REPO" --pattern "$file" --pattern SHA256SUMS --dir "$temp"
 directory=$temp
fi
[ -n "$directory" ] || { usage >&2; exit 64; }
[ -f "$directory/$file" ] && [ -f "$directory/SHA256SUMS" ] || { echo 'Missing signed release or checksum manifest' >&2; exit 66; }
python3 - "$directory" "$file" <<'PY'
import hashlib, pathlib, re, sys
root=pathlib.Path(sys.argv[1]); name=sys.argv[2]
rows=[]
for line in (root/"SHA256SUMS").read_text().splitlines():
    m=re.fullmatch(r"([a-f0-9]{64})  ([A-Za-z0-9_.+-]+)",line)
    if m and m[2]==name:rows.append(m[1])
assert len(rows)==1,"Missing or duplicate checksum"
with (root/name).open("rb") as f: actual=hashlib.file_digest(f,"sha256").hexdigest()
assert actual==rows[0],"SHA-256 mismatch"
print("SHA-256 verified:",actual)
PY
certs=$(apksigner verify --print-certs "$directory/$file")
printf '%s\n' "$certs" | grep -E "certificate SHA-256 digest: $CERT$" >/dev/null || { echo 'Unexpected signing certificate' >&2; exit 65; }
[ "$(adb -s "$device" get-state)" = device ] || { echo 'ADB target not authorized' >&2; exit 77; }
model=$(adb -s "$device" shell getprop ro.product.model | tr -d '\r')
sdk=$(adb -s "$device" shell getprop ro.build.version.sdk | tr -d '\r')
[[ "$sdk" =~ ^[0-9]+$ ]] && [ "$sdk" -ge 26 ] || { echo 'Unsupported Android API' >&2; exit 65; }
printf 'Target: %s (%s), API %s, edition %s\n' "$device" "$model" "$sdk" "$edition"
[ "$verify" -eq 0 ] || { echo 'VERIFIED_ONLY; no installation performed'; exit 0; }
if [ "$yes" -eq 0 ]; then read -r -p 'Install or update while preserving existing data? [y/N] ' answer; [[ "$answer" =~ ^[Yy]$ ]] || exit 0; fi
adb -s "$device" install -r "$directory/$file"
adb -s "$device" shell dumpsys package "org.evoxtv.app.$edition" | grep -m 1 versionName=
echo 'Installed; Android permissions must be approved through system settings.'

