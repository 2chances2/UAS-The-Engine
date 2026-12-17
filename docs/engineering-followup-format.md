# Engineering follow-up standard

Version: 1.3.0 | Updated: 2026-12-15 | Scope: all existing and future engineering repositories, projects, reusable skills, development progress, automation, testing, deployment, and production releases, subject to project-specific mandatory policies.

Every engineering follow-up must use this exact order:

1. **Current development status** — project, active version, checkpoint, build lock, environment and status counts.
2. **Verified progress and completed assignments** — assignment IDs, acceptance criteria, actual test evidence and artifact references.
3. **Pending assignments and blockers** — retain unresolved items, dependencies, next recovery action and any approval needed.
4. **Execution results and retry history** — timestamps, commands, exit status, hashes, test results, attempt count and changed conditions.
5. **Recommendations and next development priorities** — rank eligible assignments and explain dependencies.
6. **GitHub, UAS-Memory and local execution records** — exact paths, commit IDs, checksums and verified synchronization status for each destination; disclose inaccessible destinations.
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
- [ ] Verify GitHub project, UAS-Memory and local receipts independently.
- [ ] Verify applicable production gates, regression, deployment, rollback and post-deployment evidence.
- [ ] Disclose any unverified result, inaccessible destination or deviation.
- [ ] Render the interactive Vibe panel last, with recommended assignments preselected.

## EvoXTV-specific constraints
Preserve existing policy, UI, data and firmware. Show all ten priorities as selectable checklist items; selections are not PASS evidence. All ten priorities remain available; maximum three eligible assignments per cycle and three retries per changed transient failure. Track fifteen independent stock-TV gates separately. Do not silently change the established engineering loop or project-specific policies.

## Vibe development control panel

Provide selectable assignment IDs and titles, recommended defaults, execution mode and project-specific limits. Offer a single action to submit selected assignments for the next cycle. Include options for actual execution evidence, GitHub/UAS-Memory synchronization and local records. Selections indicate intent, not execution or PASS. If interactive rendering is unavailable, provide a Markdown checklist fallback. No report content should follow the panel.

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

## Release progression selector (release workflow v1.0.0)

Every Vibe control panel must offer a dedicated Release pathway, independent of development execution mode. Default to Continue development; recommend the earliest actionable release step from current verified evidence, never automatically select production. Use these choices:
- R0 Continue development: implement eligible blockers; no release action.
- R1 Assess release readiness: reconcile exact source/build/artifact/version and destination; show independent gate results and ranked blockers.
- R2 Prepare release candidate: finish eligible release-blocking work, build/package/sign where authorized, verify hashes, regression and provenance; candidate only, no publication.
- R3 Qualify release candidate: verify native integration, physical/target tests, security/privacy (all 12 controls PASS or justified N/A), installation/upgrade, backup and rollback readiness, acceptance authority and scope.
- R4 Stage / pre-release: only to explicitly approved private staging or test channel after applicable gates and destination authorization; verify actual deployment, health and rollback path.
- R5 Request production release: select exact project, candidate version, immutable artifact digest, release channel/destination and approval scope. All applicable gates must have independent evidence; obtain any required separate approval before publication, tagging, installation, or deployment. If any gate is unknown, failed or stale, HOLD promotion and recommend the next eligible prerequisite. Never promote a project simply because another project is ready.
- R6 Post-release verification: independently verify deployed identity, smoke tests, health and rollback readiness, persist release receipt and monitor under approved scope; a release action alone is not stable acceptance.
- R7 Rollback / recovery: only under applicable supported recovery policy and authorization; verify target and backups first, stop on uncertain side effects, and record actual recovery evidence.

Show a compact release stage ladder with current verified stage, recommended next step, exact blockers and independent project-specific gate status. Display release channel (private candidate, staging/pre-release, stable production), version/digest or unknown, and target or unknown. Keep R5 distinct from readiness/RC work and from R7. Offer "Advance toward release" (execute only the next eligible prerequisite within budget, never automatically publish) and "Request production release" (fresh preflight and required authorization, no bypass). No checkbox is acceptance. Existing development queue and retry/approval rules, free-first resource limits, rollback and privacy protections remain mandatory. All release decisions are project- and revision-specific; never infer readiness from fixtures alone. Unattended runs may recommend or qualify bounded prerequisites; no new production permission, channel, expense, dispatch, reboot or schedule is inferred. Include the selected release pathway in the next-cycle request and Markdown fallback; render the Vibe panel last. The advisory planner remains v1.3.0 and does not authorize release.

## Central portfolio status monitor
After each bounded cycle, follow [monitor refresh contract](https://github.com/2chances2/UAS-Monitor-Status/blob/main/README.md). Record all project checkpoints and scoped outcomes, keep the canonical native queues and immutable receipts, update the evidence-backed portfolio snapshot and generated dashboard, validate and scan the outbound records, push to the approved private monitor location, verify read-back and synchronize approved memory/local copies. Record stale, blocked or unknown observations explicitly. No monitor result authorizes release. The verified private UAS-Monitor-Status repository is the canonical status destination; retain the Engine monitor directory as historical evidence. Existing automation schedules and project-specific limits remain unchanged.

## L6 conditional autonomous development merge amendment (2026-12-16)
Apply the [owner-authorized canonical L6 policy](https://github.com/2chances2/UAS-The-Engine/blob/main/docs/l6-conditional-development-merge-policy.md). Prior blanket restrictions on automatic development merges remain effective until each repository and execution host has independently qualified the L6 activation and per-PR gates. No monitor execution authority, automatic release, production deployment, spending, destructive action or changes to existing schedules or worker limits. This amendment records authorization only; runtime remains HOLD until evidence permits activation.

## GitHub-native UAS Memory amendment (2026-12-16)
Apply the [primary engineering memory policy](https://github.com/2chances2/UAS-Memory/blob/main/docs/memory-provider-cutover-policy.md) and [routing index](https://github.com/2chances2/UAS-Memory/blob/main/memory/index.md). UAS-Memory via the existing authenticated GitHub interface replaces routine engineering memory writes to Basic Memory. Basic Memory remains a legacy read/export source only for migration, verification and recovery. Keep original project evidence and restricted local records, use sanitized immutable memory receipts, verify readback and retain all existing limits, authority, privacy and release gates. No live custom MCP endpoint is required for this workflow or claimed. This supersedes prior memory-destination wording only; schedules and execution authority do not change.
