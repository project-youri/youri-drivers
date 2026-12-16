# PanVK (Mali)

Target: Mali-G57 (itel S665L / Unisoc T606) first, other Valhall parts later.

- `UPSTREAM` pins the upstream repo and commit. Changing the pin is a PR; the weekly sync workflow opens it.
- `patches/` holds our own patches, applied in file-name order on top of the pin.
- `build.sh` clones, patches, builds with the NDK and writes `out/`.

Runtime switches (set per game in the host if needed):
`PANVK_DEBUG=startup`, `PANVK_FORCE_IDVS=1`, `PANVK_NO_MEDIUMP=1`,
`MESA_SHADER_CACHE_DISABLE=true`, `MESA_LOG=file`.

Status: untested on T606. First test goes through the Vulkan test app; its report decides
whether this moves from `untested` to `experimental`.
