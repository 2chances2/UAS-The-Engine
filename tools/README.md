# UAS TV Light and UAS TV Full

Professional read-only interface candidates, not replacements for the active legacy startup controller. Bash and Python 3 required. The checked-out repository supplies local registry summaries.

| Command | Light | Full |
|---|---|---|
| status, help, --version | Yes | Yes |
| probe (local API, ABI, kernel version, fixed feature declarations) | Yes | Yes |
| updates [stable/beta/alpha] [--remote] | Yes | Yes |
| capabilities, resources, brands, plan | No | Yes |

Example commands:

    bash tools/uas-tv-light.sh status
    bash tools/uas-tv-full.sh capabilities
    bash tools/uas-tv-full.sh updates stable
    bash tools/uas-tv-full.sh updates alpha --remote
    python3 tools/privacy-gate.py /path/to/staged-public-export

Remote lookup is explicitly requested metadata only, requiring an already-authenticated GitHub CLI. It never installs or executes updates. No professional channel is published. The scanner reports categories and counts, never matched values or filenames. It is not proof of anonymity or full repository history review.

All 72 existing shell files are indexed in historical-script-index.json and preserved at original paths. Functional parity, live TV testing, full legacy integration, authenticated remote lookup and actual public export review remain pending. Offline checks: 22 shell/CLI cases and 9 synthetic scanner cases. No TV or network used for those tests.


## DEV135 offline engineering engine

[Offline engine](evoxtv-offline.sh) · [ARM32 package lock](local-runtime/dev135-arm-packages.json) · [MCP adapter](../infrastructure/mcp/dev135-server.py). New host engine supports runtime inventory, live ADB scan, release verification, FFmpeg encode/probe, Go and Rust compilation, package inventory, shared archive indexing and SQLite history. Existing Light/Full alpha.1 CLI scripts remain historical interfaces. The new engine requires Termux and its qualified packages. Run from the private `~/EvoXTV/DEV/dev135` workspace; release verification uses local DEV135 artifacts or the prior DEV134 manifest if absent. No arbitrary execution, automatic install or firmware write. The 80 new package archives are cached on the reference device, not a complete clean-room dependency image. Raw device logs stay private.


## Current major prerelease entry points

- [`../install.sh`](../install.sh): verified APK installation; explicit ADB target, signed certificate pin, SHA-256 and API gate, no data wipe.
- [`evoxtv.sh`](evoxtv.sh): canonical Termux local engine, retains existing DEV135 host SQLite history and prefers DEV136 distribution. `evoxtv-offline.sh` delegates to it. Older `uas-tv-*.sh` are historical interfaces, not the current entry points.
- [`build-catalog.py`](build-catalog.py): compile the selected canonical registry/hardware/capability/resource/rig/status/release/knowledge groups from a pinned local Git revision. The resulting SQLite is bundled in each APK; regenerate the expected SHA in `EngineeringCatalog.java` when rebuilding the catalog. SQLite byte layout can vary with tool versions. Do not bundle private raw logs, firmware binaries or signing keys.

Install from a local release directory: `bash install.sh --device SERIAL --lite --local ./distribution`. For private GitHub assets, authenticate `gh` and use `--github`. `--verify-only` makes no installation; `--yes` approves that explicitly selected install. Android package IDs remain `org.evoxtv.app.light` and `.full` to preserve existing data.
