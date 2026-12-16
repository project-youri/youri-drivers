# Notice

This repo holds scripts, patches and manifests, not driver source. Driver source is fetched from the
upstream named in each `drivers/<id>/UPSTREAM` at build time.

- Mesa (PanVK, Turnip): MIT, with some files under other permissive licenses.
- The PanVK upstream pinned here: its own changes MIT; Android gralloc headers Apache-2.0.
- Turnip community repos (Banners-Turnip, WinNative Drivers, Adreno-Tools-Drivers): GPL-3.0 on their own
  scripts and patches. This repo is GPL-3.0 too, so their files may be taken with their copyright notice kept.
- Mesa fork used for Turnip gen8 work (mesa-unified): MIT for most code, per-file SPDX identifiers decide.
- libadrenotools: BSD-2-Clause.
- Built zips carry the upstream `NOTICE.txt`; keep it in every release.

Our own scripts, patches and manifests: GPL-3.0 (see `LICENSE`). Releases point to this repo and the pinned
upstream as the corresponding source.

See `docs/SOURCES.md` for every upstream and what was read. Check the license of any new upstream before adding it. GPL-2.0-only code cannot be mixed in.
