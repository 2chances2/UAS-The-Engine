# DEV128 / EvoXTV 0.1.0-alpha.9

Experimental private prerelease; not a flashable ROM or stable certification.

- Light and Full universal APKs compiled, signed, aligned, and installed over alpha.8 on the TCL reference device, with signing continuity verified.
- Both installed packages report versionCode 9, minSdk 26, targetSdk 35.
- Actual reference ABI: armeabi-v7a; no 64-bit Android userspace reported. DEX-only APKs contain no native library directories and are architecture-neutral. ARM64/x86 physical compatibility remains untested.
- Full application cold launch: 631 ms. Immersive fullscreen enabled across the native activities; adaptive margins and command center CSS improved. Overview and named memory workspace rendered on the reference TV. Both work-order progress panels fit on the 1080p screen; the lower production lifecycle still scrolls.
- DEV127 2D/3D graph and rotation evidence retained. Alpha.9 3D rotation, Light navigation, independent 64-bit rig, full accessibility and MCP re-pairing regression not repeated.
- Three distribution payloads read back byte-for-byte from the private GitHub repository against original TV files. Complete source archive: 23 files, targeted signing-key/credential-pattern check clear, not comprehensive publication audit.
- Editable Java, XML, HTML, research assets and build recipe are under apps/android. Two large Three.js files can be restored offline from the verified complete archive.
- The bundled dashboard retains older snapshot/app-inventory metadata; this is not live GitHub synchronization. No queue statuses promoted.
- No new provider runtime, autonomous agent, firmware operation, new device certification or stable promotion. Prior versions, historical files and rollback artifacts preserved.

## Upgrade

Use the edition matching your installed package. Development signature must match; Android rejects incompatible signatures. Use the normal Android install/update route or authorized ADB install -r. No data wipe, automatic firmware update or bootloader operation. Previous alpha.8 APKs retained on the reference device; downgrade is not verified and may require a separately qualified migration.

## Downloads

[Light APK](distribution/dev128-uas-tv-light-universal-alpha9.apk) · [Full APK](distribution/dev128-uas-tv-full-universal-alpha9.apk) · [Complete source](distribution/dev128-source-alpha9.tar.gz) · [SHA256SUMS](distribution/SHA256SUMS) · [Android source](../../apps/android/) · [Repository atlas](../../docs/site/repository-atlas.html).

Stable 1.0.0 remains separate and unqualified.
