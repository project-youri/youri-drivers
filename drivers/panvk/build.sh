#!/usr/bin/env bash
# Build PanVK for Android (Bionic) from the pinned upstream ref.
# Needs: Linux, Android NDK r29 (ANDROID_NDK_HOME), gh or git, and the upstream
# build deps (Meson, Ninja, Python mako/packaging/pyyaml, glslang, LLVM 21 + libclc
# + SPIRV-LLVM-Translator). First configure needs network (Meson subprojects).
# Output: out/youri-panvk.zip and out/youri-panvk.build.json (fixed names, see docs/RELEASES.md).
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
WORK="${WORK:-$ROOT/build/panvk}"
OUT="${OUT:-$ROOT/out}"

# shellcheck disable=SC1091
source <(grep -E '^(repo|ref)=' "$HERE/UPSTREAM")

: "${ANDROID_NDK_HOME:?set ANDROID_NDK_HOME to NDK r29}"

rm -rf "$WORK"
mkdir -p "$WORK" "$OUT"
if command -v gh >/dev/null 2>&1; then
  gh repo clone "$repo" "$WORK/src" -- --filter=blob:none --quiet
else
  git clone --filter=blob:none --quiet "git@github.com:${repo}.git" "$WORK/src"
fi
git -C "$WORK/src" checkout --quiet "$ref"
FULL_REF="$(git -C "$WORK/src" rev-parse HEAD)"

# Our patch series on top of the pinned upstream (see docs/PATCHES.md).
bash "$ROOT/scripts/apply_patches.sh" "$WORK/src" "$HERE/patches"

( cd "$WORK/src" && ./build.sh )

ZIP="$(ls -1t "$WORK"/src/dist/*.zip | head -n1)"
[ -f "$ZIP" ] || { echo "upstream produced no zip" >&2; exit 1; }

python3 "$ROOT/scripts/finish_build.py" finish --driver panvk --zip "$ZIP" \
  --upstream "${repo}@${FULL_REF}" --upstream-version "${FULL_REF:0:7}" \
  --patch-dir "$HERE/patches" --out "$OUT"
