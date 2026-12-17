# EvoXTV adaptive device host — architecture candidate

GitHub is the versioned control plane. The APK is a device-side host that measures its own state and exposes only locally qualified adapters. An authenticated owner-controlled bridge may later retrieve approved task definitions and deliver signed instructions. GitHub is not an MCP server or a persistent remote shell by itself. A real MCP adapter would expose typed tools through a separate authenticated service; it is not implemented by this commit.

## Display and navigation

Native source computes horizontal and vertical safe margins from Android configuration dp dimensions (5% with minimums) and sizes the sidebar within 144–260 dp. The five primary groups are Overview, Device & tools, Apps & firmware, Automation hub and Settings. Existing pages are retained as subviews. No system DPI, panel or resolution changes. Browser prototype tests are separate from native layout tests. Native source has not been compiled or exercised on the TV.

## Trust and capability pipeline

1. Detect Android/API, ABI, logical display dimensions, available RAM/storage and thermal severity through public APIs. Unknown values remain unknown; installed Shizuku does not equal granted access.
2. Retrieve versioned declarative plans via a qualified private bridge. No GitHub personal access token or signing private key in the APK. No automatic downloading/execution of shell scripts.
3. Verify exact payload signature, sequence and expiration, then evaluate the local operation and resource state. Local policy overrides repository instructions.
4. Future typed dispatch must bind plans to an enrolled host, persist accepted sequence and deduplication state atomically before dispatch, and recheck resources and authorization. The current verifier does not execute anything.
5. Store only sanitized local receipts. Upload only approved aggregate facts; never serials, MAC/IP, credentials, unique IDs, raw logs or private correspondence. Pause on revoked consent or stale/unknown authorization.
6. Keep ADB/Shizuku/Termux separate permission-scoped adapters. No root provisioning, protected operations or firmware installs through the current protocol.

The test source uses ephemeral keys generated in memory. No production trust anchor, bridge, network permission or remote command executor is added. Expiry assumes a trustworthy wall clock; target binding, atomic replay protection, key rotation and authenticated delivery are required before live use. The resource thresholds are conservative initial design defaults, not hardware-qualified universal limits.

## Local qualification

Java 21 Linux laboratory: 19/19 deterministic policy checks passed, including signed instructions, missing key, invalid signature, altered payload, wrong key, expiration, future issuance, replay, unexpected operation, unknown thermal, low RAM/storage and lack of consent. Source SHA-256: policy e461090915448adab038f486cced41ac7e49aa5a202a35466e16be4bcefa285e; test 2bd107865046871bfc4409065f89c3aefd814b0aee50b3f60c6882eaf4583a2f. These are host-JVM checks, not Android or MCP integration tests.

Run from repository root:

    javac -d /tmp/evoxtv-host-test android/app/src/main/java/org/evoxtv/app/HostPolicy.java android/tests/HostPolicyTest.java
    java -cp /tmp/evoxtv-host-test org.evoxtv.app.HostPolicyTest

Existing alpha.3 APKs and receipts remain intact. Do not promote until the native build, D-pad and adaptive layout tests, real consent/scheduler tests and privacy review pass.
