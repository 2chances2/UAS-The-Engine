# DEV132 — EvoXTV 0.1.0-alpha.13

Actual scoped reference-device candidate. Both editions built, signed and installed. Full resource hub displays live package state and upstream links. 22 resource records; candidate entries are not installed or qualified. The existing paired bridge now supports two bounded operations; local Node/npm test and authenticated HTTP calls passed. APK UI pairing was not completed (input did not reach the code field). 64-bit physical compatibility and Light UI not tested. No root, firmware, arbitrary shell, new dependency installation or live agent deployment.

[Light](distribution/dev132-evoxtv-v0.1.0-alpha.13-light-universal.apk) · [Full](distribution/dev132-evoxtv-v0.1.0-alpha.13-full-universal.apk) · [App source](distribution/dev132-evoxtv-v0.1.0-alpha.13-source.tar.gz) · [Checksums](distribution/dev132-evoxtv-v0.1.0-alpha.13-manifest.sha256) · [Receipt](distribution/dev132-evoxtv-v0.1.0-alpha.13-build-receipt.json) · [Local runtime scripts](../../tools/local-runtime/) · [Changelog screenshots](../../CHANGELOG.md).

The local runtime scripts and bridge adapter are separate source files; the APK cannot access Termux private storage directly. Deploy the three runtime files together to the Termux private DEV/dev132 directory, back up the original DEV126 server, and install the reviewed dev132-server.py as DEV126/dev126-server.py. Existing paired bridge remains bound to loopback. Manual pairing required. No arbitrary command arguments accepted. Existing app source archive is separate from these host scripts.


## Subsequent qualification — DEV133

Private prerelease published and downloaded assets verified. Full APK pairing and runtime/npm UI completed successfully after correcting input focus. Local host package semver 7.7.3 installed with a lockfile; actual three release payloads verified. APK binaries unchanged. [Release](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.13) · [Screenshots](../../CHANGELOG.md).
