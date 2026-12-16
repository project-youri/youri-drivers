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
| bmdhacks/malisx2 | 11f03ca | MIT, read | `drivers/malisx2`, build script not run yet |
| zenithblue-oss/panvk-kbase-android | | mixed, GPL-2.0-only kernel headers | reference only |
| MineGraph-bilibili/panvk-Android | 9e72149 | per file: Mesa terms, see its LICENSING.md | reference only |

## Adreno: turnip

| Repo | Pin | License | Use |
|---|---|---|---|
| StevenMXZ/Adreno-Tools-Drivers | 1d4a3f2 | GPL-3.0, read | copied: build script and patches in `drivers/turnip/vendor/stevenmxz` |
| The412Banner/Banners-Turnip | 9fdd8ff | GPL-3.0, read | copied in part: `vendor/banners` (A710/A720/A722, A825/A850, docs) |
| WinNative-Emu/Drivers | c71f600 | GPL-3.0, read | copied in part: `vendor/winnative` |
| whitebelyash/mesa-unified (branch turnip/gen8) | 9c7e022 | Mesa tree, MIT with per-file SPDX | reference for gen8 work |
| faux123/turnip-faux123-driver | 27953a9 | MIT, read | reference, A8xx fixes |
| huner-c/android10-turnip-compat | 78ee20b | BSD-2-Clause, read | reference, Android 10 compatibility layer |
| Alliance-Sky/turnip-peanuts-native | | MIT, metadata | reference |
| TomerGamerTV/adreno-vulkan-drivers | | MIT, metadata | reference |
| klacson84-crypto/AdrenoToolsDriversAnthony | | GPL-3.0, metadata | reference |
| seph1709/turnip-a6xx-ubwc | 4b0aa2a | Mesa MIT, see its MESA-LICENSE.rst, read | reference, UBWC patches |

## Vulkan wrapper

| Repo | Pin | License | Use |
|---|---|---|---|
| Pipetto-crypto/mesa (branch wrapper-25) | ac54448 | Mesa fork, Mesa MIT per file | first candidate |
| leegao/bionic-vulkan-wrapper (branch wrapper) | 3abf487 | Mesa fork, Mesa MIT per file; its own added files show no header in the samples read | candidate, ask the author to confirm |
| amphora-build/wrapper-bionic | b83b056 | Mesa fork; wrapper_android.c has SPDX MIT; bundled astcenc is Apache-2.0 | candidate |
| mexicanbr0auth/bionic-vulkan-wrapper-powervr | | fork of leegao, not read | not read |

## Loader (host app, not built here)

| Repo | License | Use |
|---|---|---|
| bylaws/libadrenotools | BSD-2-Clause | custom driver loader |
