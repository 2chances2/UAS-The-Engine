# Engineering follow-up standard

Version: 1.3.0 | Updated: 2026-12-15 | Scope: all existing and future engineering repositories, projects, reusable skills, development progress, automation, testing, deployment, and production releases, subject to project-specific mandatory policies.

Every engineering follow-up must use this exact order:

1. **Current development status** — project, active version, checkpoint, build lock, environment and status counts.
2. **Verified progress and completed assignments** — assignment IDs, acceptance criteria, actual test evidence and artifact references.
3. **Pending assignments and blockers** — retain unresolved items, dependencies, next recovery action and any approval needed.
4. **Execution results and retry history** — timestamps, commands, exit status, hashes, test results, attempt count and changed conditions.
5. **Recommendations and next development priorities** — rank eligible assignments and explain dependencies.
6. **GitHub, Basic Memory and local execution records** — exact paths, commit IDs, checksums and verified synchronization status for each destination; disclose inaccessible destinations.
7. **Vibe development control panel** — interactive, always last, with recommended assignments preselected.

## Universal applicability
Use this standard for source repositories, reusable skill specifications, research-to-implementation workflows, engineering progress, CI/CD, release qualification, recovery and production operations. Every project maintains an independent assignment queue, evidence, version history and release gates. Do not confuse a planned assignment, successful build or simulated test with verified production readiness. For production, record regression results, deployment target, rollback readiness, release acceptance and post-deployment verification where applicable. Preserve project-specific limits, approvals and protections. Apply this shared standard by reference rather than duplicating divergent policies.

## Follow-up validation checklist
- [ ] Reconcile active checkpoint, version and build lock.
- [ ] Inspect current project policy, assignment queue and acceptance criteria.
- [ ] Verify completed assignments against actual evidence.
- [ ] Preserve pending assignments and identify actionable blockers.
- [ ] Record commands, exit status, hashes, tests and retry history.
- [ ] Check preservation of existing functionality, UI, data and protected settings.
- [ ] Recommend next eligible assignments in dependency order.
- [ ] Verify GitHub, Basic Memory and local receipts independently.
- [ ] Verify applicable production gates, regression, deployment, rollback and post-deployment evidence.
- [ ] Disclose any unverified result, inaccessible destination or deviation.
- [ ] Render the interactive Vibe panel last, with recommended assignments preselected.

## EvoXTV-specific constraints
Preserve existing policy, UI, data and firmware. Show all ten priorities as selectable checklist items; selections are not PASS evidence. All ten priorities remain available; maximum three eligible assignments per cycle and three retries per changed transient failure. Track fifteen independent stock-TV gates separately. Do not silently change the established engineering loop or project-specific policies.

## Vibe development control panel

Provide selectable assignment IDs and titles, recommended defaults, execution mode and project-specific limits. Offer a single action to submit selected assignments for the next cycle. Include options for actual execution evidence, GitHub/Basic Memory synchronization and local records. Selections indicate intent, not execution or PASS. If interactive rendering is unavailable, provide a Markdown checklist fallback. No report content should follow the panel.

EvoXTV checklist (all ten user-selected priorities retained; preselection in live reports follows current recommendations and explicit user selections):

- [ ] 01 Native AI / JNI integration
- [ ] 02 Shizuku authorization and APIs
- [ ] 03 Local APK update mechanism
- [ ] 04 Report regression
- [ ] 05 Permission center
- [ ] 06 ADB connection management
- [ ] 07 Adaptive performance
- [ ] 08 Automatic startup and recovery
- [ ] 09 Background monitoring
- [ ] 10 Stock-TV qualification

Before submitting: enforce project limits; reconcile the active build first; make actual source changes where applicable; verify results; retain unresolved work. Preserve all mandatory engineering policies.

## Context-aware Vibe planner and automation contract (v1.3.0)

The control panel is an operational decision surface, not a flat checklist. Always retain the complete canonical assignment registry, including PASS, HOLD, pending, selected, and deferred work. Render the panel last, after the seven-section report. Use a compact project-specific view for single-project cycles and a grouped portfolio view for universal cycles. Title: "Vibe development control panel — [project or portfolio]"; subtitle: actual next cycle and target version, or "target version not yet assigned". Never invent telemetry, dates, versions or completion.

### Eligibility and ranking
Before recommending work, reconcile current checkpoint, build lock, pending calls, dependency graph, actual connection and resource state, recent evidence, approval scope, project policy, cost and recovery readiness. Unknown is not eligible by default. Classify each assignment independently:
- READY: prerequisites, authority, tools and resource budget verified; no overlapping operation.
- CONDITIONAL: a named prerequisite must be verified first; may enter the planned queue but not today's executable budget.
- BLOCKED: unavailable dependency, unchanged failure, missing authority, privacy gate, device offline or unsafe resource state. Show exact blocker and smallest authorized recovery action. Never preselect the blocked operation itself.
- VERIFIED: existing scoped PASS evidence; retain, deselect by default, repeat only for a specific regression trigger or explicit request.
- RUNNING: existing operation or outstanding call; recover its result, never duplicate it.

Separate execution eligibility from outcome (PASS/PARTIAL/HOLD/FAIL/PENDING), user selection and priority. An unresolved item is not automatically recommended. Rank by dependency order and criticality: P0 safety/data integrity, pending operation reconciliation, broken build/recovery or release-blocking prerequisite; P1 functional blockers, regression or required acceptance evidence; P2 optimization, coverage and maintainability; P3 optional exploration. Within a priority prefer actions that unblock more verified downstream work, have stronger current evidence, lower risk/cost/resource use and fit the remaining cycle budget; break ties by stable project/assignment ID. Do not manufacture numeric confidence or resource estimates. Recompute when context or scope changes. Recommend independent work when one project is blocked. For unknown connectivity recommend a scoped connection probe or receipt retrieval, not an install/build/dispatch.

### Panel composition and controls
Show a small current-context summary (verified metrics, connectivity, resource warnings, actual cycle/version), then scope and mode controls. Modes: full implementation and verification; lightweight resource-efficient execution; functional development; physical qualification; testing/recovery only; production/deployment qualification; memory synchronization. Modes change the eligible recommendation set, not safety policy. Show recommended next batch first, grouped by project with stable original IDs, short status/priority, eligibility and one concrete reason or blocker. Keep the rest of each canonical queue accessible via expandable groups or compact sections; never substitute a summary for the full registry. Show selected / total queue, executable selected / per-project budget, and deferred/blocked counts separately. Select all means queue intent, never permission to exceed limits; Recommended resets to the ranked eligible batch, Clear clears selections, group selection respects scope. User-selected blocked work remains deferred, not executable. Changing scope/mode recalculates recommendations; preserve explicit choices where still applicable and surface conflicts. Include one submit action with exact selected IDs, scoped plan, eligible execution budget, deferred dependencies, mode, retries, mandatory requirements and parent receipt; one copyable checklist. Do not label a task complete from a checkbox.

### Automation and safety
For each automated cycle, load the latest approved canonical policy and current project rules before planning; reconcile running processes/call IDs and last verified receipts. Use an idempotent bounded check -> plan -> implement -> verify -> persist -> requeue loop. Resume actual work, do not rerun completed assignments unless regression evidence warrants it. A retry requires changed conditions, at most three unless a stricter project rule applies. Do not retry a pending side effect, spin on an unchanged failure, or invent a new version to mask a blocker. Adapt to available RAM, disk reserve, device access, provider limits and cost; free-first and moderate AI where applicable. Preserve existing schedules and queues; no new schedule, expense, pairing, dispatch, firmware change or restart is authorized by selection alone. Separate explicit restart consent (off by default, Windows only when relevant) from readiness checks; never auto-restart when a project rule forbids it. Mandatory evidence, privacy, release, local/cloud synchronization, rollback, and queue preservation are non-disableable safeguards, not optional UI toggles. A report must disclose actual execution, retries, constraints and failed destinations. Scheduled runs use a text/Markdown fallback if interactive rendering is unavailable; never claim a native agent or schedule is active without verification.

### Project-specific application
EvoXTV: retain ten priorities and fifteen independent stock gates; at most three eligible assignments per cycle, no overlapping build, protect existing spatial UI/4K pipeline and authorization. Live Document OS: at most twenty eligible assignments, preserve v189/native field and template authority; prioritize native adapter and evidence parity over more disconnected fixture expansion. OSIRIS: preserve protected disk reserve and backups, console-only AIO preference, no unnecessary or unapproved restart, supported recovery only. Message Gateway: retain fourteen priorities and thirty-six connection tasks, free-first, moderate AI, no unapproved Windows restart, live pairing or dispatch; resource gates before optional services. Universal scope: do not impose one project's numerical limits on another; budget independently and avoid device contention. All stricter current project rules win. Examples and UI defaults are illustrative, not permanent selections or new authorizations.

### Recommendation examples (not live evidence)
Offline Android: recommend connection recovery/check outstanding build receipt; defer JNI compile, install and stock testing until reachable and lock reconciled. Low RAM: prefer bounded deterministic local checks and defer heavy optional services. Native validator has fixture PASS but is not wired: prioritize native adapter and real parity evidence, do not claim production acceptance. Previously verified task: leave unchecked unless a new revision, incident or user request requires regression. If no work is eligible, recommend only an authorized blocker-resolution step or report HOLD without executing. Always explain why the recommended batch is reasonable now.
