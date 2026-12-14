# UAS consolidated source and cloud registry

Preserved 19 original acquisition/research entries; added 16 storage, distribution, compute, and transfer entries. The TeraBox share and TeraBox hosting capability are distinct roles. Capacities below are previous research leads, not fresh quota verification. No new account provisioned, no payment authorization, no cloud binary upload.

## Firmware and research sources

| Source | Evidence |
|---|---|
| [Yandex T615T02 folder](https://disk.yandex.ru/d/kMq8a69TSK2I_A) | Russian / 13 files and provider hashes |
| [Internet Archive V302](https://archive.org/details/v-8-t-615-t-02-lf-1-v-302) | Reported size and MD5 match Yandex |
| [Blanca](https://blanca.com/TCL/T615T02/) | Different size listing |
| [TeraBox](https://www.terabox.com/wap/share/filelist?surl=VtiZhqF-yUNCGMWcpz_N4w&path=/TCL/T615T02/T615T02-OTA&) | V305 lead, not acquired |
| [Telegram announcements](https://t.me/tclupdates) | Multilingual community |
| [Telegram discussion](https://t.me/tclupdates_discussion) | Owner reports |
| [Firmware bot](https://t.me/FirmwareTCLbot) | Manual search |
| [4PDA](https://4pda.to/forum/index.php?showtopic=1040297&st=57100) | Russian V302/V305 reports |
| [Mundo Técnico](https://www.mundotecnico.info/) | Spanish service records |
| [AVS Forum](https://www.avsforum.com/posts/63559388/) | Community firmware lead |
| [AVForums](https://www.avforums.com/threads/tcl-tvs-software-firmware-downloads.2291848/) | International firmware discussion |
| [XDA](https://xdaforums.com/f/philips-sony-tcl-android-tv.8551/) | Android TV engineering |
| [Whirlpool](https://forums.whirlpool.net.au/thread/9z4y1plm) | Australian models |
| [Firmware tracker](https://faserf.github.io/TCL-Discussion-Telegram/firmwares/) | Catalog may lag actual releases |
| [Chipset tracker](https://faserf.github.io/TCL-Discussion-Telegram/chipsets/) | Platform leads |
| [TCL support](https://support.tcl.com/) | OEM service |
| [TCL USB update](https://support.tcl.com/en_CA/how-to-perform-a-manual-update-on-tcl-google-tvs) | Exact-model official update process |
| [TCL source](https://github.com/TCLOpenSource) | OEM OSS |
| [Sony OSS](https://oss.sony.net/Products/Linux/TV/category02.html) | Related source; not TCL compatibility |

## Hosting and processing registry

| Candidate | Role | Evidence / limitation | State |
|---|---|---|---|
| [Android File Host](https://androidfilehost.com/) | android-distribution | Android developer hosting; advertised unlimited storage/bandwidth in earlier research | HOLD_UPLOAD_RIGHTS_PRIVACY |
| [SourceForge](https://sourceforge.net/) | open-source-distribution | Open-source project distribution, not unrestricted private backup | HOLD_LICENSE_PUBLICATION |
| [DevDrive](https://devdrive.cloud/) | android-distribution | Earlier research: 10 GB free, 1 GB per file; individual ZIPs exceed reported limit | HOLD_FILE_LIMIT |
| [GitHub Releases](https://github.com/2chances2/UAS-The-Engine/releases) | private-binary-release | 2 GiB per asset reported; each target ZIP fits; confirm rights and acceptable use | CANDIDATE_NO_FIRMWARE_ASSETS |
| [GitHub Actions](https://github.com/2chances2/UAS-The-Engine/actions/workflows/firmware-cloud-lab.yml) | temporary-compute | Existing manual workflow; verify included minutes and preservation gate; small evidence artifacts only | CONFIGURED_NOT_EXECUTED |
| [Hugging Face](https://huggingface.co/) | research-dataset | Earlier research: 100 GB private allowance; genuine dataset and policy eligibility required | HOLD_POLICY_QUOTA_AUTH |
| [TeraBox](https://www.terabox.com/) | private-binary-storage | Earlier research: 1 TB advertised; separate from existing firmware share source; limits and transfer route unverified | CANDIDATE_NO_AUTH_TRANSFER |
| [MEGA](https://mega.nz/) | private-binary-storage | Earlier research: 20 GB advertised; free quota and transfer quota unverified | CANDIDATE_NO_AUTH_TRANSFER |
| [Google Drive](https://drive.google.com/) | private-binary-storage | Earlier research: 15 GB shared allowance; connector visible but no binary reference or remote import | CONNECTED_NO_TRANSFER |
| [Cloudflare R2](https://developers.cloudflare.com/r2/) | object-storage | Earlier research: 10 GB-month free tier; check billing activation, operations and zero-cost controls | HOLD_COST_AUTH |
| [Backblaze B2](https://www.backblaze.com/cloud-storage) | object-storage | Earlier research: 10 GB free; check operations, egress, billing and quota | HOLD_COST_AUTH |
| [MediaFire](https://www.mediafire.com/) | binary-storage | Earlier research: 10 GB free; privacy and large-file limits not verified | CANDIDATE_NO_AUTH_TRANSFER |
| [Oracle Cloud](https://www.oracle.com/cloud/free/) | persistent-compute | Earlier research: Always Free compute and 200 GB block volume allowance, capacity/eligibility unverified | HOLD_PROVISION_QUOTA |
| [pCloud](https://www.pcloud.com/) | remote-url-import | Prior research: up to 10 GB free; documented remote upload and OAuth MCP; no authenticated route | CANDIDATE_NO_AUTH_TRANSFER |
| [MultCloud](https://www.multcloud.com/) | cloud-transfer | Prior research: free transfer allowance; verify remote-import coverage and monthly cap | CANDIDATE_NO_AUTH_TRANSFER |
| [Dropbox](https://www.dropbox.com/) | private-binary-storage | Installed connector reported; no usable mount or binary transfer adapter verified | CONNECTED_NO_TRANSFER |

## Execution order

1. Preserve five exact stock archives and USB hash receipts.
2. Prefer authenticated private binary storage with adequate confirmed free quota, supported upload and independent readback. Consider GitHub Releases only if rights and platform terms allow; never put these files in regular Git history.
3. Use the existing GitHub Actions cloud lab only after preservation and free allowance are confirmed. Oracle Cloud is a candidate external workstation, not provisioned.
4. Inventory and selectively extract last. Publish only small non-sensitive metadata and legitimately reusable source; no automatic execution or firmware flashing.

Machine-readable [source directory](source-directory.json). Existing [execution contract](execution-loop-2026-12-14.json), [tool registry](../../infrastructure/registries/tool-sectors.json), [physical qualification](../../infrastructure/production-lab-20261214/qualification.json).
