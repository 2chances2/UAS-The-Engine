# EvoXTV · Release channels and naming

New public-facing naming uses Semantic Versioning (https://semver.org/). Existing immutable tags, file paths, evidence checksums and historical build aliases remain intact.

| Channel | Version/name | Status |
|---|---|---|
| Experimental archive | v0.0.120-light and v0.0.120-full | Existing prereleases; not stable or flashable ROM |
| Alpha | [0.1.0-alpha.9](https://github.com/2chances2/UAS-The-Engine/releases/tag/v0.1.0-alpha.9) | Published private prerelease; Light/Full universal APKs, ARM32 reference installation; ARM64 not physically tested |
| Beta | 0.x.y-beta.N | Future tested-device candidate |
| Stable | 1.0.0 | HOLD pending release acceptance |

Naming for future qualified deliverables: `uas-tv-light-0.1.0-alpha.1.sh`, `uas-tv-full-0.1.0-alpha.1.sh`, `EvoXTV-0.1.0-alpha.1-release-notes.md`, `EvoXTV-0.1.0-alpha.1-evidence.json`, `SHA256SUMS`. These are conventions, not created binaries. Internal work orders can retain existing IDs for audit.

Use human-readable issue and milestone names, reproducible SHA-256, hardware qualification matrix, installation and recovery instructions. Never rewrite existing release tags or claim untested compatibility.

[UAS TV Light](../tools/uas-tv-light.sh) and [UAS TV Full](../tools/uas-tv-full.sh) are new read-only candidates, not released or deployed controllers.
