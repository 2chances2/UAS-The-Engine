# Vibe development control panel

Policy v1.3.0 | Shared planner implementation, advisory only.

Canonical [policy](https://github.com/2chances2/UAS-The-Engine/blob/main/docs/engineering-followup-format.md), [skill](https://github.com/2chances2/UAS-The-Engine/blob/main/skills/engineering-followup/SKILL.md), [planner source](https://github.com/2chances2/UAS-The-Engine/blob/main/skills/engineering-followup/vibe_planner.py), [regression suite](https://github.com/2chances2/UAS-The-Engine/blob/main/skills/engineering-followup/test_vibe_planner.py).

Always render the approved panel last: verified context and next cycle/version; scope and mode; recommended batch first; full canonical queue and blocked/deferred view; stable assignment IDs; P0-P3 priority, eligibility and outcome separately; selected/total and per-project executable budget; Select all, Recommended, Clear; retry ceiling; locked safeguards; one submit action and copy checklist. Explicit restart request is off by default and cannot override project rules.

Keep ten priorities and fifteen separate stock-TV gates; three eligible assignments maximum. Load current build lock and device evidence.

Use reviewed local copies of the shared Python files; run `python -m unittest -v test_vibe_planner` in their directory. Feed the planner a JSON object via stdin with tasks, limits, scope, mode and optional selected project/ID pairs. All readiness flags must derive from current independent evidence; absent flags or limits defer work. The planner returns recommendations and queue data, not commands or execution authority. Do not auto-execute output. Use actual project registry and stricter limits, not example UI rows. Scope and mode changes recompute eligibility; preserve explicit deferred selections. Review the plan and enforce all project policies before any actual operation. No runtime integration, physical qualification or production release is implied by this reference.
