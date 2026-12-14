# EvoXTV · Integrated engineering system

UAS TV is the internal engine; EvoXTV is the project identity. One canonical registry and linked evidence, not a second untracked database.

| Role | Responsibility | Boundary |
|---|---|---|
| Coordinator | Select eligible tasks, dependency and resource gates | At most 20 selected work orders per wave; no arbitrary shell |
| Device intelligence | Brand/model/board/SoC/OS/kernel/driver evidence | 10 new/changed records per daily discovery cycle |
| Architecture and development | CLI, adapters, compatibility, UI and workflows | Isolated candidates, no auto activation |
| QA and privacy | Fixtures, scoped physical tests, export review | Evidence scope, privacy and licensing required |
| Evidence memory | Append-only Git + SQLite, optional Basic Memory/Obsidian | No raw private logs to public or external AI |
| Manufacturer liaison | Track response times, issues, resolution | Existing inbound alert, no automatic outbound mail |
| Release and updates | SemVer, checksums, channel metadata, notifications | Explicit review/install, no silent device updates |

```mermaid
flowchart LR
 A[Discover / update check] --> B[Source and privacy review]
 B --> C[Canonical evidence memory]
 C --> D[Dependency gate / bounded plan]
 D --> E[Fixture or approved rig]
 E --> F[QA and privacy review]
 F --> G[Versioned records / weekly summary]
 G --> A
 D --> H[Hold / preserve]
 H --> C
```

Hermes Agent (Nous Research) is a candidate for an isolated external workstation: [upstream](https://github.com/NousResearch/hermes-agent) · [documentation](https://hermes-agent.nousresearch.com/docs/). Its memory, CLI, skills and scheduling are relevant, but no live Hermes integration or installation is claimed. Require exact source/license, approved model/backend, explicit tool allowlist, no secret import, no auto-learning from private logs, sandbox, bounded runs, independent QA and no generated code execution without approval. Existing deterministic router is not a live LLM. Preserve existing [rigs](../infrastructure/rigs/registry.json), [knowledge map](../infrastructure/knowledge/), [workflow](../infrastructure/workflows/lifecycle.md) and [resource accounting](../infrastructure/resource-accounting/README.md).

[Complete machine-readable resource cross-index](../infrastructure/registries/system-resources.json) · [Hardware capabilities](../devices/capabilities.json) · [Update channels](updates.md) · [Privacy](privacy.md).
