# DEV129 / EvoXTV 0.1.0-alpha.10

Private experimental prerelease. Both universal DEX-only APKs compiled, signed, aligned, and installed over alpha.9 on the physical TCL ARM32 reference. Matching development certificates. Android 8/API26 minimum, target API35. ARM64 physical testing remains pending.

## Actual new functions
- Device Intelligence uses live Android APIs, displays resources, display mode, declared capabilities, HOME resolution, 17 targeted package states and visible TV app count. Both editions tested: 13/17 targeted packages detected, 19 visible TV launcher applications. Full scan: 1062/2723 MiB available/total RAM, 9508 MiB storage available, thermal severity 0, GLES 3.2, 1920x1080/60Hz.
- Recommendations respond to resource thresholds, observed launcher resolution and installed/enabled tools. First two combination cards verified via injected keyboard navigation: Koolest/tvQuickActions 2/2, Termux/Termux:Boot/Shizuku 3/3. No claim of operational Shizuku grants or stock launcher replacement.
- Native focus-based icon rail collapsed and expanded on TV. WebView focus CSS added; physical WebView regression pending.
- Release center sends actual HTTPS request to GitHub. Unauthenticated request returned HTTP 404 and was accurately displayed. Private read credential not provisioned; authenticated update comparison and update notification delivery not tested. Token entry is one-time and not saved. No silent download/install. Open signed-in browser is available.
- No destructive debloat, root, firmware changes, package install/remove or account operations. Android package visibility is scoped.
- Full cold launch 630 ms; Light 505 ms. Individual observations, not benchmark. Source archive contains 26 files; targeted credential scan clear; no development keys. GitHub read-back matched all three payloads.

## Downloads
[Light](distribution/dev129-uas-tv-light-universal-alpha10.apk) · [Full](distribution/dev129-uas-tv-full-universal-alpha10.apk) · [Complete source](distribution/dev129-source-alpha10.tar.gz) · [SHA256SUMS](distribution/SHA256SUMS) · [Receipt](distribution/build-receipt.json).

Install matching edition using Android's standard update path or authorized ADB install -r, with matching signature. No forced upgrade or data wipe. Prior releases preserved. Stable 1.0.0 not certified.
