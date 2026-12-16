# Upstream sources

Chosen sources per driver slot. Names are `owner/repo`. "verified" means the license file or the
repository metadata was read; "unread" means it still has to be checked before any file is taken.
Our own repo is GPL-3.0, so MIT, BSD, Apache-2.0 and GPL-3.0 code can come in with its notice kept.
GPL-2.0-only code cannot.

## Mali: panvk

| Repo | License | Role |
|---|---|---|
| JimVulkan/mali-panvk | MIT (verified) | main source, pinned in `drivers/panvk/UPSTREAM` |
| bmdhacks/malisx2 | MIT (verified) | second driver, decide after the Vulkan test on G57; v9 has no geometry or tessellation |
| zenithblue-oss/panvk-kbase-android | mixed, has GPL-2.0-only headers | patches and profiles only |
| MineGraph-bilibili/panvk-Android (fork) | unread | patches only, reports of crashes on some devices |

## Adreno: turnip

| Repo | License | Role |
|---|---|---|
| whitebelyash/mesa-unified (branch turnip/gen8) | MIT, per-file SPDX (verified) | Mesa tree with gen8 support |
| The412Banner/Banners-Turnip | GPL-3.0 (verified) | daily builds, build scripts |
| StevenMXZ/Adreno-Tools-Drivers | GPL-3.0 (verified) | unified build, gen8 patches |
| WinNative-Emu/Drivers | GPL-3.0 (verified) | patch checks, maintenance notes |
| Alliance-Sky/turnip-peanuts-native | MIT (metadata) | A6xx to A8xx builds, KGSL power patches |
| TomerGamerTV/adreno-vulkan-drivers | MIT (metadata) | small build script |
| klacson84-crypto/AdrenoToolsDriversAnthony | GPL-3.0 (metadata) | build script, new |
| faux123/turnip-faux123-driver | not stated | Adreno 8xx fixes, read before taking anything |
| seph1709/turnip-a6xx-ubwc | not stated | UBWC on A6xx and A7xx |
| huner-c/android10-turnip-compat | not stated | Android 10 compatibility layer |

## Vulkan wrapper

| Repo | License | Role |
|---|---|---|
| leegao/bionic-vulkan-wrapper | unread | Winlator Bionic wrapper for Mali, old Adreno and Xclipse |
| Pipetto-crypto/mesa (branch wrapper-25) | unread | Mesa based wrapper |
| amphora-build/wrapper-bionic | unread | standalone Bionic wrapper |
| mexicanbr0auth/bionic-vulkan-wrapper-powervr | unread | fork with a PowerVR fix |

## Loader (host app, not built here)

| Repo | License | Role |
|---|---|---|
| bylaws/libadrenotools | BSD-2-Clause | custom driver loader |
