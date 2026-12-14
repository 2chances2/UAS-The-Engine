# UAS industrial infrastructure — DEV123 addendum

## Scope and boundaries
DEV123 remains the engineering checkpoint: 60/130 evaluated (21 PASS, 37 PARTIAL, 2 HOLD, 70 queued). No new numbered assignment executed. DEV100–123 releases/evidence immutable; DEV120 Light/Full and active DEV119 hook preserved. New integration branches are quarantine/intake, never automatic merges or deployments.

## Repository path contract
| Path | Ownership |
|---|---|
| releases/devNNN/ | Historical signed-off release/evidence, no edits to released scripts |
| infrastructure/cli/ | Read-only planning, status, source/gate validation |
| infrastructure/harness/ | Deterministic fixture tests; independent QA |
| infrastructure/contracts/ | Device identity, tool, agent, release and evidence interfaces |
| infrastructure/registries/ | Upstream provenance, board/source metadata, tools and communications |
| infrastructure/rigs/ | Fixture, reference TV, independent workstation, electronics service lab |
| infrastructure/workflows/ | State machines, review, evidence capture, rollback |
| infrastructure/knowledge/ | Obsidian-compatible Markdown vault and Canvas map; provenance links |
| docs/infrastructure/ | Human-readable system maps and dashboard |
| history/ | Immutable archived evidence, original hashes and redaction records |

## Industrial model
Adapted from ISA-95 (not a claim of conformance): L0 physical devices; L1 native sensors/ADB/authorized interfaces; L2 isolated control adapters, locks and resource gates; L3 orchestration, QA, work orders and evidence; L4 release/portfolio and owner decisions. Toyota-inspired stop-on-fault (jidoka) and just-in-time loading: no optional dependency at startup. NIST SSDF: prepare, protect, produce well-secured software, respond to vulnerabilities. SLSA provenance/SBOM as future supply-chain gates, not certified. Each work order carries assignment ID, device fingerprint, source commit/license, preconditions, bounded execution, measured result, artifact hash, reviewer and rollback.

## Lifecycle
DISCOVERED → SOURCE_PINNED → REVIEWED → FIXTURE_PASS → PHYSICAL_SCOPED → RELEASE_CANDIDATE → OWNER_APPROVED. A missing gate yields HOLD or PARTIAL, never implicit promotion. Any failing test quarantines candidate, retains evidence and preserves prior working state. Recovery and release require independently qualified transport, exact board and firmware, verified backups, rollback and explicit approval. A startup profile change is a separate reviewed operation. No arbitrary shell commands, unapproved installs, pairing, protected writes, or speculative hardware probing.

## Agent logic
Coordinator reads immutable queue and caps eligible assignments at 20; architecture owner defines contracts; hardware owner qualifies board and transport; source reviewer checks publisher/license; development agent builds in isolated branch; QA runs fixtures and physical checks; release manager verifies artifacts; evidence librarian records append-only observations and links. Communication agent produces drafts/alerts only; sending requires channel authorization and explicit policy. Current CLI and harness are offline prototypes; no autonomous execution or LLM runtime.

## Support at every state
Online: scoped read-only inventory. Degraded: bounded retry, log, retain original startup. Offline: local receipt and external-host HOLD. Unknown identity: quarantine. Failed boot: independent documented recovery only, no repeated blind transitions. Recovery candidate: exact image and authorization checks before any change. Restored: compare identity, native media/remote/HAL regression and rollback record. Escalate unresolved items to human service technician.

## External integrations
Source snapshots stay untrusted; code is not executed merely because a repository supplies a README or SKILL. Pin exact commit, inspect license and distribution conditions, dependencies, SDK/ABI, APK signatures and permissions. Separate GPL projects from proprietary/unlicensed release-only artifacts; no unlicensed code merge. Use adapter contracts on demand. Smart Connections and Open Connections are optional desktop knowledge plugins; no embeddings or API credentials sent automatically. Basic Memory is a secondary knowledge view; Git + SQLite evidence remains canonical. Miro/Mapify/MindMap can visualize a reviewed graph, not become a source of truth.

## Consolidated research and source intake

[Current checkpoint](../docs/CURRENT.md) · [Global firmware library](../docs/firmware/README.md) · [Eight source manifests](registries/intake-branches.json). All eight pinned intake manifests are now preserved in main under `infrastructure/intake/`; original branches and open PRs remain. No executable upstream code imported. Supabase project detected; UAS tables absent at last check. Git and local evidence remain canonical.
