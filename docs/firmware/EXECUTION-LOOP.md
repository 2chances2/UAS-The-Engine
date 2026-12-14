# UAS firmware acquisition and offline analysis execution loop

**Current checkpoint:** V305 actively downloading; USB writable and copy job active. Five stock ZIPs: V305, V302, V297, V295, V291; total 9,133,305,652 bytes. Preserve original downloads. No completed binary or cloud mirror verified at this snapshot.

## Phase order
1. Acquire sequentially via official public Yandex API, resumable .part files and pinned catalog. Reserve at least 5 GiB internally; no duplicate process.
2. Verify exact bytes and SHA-256, then copy to the newly formatted USB and verify independently there. Record receipt for each version.
3. Backup all five to authorized private MEGA or another cloud if quota and a real transfer interface allow. No public links, payment, credential/cookie extraction or unsupported upload assumption. If cloud is blocked, retain USB originals and stop that stage.
4. **Last: firmware inventory and offline comparison.** After verified originals and cloud backup or explicit deferral, list central directories for all five ZIPs before extraction. Record every entry path, sizes, compression, CRC, type, and SHA-256 where streamed. Detect traversal, symlinks, duplicates, oversized expansion, nested archives and suspicious inputs; do not execute content. Compare V291→V295→V297→V302→V305 and each against V305. Identify added/removed/changed packages, manifests, metadata, public APIs, resources, native libraries, declared dependencies and non-secret configuration. Recognize nested OTA containers/images by actual format; use suitable documented offline tools, never assume layout. Prioritize V305 and selectively extract into separate version-specific directories only after capacity checks. FAT32 per-file limit 4 GiB; larger images need a suitable filesystem or external lab. Do not expose secrets, circumvent security or distribute proprietary binaries.
5. Build evidence-backed compatibility and recovery report, license review, and isolate any candidate development work. No changes to stock firmware, DRM, native media pipeline or release status.

## Loop contract
Inspect actual state → choose one eligible action → execute bounded operation → verify → save receipt → advance. If process active, monitor only. If network transient, one retry with fresh link; preserve .part. Stop on integrity, space, permission or authentication failure. No repeated unchanged checks, duplicate jobs, automatic reboot or flash. Existing two hourly scheduled checks remain bounded. No extraction during acquisition.

## Execution locations
- Staging: `$HOME/.tcl-system/firmware-stage/T615T02`
- USB: `/storage/77A1-120A/UAS-USB/firmware/T615T02`
- Canonical source: [Yandex firmware catalog](yandex-t615t02.json)
- Evidence: [Machine-readable execution plan](execution-loop-2026-12-14.json)

## Connectivity
Chrome is the owner's preferred browser; browser context was not attached at last check. Desktop Commander is independent of default browser choice. Existing Termux:Boot hook reached HOLD_LOG_LIMIT; oversized log archived and bounded rotation patched, four fixtures passed, cold-boot verification pending. Do not reboot during transfers.

Keep DEV120 prereleases and DEV123 queue unchanged; no new numbered wave or stable promotion.
