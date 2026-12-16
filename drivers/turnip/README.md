# Turnip (Adreno)

Built from Mesa with a patch stack. Everything under `vendor/` is copied from GPL-3.0 community repos
with its license and credits kept. Each folder has a `SOURCE` file with the repo and commit it came from.

| Folder | From | Wired into `build.sh` |
|---|---|---|
| `vendor/stevenmxz` | StevenMXZ/Adreno-Tools-Drivers | yes: build script and patches for A6xx, A7xx, A8xx and the `unified` variant |
| `vendor/banners` | The412Banner/Banners-Turnip | no: A710/A720/A722 patches, A825/A850 entries, game fixes, docs |
| `vendor/winnative` | WinNative-Emu/Drivers | no: patch verification, a few apply scripts |

Variants: `a7xx`, `a7xx-oneui`, `a8xx`, `a8xx-patched`, `unified` (default).

```
VARIANT=unified bash drivers/turnip/build.sh
```

`vendor/banners` holds A710/A720/A722 patches, A825/A850 entries and game fixes; they are copied with
their license and credits but are not wired into `build.sh` yet.

Extra Adreno sources that are listed but not copied are in `docs/SOURCES.md`.

Mesa is not taken from main as it is today: `UPSTREAM` has `mesa_before`, the time the pinned upstream ref was committed, and `build.sh` uses the last Mesa main commit before it.
