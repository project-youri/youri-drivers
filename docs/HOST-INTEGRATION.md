# Host integration

How the host app consumes this repo.

## Manifest

The host downloads `manifest.json` from the default branch. Each driver has two channels:

- `nightly`: built automatically.
- `stable`: promoted by hand from nightly.

The host uses `stable` by default and offers `nightly` as an opt-in switch.

## Choosing a driver

1. Read the GPU vendor and family (Vulkan device properties).
2. Pick the first driver whose `gpu_vendor` and `gpu_families` match and whose status is not `reserved`.
3. A manual choice in the control panel always wins.
4. On any failure (download, sha256 mismatch, `vkCreateDevice` error) fall back to the system driver.

## Installing

- Pick the build for the GPU from `channels.<channel>.builds` (variant name, `default` for single-variant drivers).
- Download its `asset` from release `tag` (names are fixed, see `docs/RELEASES.md`), verify `sha256`.
- Unpack to the app's private driver folder. The zip holds `meta.json` and the `library`.
- Load it through the adrenotools-style custom driver loader (hook the Vulkan loader namespace to the unpacked
  folder, then dlopen `library`).
- Apply `env` from the manifest entry to the Wine process, then any per-game env on top.

## Wrapper

If a driver needs the wrapper (DXVK 2.x), the manifest entry will say so in a `requires` field and the host
installs both. Not needed for DXVK 1.10.3.

## Reports

Keep driver reports under `reports/` when they exist; pass the report file to the promote flow.
