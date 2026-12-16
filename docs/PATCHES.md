# Patches

How our patches are kept, named, applied and checked. One rule: a driver is its pinned upstream plus
an ordered patch series, nothing else.

## Layout

```
drivers/<id>/UPSTREAM            pin of the upstream (repo, ref)
drivers/<id>/patches/series      ordered list, applied to every build of the driver
drivers/<id>/patches/variants/   <variant>.series, applied after `series` for that variant (Turnip)
drivers/<id>/patches/NNNN-topic.patch
drivers/turnip/vendor/<source>/  third-party patches copied with their license (not ours, not in `series`)
```

`series` lines are paths under `patches/`. Blank lines and `#` comments are ignored. A line ends in
`.patch` (applied with `git apply`) or `.py` (a script run inside the source tree, for edits that
a plain diff cannot carry, such as adding GPU ids). Any failure stops the build.

Order of work in a build: pinned upstream, then (Turnip only) the vendored variant patches, then our
`series`, then our `variants/<variant>.series`.

## Names

`NNNN-topic.patch`: four digits, lowercase words joined with dashes, for example
`0001-panvk-t606-kbase-quirk.patch`. Numbers only order patches inside one driver; never reuse one.
A patch that is dropped keeps its file out of the series and gets `Status: dropped`.

## Header

Every patch starts with a header (before the first `diff --git`; for a `.py`, in the first 30 lines):

```
From: Youri
Subject: [PATCH] panvk: short title
Origin: ours | owner/repo@commit | Mesa MR number
License: MIT | GPL-3.0 | the license of the code it touches
Status: draft | upstreamed | dropped

Why it exists, in a few lines. What breaks without it.
---
diff --git ...
```

`Status` is `draft`; set `upstreamed` when the upstream has the change (then remove the patch
at the next pin move), or `dropped` when no longer needed. `scripts/patch_lint.py` checks names,
headers and that every listed file exists. It runs in CI.

## Rules

- Small and single purpose. One behavior per patch.
- Written against the pinned ref. When the pin moves and a patch no longer applies, fix or drop it in
  the same PR as the pin move; the build fails otherwise, which is the point.
- Code from another repo keeps its notice. Only MIT, BSD, Apache-2.0 and GPL-3.0 sources can come in.
- A patch that fixes a bug links the report it came from, by file name under `reports/` when one exists.

## Per driver

| Driver | Series today | Backlog |
|---|---|---|
| panvk | empty | whatever the first report shows missing |
| malisx2 | empty | geometry shader support is the open question for DXVK |
| turnip | 0001-0007 (StevenMXZ, Banners-Turnip, seph1709, huner-c) | A710/A720/A722 ids and UBWC detection from `vendor/banners/patches/710-720` |
| wrapper | built from wrapper-bionic (four candidate forks, first working wins) | none yet |

## Adding one

1. Make the change in a checkout of the pinned upstream and commit it there.
2. `git format-patch -1`, rename to `NNNN-topic.patch`, add the header fields above.
3. Add the file name to `series` (or a variant series).
4. `python3 scripts/patch_lint.py`, then run the driver's `build.sh`.
