# UAS repository governance
Date: 2026-12-14. Private owner-led repairability research. Preserve native applications, media licensing, security and hardware. Work within resource budgets.

## Operational configuration
- Main is the canonical integration branch. Intake branches remain independent until review. Never force-push or rewrite published DEV120 prerelease history.
- Prefer reviewed pull requests for new work. Preserve evidence, checksums, existing 130-assignment queue, native television features and prior releases.
- An intake manifest is research metadata, not a qualified executable. No blanket installation, automatic release promotion or hardware mutation.
- Scope GitHub Actions credentials to contents:read except the existing dedicated publisher; do not expose secrets, use external paid services, or create scheduled CI for unchanged evidence.
- The new qualification workflow checks the two published edition hashes, Bash syntax, the historical DEV123 queue fixture and resource accounting unit tests. One runner, path filters, three-minute timeout. Does not test physical hardware, publish releases, or approve PRs.
- GitHub currently returns 403 for repository rulesets (requires eligible plan/public visibility), and main reports protected=false. These policy files and CI checks are advisory, not enforced branch protections. Do not make repo public or purchase subscription to work around this.
- No independent admin setting write action is available in the connected GitHub tools. See repository-settings.json for intended settings; apply manually when available. Before making CI required for every PR, remove the PR path filter or add an always-running required gate so documentation-only PRs do not hang.
- Keep merge commits enabled because existing history includes merge commits; do not require linear history while using that workflow. Use squash for ordinary feature work when appropriate. No automatic branch deletion, broad bypass, auto-merge or mass merging.
- Do not create credentials, deploy keys, webhooks, public Pages, or new external access without a specific need and owner approval.
- No project-wide license is assigned automatically: component provenance and upstream license obligations remain separate.

## Review gates
Owner approves changes and protected operations. Verify exact source commit, license, dependencies, identity, measured evidence, authorization, rollback and resource impact. If evidence is unchanged, stop. Stable release remains HOLD.
