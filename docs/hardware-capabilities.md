# Hardware-first capability matrix

Sorted by physical dependencies and exact-device qualification. Observed, declared, fixture, documented and qualified are different states. None of these rows proves universal or stable support.

## Hardware and electrical identity

| Capability | Status | Evidence | Remaining gate |
|---|---|---|---|
| CPU / architecture | SCOPED_OBSERVED | MT9615 / mt5889, four cores historically observed | Exact silicon, ABI and workload testing |
| Motherboard / PCB | PARTIAL | C05 reported; alternative PCB assemblies cataloged | Exact PCB assembly, panel and project evidence |
| Panel and calibration | HOLD | Exact panel unknown | Model-specific panel identification and preservation |
| GPU and graphics driver | SCOPED_OBSERVED | Mali-G52, GLES 3.2, reported r25p1 | Native workload and driver regression |
| Vulkan rendering | DECLARED_ONLY | Feature reported | Authorized workload and driver validation |
| RAM / swap / storage | SCOPED_OBSERVED | Historical memory and data-volume observations | Sustained workload and physical storage identity |
| Thermal / performance | SCOPED_OBSERVED | Historical short sample and native counters | Repeat only under new documented workload |
| Power / resource efficiency | PARTIAL | Resource meter fixture-tested; actual energy unknown | Measured resource baseline; no invented savings |

## Display, media and audio

| Capability | Status | Evidence | Remaining gate |
|---|---|---|---|
| 1080p 60Hz Android UI | SCOPED_OBSERVED | Historical stock UI composition | Cold boot and full navigation regression |
| Native 4K media pipeline | PARTIAL | Preserve separate native playback path | Actual 4K playback and native pipeline validation |
| Native 4K UI composition | HOLD | No verified 4K UI | Vendor compositor, GPU, memory and timing qualification |
| HDR / Dolby Vision | DECLARED_ONLY | HDR capabilities declared | Licensed playback, panel and HDMI regression |
| Hardware video/audio codecs | PARTIAL | Native MediaCodec/HAL presence | Per-codec playback and A/V synchronization |
| DRM / protected streaming | HOLD | Must preserve original vendor security | Authorized streaming and certification regression |
| HDMI ARC/eARC | DECLARED_ONLY | Reported audio capabilities | External receiver/soundbar tests |
| HDMI CEC / input switching | PARTIAL | Native interface evidence | Physical peripheral and input regression |
| VRR / gaming / dimming | RESEARCH_ONLY | Historical community reports | Exact model, console, firmware and display test |
| Tuner / region-specific TV functions | PARTIAL | Preserve native tuner/TIF | Exact region and authorized signal testing |

## Connectivity and peripherals

| Capability | Status | Evidence | Remaining gate |
|---|---|---|---|
| Authorized local ADB | SCOPED_OBSERVED | Historical authorized shell continuity | Current device connection and exact scope |
| Shizuku continuity | SCOPED_OBSERVED | Previously restored and observed | Cold-boot and native service regression |
| USB host / removable storage | SCOPED_OBSERVED | Historical writable USB and resumed copy | Completed independent hash receipt |
| USB peripheral / independent recovery | HOLD | No verified independent transport | Documented OEM interface, external rig |
| Wi-Fi / local network | PARTIAL | Historical local connectivity | Authorized isolated network regression |
| Bluetooth / remote keys | PARTIAL | Key mapping inventoried | Physical remote, pairing and input validation |
| Android TV remote service | PARTIAL | Local service reachability only | Native pairing and authenticated remote session |
| Google Cast / AirPlay / DLNA | PARTIAL | Service/package observations | Authorized peer streaming and media regression |
| SSH / SFTP and external host | RESEARCH_ONLY | Contract documented, not enabled | Approved host, peer verification and isolated scope |

## Android and user experience

| Capability | Status | Evidence | Remaining gate |
|---|---|---|---|
| Android 11 / API 30 | SCOPED_OBSERVED | Reference stock OS | Full physical regression |
| Launcher / D-pad experience | SCOPED_OBSERVED | Koolest scoped hot resume | Cold boot and native HOME/input regression |
| Accessibility / remote navigation | PARTIAL | Preservation requirement | Screen-reader and navigation acceptance |
| App-local dual-pane / overlay | RESEARCH_ONLY | Public API candidate | Manifest, ABI, memory and actual UI testing |
| Native TV picture-in-picture | HOLD | Documented TV API34 path; reference API30 | SDK and feature flag plus physical playback |
| System split-screen | HOLD | OEM feature unqualified | Platform feature, privileged boundary and regression |
| APK compatibility | FIXTURE_PASS | 11 deterministic compatibility cases | Actual manifest, publisher, ABI and runtime testing |
| Android version / framework modernization | HOLD | No qualified exact image | Board, OEM compatibility, native HAL, signed image, recovery |

## Firmware, security and recovery

| Capability | Status | Evidence | Remaining gate |
|---|---|---|---|
| Firmware catalog | SCOPED_OBSERVED | 13 metadata records; 3 independent archive hash receipts | Exact OEM authenticity and variant compatibility |
| Resumable acquisition / USB copy | SCOPED_OBSERVED | Prior interrupted worker resumed; USB prefix verified | Full USB and cloud backup receipts |
| Archive inspection / selective extraction | FIXTURE_PASS | 15 synthetic ZIP tests | Preservation gate and actual archive inventory |
| Kernel source / native dependency mapping | PARTIAL | Historical Linux 4.19.116+ | Exact build, license, driver dependency and ABI match |
| OEM stock update | DOCUMENTED | Model-specific manufacturer procedure | Authentic exact-board image and independent recovery |
| Supported rollback / downgrade | HOLD | Community leads only | Manufacturer authorization and rollback compatibility |
| Manufacturer-supported unlock eligibility | HOLD | Historical locked state | OEM documented eligibility and owner approval |
| Independent recovery rig | HOLD | No qualified external recovery path | Exact board/panel, trained operator and documented transport |
| Security patch and vulnerability intelligence | PARTIAL | Historical March 2025 patch label | Per-version patch applicability and coordinated disclosure |

[Machine-readable capability matrix](../devices/capabilities.json).
