#!/usr/bin/env bash
# Build Turnip for Android (Bionic) with the vendored build script, then apply our patch series.
# VARIANT: a7xx, a7xx-oneui, a8xx, a8xx-patched or unified (default).
# MESA_COMMIT: pin Mesa to a commit; empty means Mesa main.
# Needs: Linux, git, meson, ninja, flex, bison, glslangValidator, python3 with mako, zip, curl.
# The vendored script downloads NDK r29 and Mesa itself, so the first run needs network.
# Output: out/youri-turnip-<variant>.zip and out/youri-turnip-<variant>.build.json
# (fixed names, see docs/RELEASES.md).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
OUT="${OUT:-$ROOT/out}"
VARIANT="${VARIANT:-unified}"

# shellcheck disable=SC1091
source <(grep -E '^(mesa_commit|mesa_before|ref)=' "$HERE/UPSTREAM")
export MESA_COMMIT="${MESA_COMMIT:-${mesa_commit:-}}"
export VARIANT
# No explicit pin: take the last Mesa main commit before mesa_before, because the vendored patches
# break on newer Mesa main (see docs/PATCHES.md). Only the history since that day is fetched.
if [ -z "$MESA_COMMIT" ] && [ -n "${mesa_before:-}" ]; then
  _t="$(mktemp -d)"
  git -C "$_t" init -q
  git -C "$_t" fetch -q --shallow-since="$(date -u -d "${mesa_before} - 7 days" +%Y-%m-%d)" https://gitlab.freedesktop.org/mesa/mesa.git refs/heads/main
  MESA_COMMIT="$(git -C "$_t" rev-list -1 --before="$mesa_before" FETCH_HEAD)"
  rm -rf "$_t"
  [ -n "$MESA_COMMIT" ] || { echo "no Mesa commit before $mesa_before" >&2; exit 1; }
  echo "Mesa pinned to $MESA_COMMIT (last main commit before $mesa_before)"
  export MESA_COMMIT
fi
# The vendored script calls this after its own variant patches (our patch series, docs/PATCHES.md).
export YOURI_APPLY="$ROOT/scripts/apply_patches.sh"
export YOURI_PATCH_DIR="$HERE/patches"

mkdir -p "$OUT"
( cd "$HERE/vendor/stevenmxz" && bash build_turnip.sh )

ZIP="$(ls -1t "$HERE"/vendor/stevenmxz/turnip_workdir/Turnip_*.zip | head -n1)"
[ -f "$ZIP" ] || { echo "no zip produced" >&2; exit 1; }
MESA_FULL="$(git -C "$HERE/vendor/stevenmxz/turnip_workdir/mesa" rev-parse HEAD)"

python3 "$ROOT/scripts/finish_build.py" finish --driver turnip --variant "$VARIANT" --zip "$ZIP" \
  --upstream "mesa/mesa@${MESA_FULL}" --upstream-version "${MESA_FULL:0:7}" \
  --patch-dir "$HERE/patches" --out "$OUT"
