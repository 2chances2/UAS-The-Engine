# DEV143 · EvoXTV 1.0.0-alpha.7

**Local signed build and physical installation verified. GitHub Release asset publication pending.**

Both editions installed on the TCL ARM32 reference, versionCode 22. Native Shizuku SDK 13.1.5 connection and permission prompt observed on Lite; grant not verified. No stable certification claimed.

## Source and distribution

- [Actual application source and builder (41 files)](source/dev143-evoxtv-v1.0.0-alpha.7-source.tar.gz)
- [Source inventory and SHA-256](source-inventory.json)
- [Build receipt](build-receipt.json) · [SDK dependency hashes](sdk-dependencies.json) · [Distribution checksums](SHA256SUMS)

The source archive includes all 25 Java classes, manifest, resources, UI, SQLite catalog, vendor JavaScript and builder. It omits the separately stored runtime ZIP (216061516 bytes), SDK binaries and private signing material. Place the verified `offline-runtime-arm.zip` under `assets/` after extracting the source. The two signed APKs and runtime ZIP are physically on the reference TV, not yet downloadable as GitHub Release assets. The APK contains the ARM package archive, not an automatically installed toolchain.

## Release inventory

- `dev143-evoxtv-v1.0.0-alpha.7-light-universal.apk` — 216884650 bytes, signed and alignment verified.
- `dev143-evoxtv-v1.0.0-alpha.7-full-universal.apk` — 216888746 bytes, signed and alignment verified.
- `offline-runtime-arm.zip` — 216061516 bytes, 80 package archives.
- `dev143-evoxtv-v1.0.0-alpha.7-source.tar.gz` — 587473 bytes, committed to GitHub.

Full release publication requires authenticated release-asset upload; the current repository connector supports source commits but not direct release asset upload. Retain historical releases and private signing material.
