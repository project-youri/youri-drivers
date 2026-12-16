# malisx2 (Mali, kbase)

Vulkan driver for Arm Mali GPUs from bmdhacks and ARMSX2 (MIT). Lists G57 (architecture v9, Vulkan 1.3).

Known limit: on v7 and v9 (G31, G51, G52, G76, G57, G68, G77, G78) it has no geometry or tessellation
shaders, and an entry point it does not implement logs and fails. DXVK needs geometry shaders, so
this may not run D3D11 through DXVK on a G57. It is here to be measured, not assumed.

`build.sh` follows the upstream README and has not been run. It is not in the CI build matrix yet.
Status stays `reserved` in `manifest.json` until the Vulkan test app has a report for it.
