# DEV129 registry and language ownership

Reference: [OpenCE](https://github.com/OpenCommunityEdition/OpenCE) uses platform-specific build guides, Python build tooling and signed SHA-256 manifests. It is a distinct game project; no source was imported. [GitHub Packages](https://docs.github.com/en/packages/learn-github-packages/introduction-to-github-packages) is for reusable libraries and images; APK releases remain in GitHub Releases.

| Layer | Registry / language | Current choice |
|---|---|---|
| TV app | Java, Android SDK | Existing universal DEX build; Maven only if reusable AAR/JAR modules are published |
| Web | JavaScript, CSS, HTML / npm | Pinned Three.js dependencies; private npm publishing only for an actual reusable library |
| External engineering | Python and shell | Existing MCP and build tools; Python dependency locking; no Ruby or NuGet requirement |
| Native adapters | C/C++ or Rust | Only when a measured capability requires JNI, separate ABI qualification |
| Network services | Python or Go | External host, typed interfaces; no redundant runtime |
| Build/agent rigs | GHCR OCI containers | Candidate for reproducible external builds, no TV container requirement |
| Windows controller | NuGet/.NET | Only if a .NET component is developed |

No package registry has been enabled or published by this change. No artificial language quotas. Private package access and credentials must be explicitly scoped. No automatic debloat, root, firmware flash or side-loading.
