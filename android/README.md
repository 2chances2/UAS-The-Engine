# EvoXTV native TV application — 0.1.0-alpha.2 source candidate

One Android project with **UAS TV Light** and **UAS TV Full** APK flavors. Both use the same native Java UI and curated, offline research metadata. Light exposes status, basic device declarations, an expanded external app catalog, updates and privacy. Full adds the hardware capability matrix, engineering resource register and manufacturer outreach snapshot. No Android permissions requested, no shell execution, no bundled third-party APKs, and no changes to the active TV controller.

## Build requirements

JDK 17, Gradle 8.11.1, Android SDK Platform 35 and Build Tools 35.0.0. AGP pinned to 8.9.0. This branch has no Gradle wrapper binary; use a verified local Gradle installation or generate/review the wrapper on a qualified workstation. Build from this directory:

    gradle :app:assembleLightDebug :app:assembleFullDebug

Expected debug artifacts: app/build/outputs/apk/light/debug/app-light-debug.apk and app/build/outputs/apk/full/debug/app-full-debug.apk. These are expected Gradle paths, not the separate command-line artifacts. Release signing keys must never be stored in Git. The isolated command-line build uses official SDK platform 35 and R8/D8 8.9.35 with local AAPT, Java, zipalign and apksigner. Gradle build remains separate. See qualification.json for actual build results.

## Qualification and migration

1. Compile both variants, run lint, inspect manifest and final APK contents, record SHA-256 and size.
2. Test on Android TV API 30 and additional API/ABI profiles; D-pad navigation, focus, Back, TV launcher banner, no touch, startup time and memory budget.
3. Review local package launching; no package installation, removal, account access or privileged service calls.
4. Migrate each eligible legacy feature into a typed Android adapter with explicit scope, exact device gates, permission review, independent fixtures and regression evidence. Never execute or embed all 74 shell files wholesale. Preserve their original paths and checksums.
5. Keep firmware/AI orchestration on an authorized host, not the TV by default. Future signed channel updates and opt-in notifications require authentication, privacy, compatibility and user approval. No automatic installs.
6. Optional third-party tools remain separate applications; verify licenses, publishers, signatures and dependencies before any redistribution. See ../CREDITS.md, ../NOTICE.md and ../docs/privacy.md.
7. Run independent privacy, supply-chain, release and physical TV tests before promotion. The proposed app ID org.evoxtv.app and flavor suffixes are provisional pending ownership/name review.

Sources: https://developer.android.com/training/tv/get-started/create ; https://developer.android.com/build/releases/agp-8-9-0-release-notes ; https://developer.android.com/training/package-visibility/declaring .

Snapshot source revision: c2d9ff383f79dec7c8abe9c34a7605969f0069f5663b1a75d10e93493b7edc3b. Source metadata is a curated projection, not a live database or certification. Historical UAS TV scripts remain untouched.

## Physical checkpoint — 0.1.0-alpha.2

Two locally development-signed APKs compiled with Java/D8/AAPT, verified, installed and launched on the reference TCL. Both are 33,384 bytes. Full passed ten scoped D-pad/focus/page-heading checks. See [qualification](qualification.json) and [sanitized receipt](evidence/0.1.0-alpha.2.json). The initial resource package used a relative activity name; corrected packaging reused the identical compiled DEX with a fully qualified activity class and was independently signed and checked before installation. No APK or private signing material is uploaded. The existing controller remains active. Full feature parity, external AI, Gradle and release qualification remain pending.

## Alpha.3 polish

Adds native diagnostics, SQLite sample history (168 entries), an opt-in persisted hourly job and a local job outcome indicator. The job records no network or unique hardware IDs. Only RECEIVE_BOOT_COMPLETED is requested. CPU time is process-local, GPU utilization and actual sensor temperatures are not qualified. The corrected development runner writes a separate alpha.3 build pointer, preserving the alpha.2 build pointer. Neither job scheduling nor installation implies always-on execution. See qualification and receipts for observed results.
