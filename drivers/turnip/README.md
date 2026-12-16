# Turnip (Adreno), reserved

No build yet. Plan:

1. One upstream Mesa pin plus a patch stack in `patches/` (newer GPU generations, chip IDs, gralloc fixes).
2. Aim for a single unified package covering A6xx to A8xx. If one cannot work, split per generation
   and let the manifest list each build with its `gpu_families`.
3. Same layout as `drivers/panvk`: `UPSTREAM`, `patches/`, `build.sh`.

When the first build exists, set the driver in `manifest.json` from `reserved` to `untested`
(`scripts/manifest.py set-build` does it automatically).
