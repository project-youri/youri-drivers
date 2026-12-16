# youri-drivers

External GPU drivers for Project Youri, built for Android (Bionic) with the NDK.

| Driver | GPU | State |
|---|---|---|
| `panvk` | Mali (G57 first) | builds from a pinned upstream, untested on device |
| `malisx2` | Mali | build script written, not run |
| `turnip` | Adreno | vendored build and patches, not run |
| `wrapper` | any | candidates listed, no build |

## Layout

```
manifest.json          what the host reads
drivers/<id>/          UPSTREAM pin, patches/, build.sh
scripts/               manifest tool, pin sync
docs/                  host integration, patches, releases
.github/workflows/     sync, build, promote
```

## Channels

- `nightly`: every green build on `main`. Proves it compiles, not that it runs.
- `stable`: manual promotion after an on-device report.

## Flow

1. Weekly: `sync` moves a driver's `UPSTREAM` pin and opens a PR.
2. `build` runs on the PR. On merge to `main` it publishes a nightly release and records it in the manifest.
3. A person tests the nightly on device. If good, run `promote` with the report.

Local build: set `ANDROID_NDK_HOME` and run `bash drivers/panvk/build.sh`.
Manifest check: `python3 scripts/manifest.py validate`.

Patch rules: `docs/PATCHES.md`. Release names: `docs/RELEASES.md`.

License: GPL-3.0. See `NOTICE.md` for upstream licenses.
