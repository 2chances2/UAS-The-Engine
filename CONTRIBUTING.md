# Contributing to EvoXTV

EvoXTV is the public-facing project; UAS is the internal engineering engine. Use [device issue reports](https://github.com/2chances2/UAS-The-Engine/issues/new/choose) and respect the [publication checklist](docs/public-release-readiness.md).

1. Register the specific engineering objective and reuse existing evidence.
2. Work in an isolated branch; pin upstream provenance and retain required licenses.
3. Record the test environment, actual result, checksums, blockers, and resource cost if measured.
4. Open a focused pull request using the provided template. Run the relevant scoped validation, then obtain owner review before merging.
5. Never treat a fixture PASS as physical or release acceptance. Do not modify published DEV120 source, discard unresolved tasks, or auto-deploy to devices.

See [repository governance](infrastructure/governance/README.md), [work-order contract](infrastructure/contracts/work-order.json) and [resource accounting](infrastructure/resource-accounting/README.md).
