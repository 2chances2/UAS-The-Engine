# EvoXTV Android · source inventory

Current local engineering snapshot: **DEV143 / 1.0.0-alpha.7**. The actual 41-file application source and build controller are archived in [DEV143 source](../../releases/dev143/source/dev143-evoxtv-v1.0.0-alpha.7-source.tar.gz). See [release inventory](../../releases/dev143/README.md) and [source SHA-256 manifest](../../releases/dev143/source-inventory.json). The separate offline runtime archive and signing material are not in the source tarball. GitHub release asset publication remains pending.

## Historical source layout

# EvoXTV Android · canonical source

Light and Full are built from the same native Java source with edition-specific BuildConfig and package IDs. Universal DEX-only APKs contain no ABI-specific libraries. No claim of 64-bit physical qualification.

- `src/`: manifest, Java, resources, command center HTML, pinned research records and license.
- `build.py`: actual alpha.9 build recipe (AAPT, javac, R8/D8, zipalign, apksigner).
- `restore-vendor.py`: restores two exact Three.js files from the checksum-verified [complete distribution source archive](../../releases/dev128/distribution/dev128-source-alpha9.tar.gz), no network required. Run from any directory with Python 3.
- [Build and distribution receipts](../../releases/dev128/README.md).

Before a new build: restore vendor files, use qualified Android API 35 SDK and R8 8.9.35, verify toolchain hashes, preserve the owner's signing material privately, then run build.py with --source src and explicitly configured SDK/R8/workspace/hash arguments. See --help. Do not distribute development keys. Previous paths and versions remain immutable.
