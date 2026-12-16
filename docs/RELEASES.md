# Releases and fixed names

A release always carries the same asset names, whatever the version. The host downloads by name and
checks the hash; it never has to guess a date or a commit in a file name.

## Asset names

| Driver | Asset |
|---|---|
| panvk | `youri-panvk.zip` |
| malisx2 | `youri-malisx2.zip` |
| turnip | `youri-turnip-a7xx.zip`, `youri-turnip-a7xx-oneui.zip`, `youri-turnip-a8xx.zip`, `youri-turnip-a8xx-patched.zip`, `youri-turnip-unified.zip` |
| wrapper | `youri-wrapper.zip` |

Next to them, per driver: `BUILDINFO-<driver>.json` (version, upstream pin, applied patches with
hashes, run id) and `SHA256SUMS-<driver>`. The asset pattern is `youri-<driver>[-<variant>].zip`; the
manifest check rejects any other name. A new Turnip variant means a new name, added here first.

## Tags

| Channel | Tag | How |
|---|---|---|
| nightly | `nightly` (one rolling prerelease) | each green build on `main` replaces the assets of its driver |
| stable | `stable-<driver>-YYYYMMDD` | `promote` copies the nightly assets unchanged, after an on-device report |

A stable release is never rebuilt; it is a copy of a nightly that was tested, so the hash stays the same.

## Version string

`<upstream short ref>+p<patch revision>`, for example `58f2c55+p3c1d9a07`. The patch revision is a hash
over the applied patch names and contents (`p0` when none). It is written to `meta.json` inside the
zip (`packageVersion`), to `BUILDINFO-<driver>.json` and to `manifest.json`. A changed patch or a
moved pin always changes it.

## manifest.json

```
"channels": {
  "nightly": { "tag": "nightly", "builds": { "default": { "version", "asset", "sha256" } } },
  "stable":  { "tag": "stable-panvk-20261216", "builds": { ... } }
}
```

Single-variant drivers use the variant name `default`. The host reads the channel it is set to,
picks the variant for its GPU, downloads `asset` from release `tag` and verifies `sha256`.

## Zip contents

`meta.json` (name `Youri <driver> <variant>`, our version, author line crediting the upstream),
the driver library named in the manifest, and the upstream notice file when it has one.
