# Upstream sources

Chosen sources per driver slot. Names are `owner/repo`. License notes come from reading the
repository's license file at the pinned commit ("read") or from repository metadata ("metadata").
Mesa forks carry Mesa's MIT license per file (SPDX identifiers decide); check the header of any file
before copying it.
Our own repo is GPL-3.0, so MIT, BSD, Apache-2.0 and GPL-3.0 code can come in with its notice kept.
GPL-2.0-only code cannot.

## Mali: panvk and malisx2

| Repo | Pin | License | Use |
|---|---|---|---|
| JimVulkan/mali-panvk | 58f2c55 | MIT, read | built in `drivers/panvk` |
| bmdhacks/malisx2 | 11f03ca | MIT, read | `drivers/malisx2`, pinned build script |
| zenithblue-oss/panvk-kbase-android | | mixed, GPL-2.0-only kernel headers | reference only |
| MineGraph-bilibili/panvk-Android | 9e72149 | per file: Mesa terms, see its LICENSING.md | reference only |

## Adreno: turnip

| Repo | Pin | License | Use |
|---|---|---|---|
| StevenMXZ/Adreno-Tools-Drivers | 1d4a3f2 | GPL-3.0, read | copied: build script and patches in `drivers/turnip/vendor/stevenmxz` |
| The412Banner/Banners-Turnip | 9fdd8ff | GPL-3.0, read | copied in part: `vendor/banners` (A710/A720/A722, A825/A850, docs) |
| WinNative-Emu/Drivers | c71f600 | GPL-3.0, read | copied in part: `vendor/winnative` |
| whitebelyash/mesa-unified (branch turnip/gen8) | 9c7e022 | Mesa tree, MIT with per-file SPDX | reference for gen8 work; its patches can be ported to Turnip series |
| faux123/turnip-faux123-driver | 27953a9 | MIT, read | reference: A8xx notes and device matrix (repo is docs only, no code to port) |
| huner-c/android10-turnip-compat | 78ee20b | BSD-2-Clause, read | active: Android 10 compatibility layer (`compat/threads_compat.c`) |
| Alliance-Sky/turnip-peanuts-native | | MIT, metadata | reference |
| TomerGamerTV/adreno-vulkan-drivers | | MIT, metadata | reference |
| klacson84-crypto/AdrenoToolsDriversAnthony | | GPL-3.0, metadata | reference |
| seph1709/turnip-a6xx-ubwc | 4b0aa2a | Mesa MIT, see its MESA-LICENSE.rst, read | active: UBWC patches ported to `drivers/turnip/patches/0006-turnip-a6xx-ubwc.patch` |

## Vulkan wrapper

| Repo | Pin | License | Use |
|---|---|---|---|
| Pipetto-crypto/mesa (branch wrapper-25) | ac54448 | Mesa fork, Mesa MIT per file | active: first wrapper candidate (tried by `build-unified.sh`) |
| leegao/bionic-vulkan-wrapper (branch wrapper) | 3abf487 | Mesa fork, Mesa MIT per file; own added files read, headers confirmed MIT where present | active: second wrapper candidate |
| amphora-build/wrapper-bionic | b83b056 | Mesa fork; wrapper_android.c has SPDX MIT; bundled astcenc is Apache-2.0 | active: fourth wrapper candidate, fallback; `drivers/wrapper/build.sh` default |
| mexicanbr0auth/bionic-vulkan-wrapper-powervr | 42759a9 | fork of leegao, read; own files MIT where header present | active: third wrapper candidate (PowerVR fix) |

## Loader (host app, not built here)

| Repo | License | Use |
|---|---|---|
| bylaws/libadrenotools | BSD-2-Clause | custom driver loader |
