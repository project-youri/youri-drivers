#!/usr/bin/env bash
# Build Turnip for Android (Bionic) with the vendored build script and patch set.
# VARIANT: a7xx, a7xx-oneui, a8xx, a8xx-patched or unified (default).
# MESA_COMMIT: pin Mesa to a commit; empty means Mesa main.
# Needs: Linux, git, meson, ninja, flex, bison, glslangValidator, python3 with mako, zip, curl.
# The vendored script downloads NDK r29 and Mesa itself, so the first run needs network.
# Output: out/<asset>.zip and out/BUILD_INFO.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
OUT="${OUT:-$ROOT/out}"
VARIANT="${VARIANT:-unified}"

# shellcheck disable=SC1091
source <(grep -E '^mesa_commit=' "$HERE/UPSTREAM")
export MESA_COMMIT="${MESA_COMMIT:-${mesa_commit:-}}"
export VARIANT

mkdir -p "$OUT"
( cd "$HERE/vendor/stevenmxz" && bash build_turnip.sh )

ZIP="$(ls -1t "$HERE"/vendor/stevenmxz/turnip_workdir/Turnip_*.zip | head -n1)"
[ -f "$ZIP" ] || { echo "no zip produced" >&2; exit 1; }

STAMP="$(date -u +%Y%m%d)"
MESA_SHORT="$(git -C "$HERE/vendor/stevenmxz/turnip_workdir/mesa" rev-parse --short HEAD)"
ASSET="youri-turnip-${VARIANT}-${MESA_SHORT}-${STAMP}.zip"
cp "$ZIP" "$OUT/$ASSET"
SHA="$(sha256sum "$OUT/$ASSET" | cut -d' ' -f1)"

cat > "$OUT/BUILD_INFO" <<EOF
driver=turnip
version=${VARIANT}-${MESA_SHORT}-${STAMP}
asset=${ASSET}
sha256=${SHA}
EOF
cat "$OUT/BUILD_INFO"
