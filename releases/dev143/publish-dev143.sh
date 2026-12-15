#!/usr/bin/env bash
# Run only with a user-authorized GitHub CLI session and the verified DEV143 distribution.
set -euo pipefail
repo=2chances2/UAS-The-Engine
tag=v1.0.0-alpha.7
cd "${1:?Usage: bash publish-dev143.sh DISTRIBUTION_DIR}"
command -v gh >/dev/null
gh auth status --hostname github.com >/dev/null 2>&1 || { echo 'Authenticated GitHub release access required.' >&2; exit 77; }
sha256sum -c SHA256SUMS
for edition in light full; do
  apksigner verify "dev143-evoxtv-v1.0.0-alpha.7-$edition-universal.apk"
done
if gh release view "$tag" --repo "$repo" >/dev/null 2>&1; then
  echo 'Release/tag already exists. Review assets; refusing to overwrite.' >&2
  exit 65
fi
gh release create "$tag" --repo "$repo" --target main --draft --prerelease --title 'EvoXTV 1.0.0-alpha.7 | DEV143 Universal' --notes 'Both editions built, signed and installed on the ARM32 reference. Native Shizuku connection and official authorization request verified on Lite; grant and broader regression are unverified. Runtime archive requires compatible authorized Termux for execution.'
gh release upload "$tag" --repo "$repo" dev143-evoxtv-v1.0.0-alpha.7-light-universal.apk dev143-evoxtv-v1.0.0-alpha.7-full-universal.apk dev143-evoxtv-v1.0.0-alpha.7-source.tar.gz offline-runtime-arm.zip SHA256SUMS build-receipt.json source-inventory.json install.sh
gh api "repos/$repo/releases/tags/$tag" > release-upload-receipt.json
python3 - <<'PY'
import json, pathlib
r=json.loads(pathlib.Path('release-upload-receipt.json').read_text())
assets={a['name']:a for a in r['assets']}
for line in pathlib.Path('SHA256SUMS').read_text().splitlines():
    digest,name=line.split('  ',1)
    a=assets[name]
    assert a['size']==pathlib.Path(name).stat().st_size
    assert a.get('digest')=='sha256:'+digest, 'Missing or mismatched server digest: '+name
print('All four release binary assets verified by server digest.')
PY
gh release edit "$tag" --repo "$repo" --draft=false --prerelease
gh release view "$tag" --repo "$repo" --json url,isDraft,isPrerelease,assets
