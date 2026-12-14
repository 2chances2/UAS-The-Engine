# DEV121 platform and upgrade qualification gates

## API matrix
| Android | API | Status |
|---|---|---|
| 9 | 28 | Research |
| 10 | 29 | Research |
| 11 | 30 | Physical reference |
| 12 / 12L | 31 / 32 | Research |
| 13 | 33 | Research |
| 14 | 34 | Offline candidate only |
| 15 | 35 | Research |
| 16 | 36 | Offline candidate only |

Android TV is Android with TV interfaces; Google TV builds on Android TV OS with Google experience and services. Fire OS devices require separate Amazon API/service/ABI checks; Amazon also lists Vega OS devices with no Android API level. Samsung Tizen, LG webOS, Roku and VIDAA are separate non-Android tracks. NVIDIA SHIELD TV official specs list Android 11, not UAS runtime support.

Reference: TCL 75Q750G, G05/C05, MT9615/mt5889, stock V305; historical exact suffix .000880 remains unconfirmed in current live sample. Exact signed factory image not acquired. Android 14/16 generic image research from DEV120 remains HOLD. No flash or boot-mode transition.

Upgrade gate sequence: exact device board, physical panel/project and region → authentic OEM package or verified approved candidate → hashes/signatures → userspace ABI, VNDK/VINTF and vendor HAL → supported AVB acceptance → independent documented recovery → physical native feature regression → explicit deployment approval. A service or feature declaration is not proof of operation. No generic firmware reuse.

Sources: https://developer.android.com/training/tv ; https://developer.android.com/topic/generic-system-image ; https://source.android.com/docs/core/ota/dynamic-system-updates ; https://source.android.com/docs/core/architecture/vintf ; https://developer.amazon.com/docs/device-specs/identify-fire-tv-devices ; https://developer.amazon.com/docs/fire-tv/differences-from-android-tv-development ; https://www.nvidia.com/en-us/shield/shield-tv/ ; https://www.mediatek.com/products/smart-home/pentonic-smart-tvs .
