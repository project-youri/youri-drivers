#!/usr/bin/env bash
# Unified nightly build: builds every driver (panvk, malisx2, turnip variants, wrapper)
# in one pass and produces fixed-named assets plus a BUILD-REPORT.md describing the run.
#
# Usage:
#   bash build-unified.sh [--ndk-r29 PATH] [--ndk-r28c PATH] [--publish] [--force]
#
# With --publish, the run is skipped when the driver inputs (drivers/, scripts/, this
# script) hash the same as the BUILD-FINGERPRINT of the last nightly release; --force
# builds anyway. Nothing changed since the last nightly means nothing is republished.
#
# Needs: ANDROID_NDK_HOME (or --ndk-r29), gh (for --publish), and the per-driver build
# deps (see drivers/*/build.sh).
# Output: out/youri-<driver>[-<variant>].zip, BUILDINFO-*.json, SHA256SUMS-*, BUILD-REPORT.md
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
OUT="${OUT:-$ROOT/out}"
REPORT="$OUT/BUILD-REPORT.md"
TMP="$REPORT.tmp"
PUBLISH=""
FORCE=""
NDK_R29=""
NDK_R28C=""

while [ $# -gt 0 ]; do
  case "$1" in
    --ndk-r29) NDK_R29="${2:?missing path}"; shift 2 ;;
    --ndk-r28c) NDK_R28C="${2:?missing path}"; shift 2 ;;
    --publish) PUBLISH=1; shift ;;
    --force) FORCE=1; shift ;;
    *) echo "unknown arg: $1" >&2; exit 2 ;;
  esac
done

: "${ANDROID_NDK_HOME:?set ANDROID_NDK_HOME (NDK r29) or pass --ndk-r29}"
[ -n "$NDK_R29" ] || NDK_R29="$ANDROID_NDK_HOME"

mkdir -p "$OUT"

compute_fingerprint() {
  ( cd "$ROOT" && find drivers scripts build-unified.sh -type f \
      -not -path '*/turnip_workdir/*' -not -path '*/build/*' -not -name '*.pyc' \
      | LC_ALL=C sort | xargs sha256sum | sha256sum | cut -d' ' -f1 )
}

NEW_FP="$(compute_fingerprint)"
if [ -n "$PUBLISH" ] && [ -z "$FORCE" ]; then
  OLD_FP="$(gh release download nightly -p BUILD-FINGERPRINT -O - 2>/dev/null || true)"
  if [ -n "$OLD_FP" ] && [ "$OLD_FP" = "$NEW_FP" ]; then
    echo "==> Nothing changed since the last nightly (fingerprint $NEW_FP); nothing to update."
    exit 0
  fi
fi

rm -f "$REPORT" "$TMP"

{
  echo "# Youri Unified Nightly Build Report"
  echo ""
  echo "Date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
  echo "Commit: $(git -C "$ROOT" rev-parse --short HEAD 2>/dev/null || echo unknown)"
  echo ""
  echo "## Summary"
  echo ""
  echo "| Driver | Variant | Asset | Version | SHA256 | Status |"
  echo "|---|---|---|---|---|---|"
} > "$REPORT"

build_driver() {
  local drv="$1" variant="$2" ndk_home="$3" extra_env="${4:-}"
  local tagline info
  tagline="[$drv$( [ -n "$variant" ] && echo " / $variant" || echo "")]"
  echo "==> $tagline building..."
  (
    export ANDROID_NDK_HOME="$ndk_home"
    [ -n "$variant" ] && export VARIANT="$variant"
    [ -n "$extra_env" ] && eval "$extra_env"
    bash "$ROOT/drivers/$drv/build.sh"
  ) || { echo "==> $tagline FAILED" >&2; return 1; }

  if [ "$variant" = "default" ] || [ -z "$variant" ]; then
    info="$OUT/youri-${drv}.build.json"
  else
    info="$OUT/youri-${drv}-${variant}.build.json"
  fi
  if [ -f "$info" ]; then
    python3 - "$info" "$drv" "${variant:-default}" <<'PY' >> "$TMP"
import json, sys
info_path, drv, variant = sys.argv[1:4]
d = json.loads(open(info_path).read())
print(f"| {drv} | {variant} | {d['asset']} | {d['version']} | {d['sha256'][:16]}... | OK |")
PY
  else
    echo "| $drv | ${variant:-default} | - | - | - | BUILD_JSON_MISSING |" >> "$TMP"
  fi
}

# --- PanVK (Mali) -------------------------------------------------------------
build_driver panvk default "$NDK_R29" \
  || echo "| panvk | default | - | - | - | FAILED |" >> "$TMP"

# --- malisx2 (Mali, kbase) needs NDK r28c ------------------------------------
if [ -n "$NDK_R28C" ]; then
  build_driver malisx2 default "$NDK_R28C" \
    || echo "| malisx2 | default | - | - | - | FAILED |" >> "$TMP"
else
  echo "==> [malisx2] skipped (no NDK r28c; pass --ndk-r28c)" >&2
  echo "| malisx2 | default | - | - | - | SKIPPED_NO_NDK_R28C |" >> "$TMP"
fi

# --- Turnip (Adreno) variants -------------------------------------------------
for v in unified a7xx a7xx-oneui a8xx a8xx-patched; do
  build_driver turnip "$v" "$NDK_R29" \
    || echo "| turnip | $v | - | - | - | FAILED |" >> "$TMP"
done

# --- Wrapper ------------------------------------------------------------------
WRAPPER_FORKS="Pipetto-crypto/mesa@ac54448 leegao/bionic-vulkan-wrapper@3abf487 mexicanbr0auth/bionic-vulkan-wrapper-powervr@HEAD amphora-build/wrapper-bionic@b83b056"
wrapper_done=0
for wf in $WRAPPER_FORKS; do
  repo="${wf%@*}"; ref="${wf##*@}"
  echo "==> [wrapper] trying $repo@$ref..."
  export WRAPPER_REPO="$repo" WRAPPER_REF="$ref"
  if build_driver wrapper default "$NDK_R29"; then
    wrapper_done=1; break
  else
    echo "==> [wrapper] $repo@$ref failed, trying next..." >&2
  fi
done
[ "$wrapper_done" -eq 1 ] || echo "| wrapper | default | - | - | - | ALL_FORKS_FAILED |" >> "$TMP"

# --- Collect build infos + checksums ------------------------------------------
python3 "$ROOT/scripts/finish_build.py" collect --out "$OUT"

# --- Append collected rows to report ------------------------------------------
if [ -f "$TMP" ]; then
  cat "$TMP" >> "$REPORT"
  rm -f "$TMP"
fi

# --- Build report: patches applied + pins + assets ----------------------------
{
  echo ""
  echo "## Patches applied per driver"
  echo ""
  for pd in "$ROOT/drivers"/*/patches; do
    drv="$(basename "$(dirname "$pd")")"
    echo "### $drv"
    echo ""
    if [ -f "$pd/series" ]; then
      while IFS= read -r line; do
        line="$(printf '%s' "$line" | sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
        [ -z "$line" ] && continue
        echo "- $line"
      done < "$pd/series"
    else
      echo "(none)"
    fi
    if [ -d "$pd/variants" ]; then
      for vs in "$pd"/variants/*.series; do
        [ -f "$vs" ] || continue
        echo "variant: $(basename "$vs" .series)"
        while IFS= read -r line; do
          line="$(printf '%s' "$line" | sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')"
          [ -z "$line" ] && continue
          echo "  - $line"
        done < "$vs"
      done
    fi
    echo ""
  done

  echo "## Upstream pins"
  echo ""
  for d in "$ROOT/drivers"/*/UPSTREAM; do
    [ -f "$d" ] || continue
    drv="$(basename "$(dirname "$d")")"
    echo "- $drv: $(grep -E '^ref=' "$d" | cut -d= -f2-) ($(grep -E '^repo=' "$d" | cut -d= -f2-))"
  done

  echo ""
  echo "## Assets"
  echo ""
  ls -1 "$OUT"/youri-*.zip 2>/dev/null | while read -r z; do
    echo "- $(basename "$z")"
  done

  echo ""
  echo "## Notes"
  echo ""
  echo "- Fixed asset names (see docs/RELEASES.md). The host downloads by name and verifies sha256."
  echo "- malisx2 requires NDK r28c; pass --ndk-r28c to include it."
  echo "- Wrapper tries Pipetto-crypto/mesa, leegao/bionic-vulkan-wrapper, mexicanbr0auth/bionic-vulkan-wrapper-powervr and amphora-build/wrapper-bionic in order; the first that builds wins."
  echo "- Stable channel is untouched; promotion copies nightly assets unchanged (docs/HOST-INTEGRATION.md)."
} >> "$REPORT"

echo "$NEW_FP" > "$OUT/BUILD-FINGERPRINT"

echo ""
echo "==> Unified build done. Report: $REPORT"
echo "==> Assets in: $OUT"

if [ -n "$PUBLISH" ]; then
  echo "==> Publishing to nightly..."
  gh release view nightly >/dev/null 2>&1 || gh release create nightly --prerelease \
    --title "Nightly builds" --notes "Rolling unified builds. Asset names are fixed."
  gh release upload nightly "$OUT"/youri-*.zip "$OUT"/BUILDINFO-*.json "$OUT"/SHA256SUMS-* "$OUT/BUILD-FINGERPRINT" --clobber
  for info in "$OUT"/BUILDINFO-*.json; do
    [ -f "$info" ] || continue
    python3 "$ROOT/scripts/manifest.py" set-builds --info "$info" --tag nightly
  done
  if [ -z "$(git -C "$ROOT" config user.name || true)" ]; then
    git -C "$ROOT" config user.name "github-actions"
    git -C "$ROOT" config user.email "actions@users.noreply.github.com"
  fi
  git -C "$ROOT" add manifest.json
  git -C "$ROOT" commit -m "unified: nightly build" || true
  git -C "$ROOT" pull --rebase origin main || true
  git -C "$ROOT" push || true
fi
