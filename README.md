# youri-drivers

External GPU drivers for Project Youri, built for Android (Bionic) with the NDK.

| Driver | GPU | State |
|---|---|---|
| `panvk` | Mali (G57 first) | builds from a pinned upstream |
| `malisx2` | Mali | build script written |
| `turnip` | Adreno | vendored build + community patches ported |
| `wrapper` | any | four candidate forks, first working one wins |

## Layout

```
manifest.json          what the host reads
build-unified.sh       one-pass build of every driver + wrapper
drivers/<id>/          UPSTREAM pin, patches/, build.sh
scripts/               manifest tool, pin sync, finish/build/report
docs/                  host integration, patches, releases
.github/workflows/     sync, build, promote, build-unified
```

## Unified nightly build

`bash build-unified.sh` builds every driver (panvk, malisx2 with NDK r28c, turnip variants, wrapper)
in one pass, writes fixed-named assets to `out/`, runs `finish_build.py collect`, and emits
`out/BUILD-REPORT.md` listing versions, upstream pins, patches applied per driver, and the sha256 of
each asset. Pass `--publish` to upload to the rolling `nightly` release and record builds in
`manifest.json` (used by the `build-unified` workflow).

Local build: set `ANDROID_NDK_HOME` (NDK r29) and run `bash build-unified.sh`. For malisx2 also pass
`--ndk-r28c /path/to/ndk-r28c`. Manifest check: `python3 scripts/manifest.py validate`.

## Patches (ported from external upstreams)

Patch series are kept per `docs/PATCHES.md`. Turnip's series now carries community patches ported from
the upstreams in `drivers/turnip/vendor/` (GPL-3.0 / MIT, notices kept):

- `0001-turnip-android-ubwc-swapchain.py` — StevenMXZ/Adreno-Tools-Drivers (UBWC swapchain buffers)
- `0002-turnip-android-aimapper-gralloc.py` — StevenMXZ/Adreno-Tools-Drivers (AIMapper gralloc backend)
- `0003-turnip-android-gralloc-flushall.py` — StevenMXZ/Adreno-Tools-Drivers (bypass legacy gmsm check)
- `0004-turnip-kgsl-ubwc.patch` — The412Banner/Banners-Turnip (KGSL UBWC 5/6)
- `0005-turnip-kgsl-26.patch` — The412Banner/Banners-Turnip (KGSL 26 UBWC detection)
- `0006-turnip-a6xx-ubwc.patch` — seph1709/turnip-a6xx-ubwc (a6xx UBWC opt-in, Mesa MIT)
- `0007-turnip-android10-threads-compat.py` — huner-c/android10-turnip-compat (Android 10 threads fallback, BSD-2-Clause)

All are `Status: draft` per `docs/PATCHES.md`.

## Channels

- `nightly`: weekly (Mondays) and every change on `main`; skipped when the driver inputs match the last nightly (fingerprint).
- `stable`: copied from nightly by the promote flow.

## Flow

1. Weekly (or manual): `build-unified` runs `build-unified.sh`, publishes nightly assets and records them in the manifest.
2. `promote` copies the nightly assets unchanged into a stable release tagged `stable-<driver>-YYYYMMDD`.

Patch rules: `docs/PATCHES.md`. Release names: `docs/RELEASES.md`.

License: GPL-3.0. See `NOTICE.md` for upstream licenses.
