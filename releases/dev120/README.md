# DEV120 — Unified experimental candidate

Physical checkpoint: DEV119. **No stable or flashable release.**

| Artifact | Bytes | SHA-256 |
|---|---:|---|
| [Full AIO](dev120.sh) | 534057 | `93b3dcd637d8e7d981d9c6b6a716b368e7de17bf67aa650b7b17dd60353c2f3e` |
| [Lightweight startup](dev120-light.sh) | 2872 | `f4117ab18fa461b78d8b6e2d61e00b08e03aa29d5e5bb82456cfc86c13c5a3f5` |

The DEV115 source body is retained byte-for-byte; an additive early dispatcher routes boot startup and recovery inventory before loading the heavyweight engine. The separate lightweight script is exactly the DEV119-tested startup script.

```bash
bash dev120.sh startup-lite status
bash dev120.sh recovery-console status
bash dev120.sh startup-lite test
# Explicit authorized startup invocation, not a reboot:
bash dev120.sh boot run
bash dev120-light.sh status
```

The inherited full commands remain present; legacy-boot run is explicit manual use only. The lightweight path checks existing ADB key continuity, authorized shell identity and reference-device properties; retries are bounded, and Shizuku restoration uses the already-installed native starter only when needed. It relies on existing Termux configuration and project files. No automatic boot transitions, unlock, flash or reset.

[Validation](validation.txt) · [DEV115 original](../dev115/dev115.sh) · [DEV119 rollback](../dev119/dev119-rollback.sh) · [DEV119 recovery console](../dev119/dev119-recovery-console.sh) · [Findings](../../history/2026-12-14-dev114-120.md).

Syntax and live status routes passed on the TV; three unsupported routes returned 64. No new boot or full deployment. Legacy hook-hash expectations and automatic profile-comparison parity still need reconciliation before full production activation. Existing DEV119 startup repair stays active. Full cumulative regression, exact firmware, independent transport and cold boot are not qualified.
