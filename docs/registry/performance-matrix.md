# DEV122 reference performance and driver matrix

| Layer | Observed | Qualification boundary |
|---|---|---|
| SoC | MT9615 / mt5889, four cores at 1.3GHz | Reference only |
| CPU load | 57/812 sampled non-idle ticks = 7.02%; load 53.34; 65 D-state threads | Short interval, not sustained |
| Thermal | CPU 64°C, GPU 63°C, HAL status 0 | Reported snapshot |
| RAM | 2,788,640 KiB total; 1,250,052 KiB available | PSI denied |
| Swap | 917,500 KiB total; 181,504 KiB used | No changes |
| Data volume | 22,891,696 KiB total; 17,357,016 available | Exact physical capacity/type unverified |
| GPU | Mali-G52 GLES3.2, r25p1; Vulkan feature declared | Vulkan workloads untested |
| HAL | audio6, allocator4, composer2.1–2.4, C2/OMX, CEC/TIF | Dependency graph incomplete |
| UI | 1920x1080 60Hz; 50Hz declared | 4K media separate |
| HDR | Declared types 1–4 | Playback not proven |
| HDMI audio | HDMI4 ARC; eARC support, ARC status | External soundbar test pending |
| Perfetto | 3s trace, 1,330,969 B, SHA256 23dfc9c0684b7f5279c3c40aae6cae91818ebc93338c6697d930eed31e3b9d98 | Raw private trace; not uploaded |
| Simpleperf | Native software and hardware counters measured | Own short workload only |
| Koolest | HOT TotalTime 85ms ×3, WaitTime 90/503/33ms | Not cold launch |
| Other models | 548 source IDs from DEV121 | No physical acceptance |

Architecture: native adapters use exact fingerprint, read-only commands and consent boundaries. UI companion is separate from default HOME. Registry adapters are on-demand, no automatic install or third-party source execution. Store candidate requires upstream license, pinned release, SHA256, independent signing identity, API/ABI and permission review, explicit approval and rollback. MCP and remote adapters remain independently qualified; no new MCP runtime deployed in this wave.

Sources: https://developer.android.com/tools/perfetto ; https://developer.android.com/training/tv/get-started/multitasking ; https://developer.android.com/reference/android/view/Display.HdrCapabilities ; https://github.com/KoolestTVLauncher/Koolest-TV-Launcher ; https://gitlab.com/flauncher/flauncher ; https://github.com/spocky/miproja1 ; https://github.com/wingedpanther/openshelf .
