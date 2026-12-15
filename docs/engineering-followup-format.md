# Engineering follow-up standard

Version: 1.2.0 | Updated: 2026-12-15 | Scope: all existing and future engineering repositories, projects, reusable skills, development progress, automation, testing, deployment, and production releases, subject to project-specific mandatory policies.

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
Preserve existing policy, UI, data and firmware. Show all ten priorities as selectable checklist items; selections are not PASS evidence. Current user selection: all ten; maximum three eligible assignments per cycle and three retries per changed transient failure. Track fifteen independent stock-TV gates separately. Do not silently change the established engineering loop or project-specific policies.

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
