# DEV109 — Device asset inventory and firmware laboratory

Experimental checkpoint; stable v1.0.0 HOLD.

## Verified files
- [DEV109 cumulative controller](dev109.sh) — 481434 bytes, 6205 lines, SHA-256 0aab955272ddda88248b9ec9bb4dee35347fc3fd629c76f4c32fcd08d2391cd7; repository readback verified against TV.
- [Device inventory](device-inventory.json) — 14 verified local firmware configuration copies (176251 bytes), seven unavailable paths, 150 Binder services, 51 feature declarations, ten controller source records.
- [Architecture index](architecture-index.json) — 31 vendor HAL manifest entries, 115 system package names, 18 vendor hardware library names. Initial runtime HAL probe did not return parsed interfaces; this index is manifest-derived, not runtime certification.
- [Firmware laboratory state](firmware-state.json) — 2 PASS, 11 PARTIAL, 7 HOLD, 0 FAIL; offline annotation write and byte-exact rollback verified, not a live partition write.
- [Retained DEV108 closure](retained-dev108-closure.json) — 5 PASS, 11 PARTIAL, 4 HOLD, 0 FAIL.

## TV-side evidence
Download/TCL/dev109-device-inventory-f531a7d66330.txt
Download/TCL/dev109-architecture-61e63764f5b7.txt
Download/TCL/dev109-firmware-672e3f6eed78.txt

Original vendor configuration copies remain on the TV in .tcl-system/inventory109/snapshot-w4rh_rd2/original/. No proprietary raw firmware, credentials, personal app data or device-specific key material published.

## Limits and next gate
G05/C05, mt5889, Android 11, AR2101/AR71, A/B dynamic partition platform, slot A, verified boot green and locked, read-only system mounts. Full hardware control and raw bootloader/boot/recovery extraction not established. No ownership or live firmware writes performed. Exact-model authenticated firmware package and documented recovery interface required for deployable firmware work. Prior queues remain intact. Explicit authorization covers this archival publication only; future sync HOLD.
