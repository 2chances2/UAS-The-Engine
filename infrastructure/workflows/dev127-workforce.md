# DEV127 workforce and engine plan

The UAS deterministic controller remains authoritative for task eligibility. Agent runtime is a separate, optional external rig; no LLM or agent is newly deployed by the dashboard.

| Role | Tools | Required authority |
|---|---|---|
| Director (human) | Review plans, release records | Owner approval |
| Coordinator | Queue validator, deterministic planner, evidence memory | Cap 20 selected per wave |
| Device intelligence | Search, registry, source intake | Bounded discovery, provenance |
| Hardware specialist | Read-only ADB, Android APIs | Exact device identity; qualified rig |
| Software specialist | GitHub branch, CI, SDK | Scoped branch and tests; no protected device changes |
| Design specialist | Figma MCP, shared tokens, browser QA | Design review; no fabricated functions |
| QA specialist | Fixtures, physical receipts, accessibility | Independent acceptance |
| Memory librarian | Git, SQLite, graph | Source-linked records; no raw private evidence export |
| Production manager | Build, sign, manifest, rollback | Qualified build and signing continuity |
| Logistics specialist | Artifact inventory, supplier records | Verified receipt; no automatic purchases or messages |
| Release controller (human) | Review gates and PRs | Explicit release approval |

## Runtime contract
- Start with OpenAI Agents SDK or equivalent orchestration on the external workstation, once model/provider and budget are configured. Agent tools are typed, permission-scoped and explicitly allowlisted.
- Each run records work-order ID, actor/agent ID, tool, rig, start/end, input digest, result digest, evidence scope, disposition and human approval reference. A state transition requires observed evidence; never infer a PASS from a tool call alone.
- Register all available integrations, including design tools, but activate only those required by a selected assignment. No blanket credentials, plugin grants, or automatic execution of generated code.
- Keep the TV lightweight. Native Java controls and loopback MCP serve device-local operations. Heavy model inference, Blender, compilation and CI execute on qualified rigs.
- No LLM-backed runtime or new agent is active in this revision. The roles in the command center are proposed responsibilities and readiness labels, not live activity.
