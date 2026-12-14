# DEV123 remote and intelligence integration contracts

## Transport boundaries
- Local ADB: existing authorized loopback, exact device fingerprint and public-key continuity; read-only fixed adapter. No new key, network exposure or debugging configuration.
- Remote v2: local TCP service responds on 6466/6467; explicit native pairing and peer certificate validation needed before remote control. Not a shell transport.
- Tellyscope / A4 TV Bridge: external phone-side apps; review exact APK publisher, license, permissions, version, integrity and supported OS before controlled testing. A4 upstream MIT, phone API26+; root-capable and system-changing features excluded from UAS automatic execution.
- Scrcpy: official upstream Apache-2.0, target API21+; host executable/server not qualified on TV. Display capture and control require separate authorized host session.
- SSH/SFTP: official Termux package candidate 10.6p2-1, not installed. Plan key-only, known-host verification, explicit peer allowlist, limited file transfer directory, no public exposure, no password login, no auto-start, separate review before deployment. No active listener or config change.
- Bluetooth: adapter ON; Generic.kl directional, enter, home, back and volume mappings inventoried. No pairing, physical input playback or key changes.
- Cast and AirPlay packages/services detected; DLNA and actual peer streaming unverified. No LAN scan or media session initiated.
- Independent workstation/Fastboot: only the television host is connected. HOLD.

## AI roles and evidence
Architecture-review owns interfaces and dependency contracts. Hardware-audit owns exact identity and native service evidence. QA-evidence owns scoped fixtures, failure records and independent review. The deterministic router checks scope, mutation gate, dependencies and external qualification before assigning roles. It does not call LLMs or execute generated shell commands.

Evals-inspired method: versioned cases, expected output, deterministic assertions, failed cases retained, no promotion without review. Autoresearch-inspired method: immutable baseline, bounded single-variable offline experiments, fixed metrics and rollback; no GPU training or automatic source updates. Graphify and Context Mode remain optional external tooling pending runtime and license gates.

Source indexes and representative skill documents are stored locally as untrusted reference data. No external skill installed or allowed to override UAS policy. Source metadata and hashes exported, not copied third-party code. Context Mode declares Elastic-2.0 and Node >=24.15; not assumed permissive. Autoresearch SPDX metadata absent; no code reuse.
