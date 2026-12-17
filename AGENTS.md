# EvoXTV / UAS — mandatory engineering rules

Applies to every contributor and AI provider: ChatGPT, Gemini, Claude, Grok, DeepSeek, local models and future agents. Provider-specific instructions must not weaken these rules.

1. Deliver functional implementations. Never present a dummy, placeholder, mock, fabricated result, simulation or example as a working production feature. Test fixtures are permitted only in clearly separated test code and must never appear as production evidence.
2. Act on the authorized task in the current session. Do not repeatedly describe an already completed step. If blocked, record the exact missing dependency, error and next actionable recovery step; complete independent work.
3. Reuse canonical source and prior qualified modules. Read the current repository, device checkpoint and open work orders before creating another version. No duplicate implementation, unnecessary parallel branches or redundant artifacts.
4. Verify before claiming success: compile, sign, checksum, run tests, install/upgrade on an eligible physical rig, inspect actual output and record scope. A fixture pass is not physical certification. Do not invent status, telemetry, agents or supported devices.
5. All visible controls perform a real action or are excluded/clearly disabled with a concrete reason. Accessibility, adaptive layout, safe corners, remote focus, performance and reduced motion are acceptance criteria.
6. Keep source, test evidence, production artifacts, update metadata and distribution manifests linked by version and SHA-256. Preserve previous releases, paths, rollback and signing continuity. No private credentials, keys or raw personal evidence in distributions.
7. Use appropriate available tools, MCP adapters and languages based on qualified capabilities. Do not grant all permissions or execute arbitrary external code. Human authorization and hardware protection remain mandatory.
8. Merge tested work through reviewed changes; release qualified scoped prereleases without waiting for unrelated features. Stable claims require stable evidence. Never remove an actual blocker merely by changing its label.
9. Keep a single canonical folder ownership map; new application source belongs under apps/, distribution in releases/, hardware in devices/, engine and workflows in infrastructure/. Do not bulk relocate historical files without dependency migration.
10. Upstream engineering reference: https://github.com/addyosmani/agent-skills/releases/tag/0.6.19 (reviewed release notes; not installed). Use machine-readable tools, descriptive errors, source-driven decisions and measured fixes. Do not run upstream hooks without license and security qualification.

Required release proof: actual payload hashes, build receipt, qualification receipt, version and package IDs, architecture scope, prior version compatibility, rollback notes and accurate distribution status.

## Device-first operation

Every device-facing recommendation must be derived from a fresh, scoped scan, show the observed facts, distinguish installed from enabled/authorized/working, and provide a real next action. No recommendation may imply a device is unlocked or an app is operational solely because a package exists. Preserve stock recovery, DRM and security. Query only required app visibility; do not collect identifiers or upload inventories without consent. Updates must check actual release metadata, report authentication/network failures and never equate a stale snapshot with a live check. Navigation follows the approved DEV128 foundation, evolving where usability requires.


## Interface evolution and Semantic Versioning

Upgrade the engine and evolve the appearance. DEV128 is the design foundation, not a permanent freeze. Improve performance, hardware interaction, compatibility, functionality and interface usability while preserving working controls, scrollable panels and recognizable identity. No wholesale redesign without explicit approval.

All newly distributed APKs, scripts, source archives, reports, receipts, screenshots, data exports and manifests use `devNNN-evoxtv-vMAJOR.MINOR.PATCH[-prerelease][+build]-artifact.ext`. Include edition and ABI scope for APKs. Android versionName must equal filename SemVer; versionCode increases independently. Git release tags use v<SemVer>. Keep DEV checkpoint numbers separate from release versions. Preserve historical filenames and immutable published assets; create checksum-verified versioned copies where needed. Keep canonical source filenames such as MainActivity.java and AGENTS.md unchanged for imports and links; version through Git and source archives. Record SHA-256, size, source, version and checkpoint. Do not guess legacy versions.

## Installation and 3D workspace

Preserve the real interactive 3D workspace with a direct entrypoint and 2D fallback. APK acquisition must use a trusted upstream HTTPS source, expected SHA-256 and package identity; existing packages require matching signer and an eligible version. Private GitHub credentials are scoped, temporary and never included in APKs or logs. Installation requires Android's native approval, not silent grants or permission bypass. Record staged, installed and configured as separate states; opening settings is not proof of configuration.

## DEV134 spatial interface supersedes the previous visual freeze

The approved direction is the Three.js engineering workspace as the primary application shell and matching website, not the legacy native button-list landing page. Preserve actual operations and scrolling, not the old appearance. Keep device-only controls explicitly scoped to the Android app; browser snapshots must not imply live device execution. Credentials must remain encrypted using Android Keystore-backed AES-GCM, never embedded in APK assets, JavaScript, SQLite plaintext, source, logs, screenshots or GitHub. Signing private keys remain outside the app. Existing installer verification and Android confirmation remain mandatory.

## Offline-first engineering (DEV135)

Prefer local device APIs, bundled renderers, SQLite evidence, fixed local tool operations and authenticated loopback execution. Repository records remain visibly historical; never substitute snapshots for live device measurements. APK size is not an offline qualification metric. Native packages reside in the qualified Termux host, not duplicated in every APK. Pin and hash offline dependency bundles; preserve prior scripts, raw evidence and credentials locally. Distribute only approved code, artifacts and sanitized receipts; never publish raw historical device logs or private backup archives. Stable requires independent end-to-end verification, not a name change.

## DEV136 major prerelease architecture

Use conventional canonical entry points `install.sh`, `tools/evoxtv.sh`, `tools/build-catalog.py`; keep release artifacts SemVer-qualified. Compatibility aliases must delegate rather than duplicate. Preserve immutable prior release tags and evidence, not repeated current source or raw logs. Full defaults to the spatial shell, Lite defaults to compact monitor and workflow progress. Both share embedded local SQLite catalog, native scans, access inventory, and persisted evidence; a deterministic workflow is not a language-model agent. Obtain each Android special permission through supported consent; ADB and Shizuku presence is not authorization. Do not bypass protected permissions, root, bootloader or firmware policy. Local native workflows must not require cloud or Termux; external language/toolchain executables are independently provisioned until an actual licensed and tested APK-contained runtime exists. Catalog match is not device certification.

## Mandatory universal privacy release gate
Before any collection, persistence, external transfer, upload, commit, release or automated handoff, follow the root [PRIVACY.md](PRIVACY.md). All 12 controls are mandatory; an applicable unverified or failed control is HOLD. Never treat a policy, checkbox selection or scan alone as verified PASS. Keep raw sensitive material out of GitHub and external agents; record only sanitized evidence. Preserve existing project safety constraints. If an exposure is discovered, stop propagation and report without reproducing the sensitive value. Technical enforcement and historical audits must be separately verified.

## Privacy memory skill
Load [skills/privacy-memory/SKILL.md](skills/privacy-memory/SKILL.md) before memory, file, server, plugin or outbound-transfer work. Run local privacy prechecks and independently verify all twelve controls before release.

## Operational Workflow & File Generation v2
Read [VALIDATION_IMPLEMENTATION_CHECKLIST.md](VALIDATION_IMPLEMENTATION_CHECKLIST.md) and [VALIDATION_PROJECT_ADDENDUM.md](VALIDATION_PROJECT_ADDENDUM.md) before every implementation, generation, dispatch or release cycle. Follow [PRIVACY.md](PRIVACY.md) and the [privacy-memory skill](skills/privacy-memory/SKILL.md). Record trajectory, verified files, authorized communications, pending tasks, evidence and checkpoints. Existing stricter project rules remain authoritative. Unverified applicable gates remain HOLD; documentation adoption is not runtime qualification.

## Universal engineering follow-up v1.3.0
Read [engineering-followup-format.md](docs/engineering-followup-format.md) at the start of each engineering cycle. Use the [shared engineering-followup skill](https://github.com/2chances2/UAS-The-Engine/blob/main/skills/engineering-followup/SKILL.md). Apply the seven-section report, verified evidence, retry history, independent release gates and final Vibe control panel. Preserve all existing project-specific instructions and approval limits.

Use the canonical context-aware Vibe planner: rank eligible assignments by dependencies, criticality, actual evidence, resources and project limits. Preselect only a bounded READY batch; show blocked/conditional/running work separately and retain all queues. Mandatory safeguards cannot be disabled. Automated cycles must load current policy before planning.

Use the approved [Vibe control panel](docs/vibe-control-panel.md) and its shared tested advisory planner for each follow-up. Load current project queues and independently verified readiness, not example selections. The planner does not authorize execution or release.

## Portfolio monitor and status records
After each bounded engineering cycle, record sanitized evidence and update the [central portfolio monitor](https://github.com/2chances2/UAS-Monitor-Status) according to its refresh contract. Preserve native queues, original receipts and independent release gates; do not treat the monitor as live telemetry or execution authority. Verify GitHub read-back and synchronize approved Basic Memory and local records; record unavailable destinations. The standalone UAS-Monitor-Status repository is the canonical private monitor; preserve the original Engine monitor directory as historical evidence.

## Universal production-readiness skill v1.1.0
Load [skills/production-readiness/SKILL.md](skills/production-readiness/SKILL.md) at the start of every authorized engineering cycle and before shipping. Owner-approved 2026-12-17: no blanket Production HOLD. Reassess exact candidate-specific evidence and advance readiness to QUALIFIED as soon as the 50 production, 12 independent privacy and all applicable project/native/recovery gates pass or have independently justified N/A where allowed. Missing/stale evidence is QUALIFICATION_PENDING; a concrete unresolved gate is QUALIFICATION_BLOCKED. Legacy HOLD remains a compatibility release field, not a permanent lock. Production approval and actual deployment remain separate, and all stricter project gates, authorization, privacy, resource and worker limits remain binding. This rule does not authorize new schedules, self-approval, deployment, unattended merges or expansion of restricted scopes. New repositories inherit the skill. Documentation adoption is not runtime enforcement.

## Owner-authorized L6 conditional development merges (2026-12-16)
Load the [canonical L6 policy](https://github.com/2chances2/UAS-The-Engine/blob/main/docs/l6-conditional-development-merge-policy.md) before every proposed autonomous development merge. The owner grants conditional development-merge authority only after repository-specific activation and exact-PR gates pass; until then HOLD, no unattended merges. This narrow authorization does not supersede stricter native controls, production/release approval, spending or destructive-operation restrictions, global three-worker cap, privacy gates or existing schedules. No admin bypass, self-approval or self-modification. The monitor remains advisory; a qualified execution host and verified server enforcement are required. Existing governance history is preserved.

## Repository front page and change log

Owner-directed 2026-12-17: README.md presents the newest actual versioned design, implemented features, source/usage and material qualification limitations. Distinguish newer source candidates from last working, installed or published versions; use only verified screenshots or explicitly labelled design references. Never replace a protected original design or present planned capabilities as working. Record dated progress, tests, changes, historical versions and evidence links in CHANGELOG.md and project receipts; generated progress dashboards belong outside README.md. Refresh the product front page only when design, features, version, entry points or material status changes. Preserve historical Git revisions and independent gates; this rule grants no new execution, deployment or schedule authority.

## Mandatory version and design preservation gate (SG-01–SG-16)

Before any modification, every agent and worker MUST inspect the current default branch, approved release/tag, version manifests, changelog, design archive, source and README. Record the baseline commit, component versions, feature inventory and artifact hashes. Compare versions within each component and distinguish design milestones from implementation versions. Never infer approval from a higher version number. If the approved baseline is missing or contradictory, STOP affected work.

Preserve the latest owner-approved design, layout, features, native gates, existing validation controls (including the Supreme 62 where applicable), privacy rules and production HOLD. No downgrade, whole-design replacement, feature removal or baseline substitution without explicit owner authorization. Use incremental changes and a recoverable snapshot. For UI changes, capture actual before/after browser screenshots at matching viewports, compare layout and interactions, and run functional and visual regression tests. Historical images or mockups cannot substitute for actual captures. Missing evidence blocks affected publication.

Before merging or publishing, re-read the target head and repeat comparison if it changed. Require evidence of preserved features, tests, rollback and authorization. Update the changelog and README front page with accurate component versions, latest verified design/features, source links and actual screenshots where qualified; label missing or staged evidence. Verify committed README and artifact links by readback; distinguish GitHub source from live deployment. Do not bypass native gates or change schedules or deploy without authorization. These instructions are mandatory agent policy; CI and branch protection must be independently configured and verified before claiming automated enforcement.
