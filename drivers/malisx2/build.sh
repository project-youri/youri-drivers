#!/usr/bin/env bash
# Build malisx2 (Mali Vulkan driver for kbase) for Android from the pinned upstream ref.
# Follows the upstream README. NOT RUN YET: expect to fix versions and paths on the first try.
# Needs: Linux, Android NDK r28c (ANDROID_NDK_HOME), meson >= 1.7, ninja, rustc >= 1.85,
# bindgen 0.71.1 or 0.72.1 (not 0.72.0, 0.73.0, 0.73.1), python3 with mako and pyyaml,
# and for geometry/tessellation stages mesa_clc and vtn_bindgen2 on PATH (LLVM 15+ with clang,
# SPIRV-LLVM-Translator, SPIRV-Tools 2024.1+). Network is needed (Mesa checkout, Rust crates).
# Output: out/<asset>.zip and out/BUILD_INFO.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$(cd "$HERE/../.." && pwd)"
WORK="${WORK:-$ROOT/build/malisx2}"
OUT="${OUT:-$ROOT/out}"

# shellcheck disable=SC1091
source <(grep -E '^(repo|ref)=' "$HERE/UPSTREAM")
: "${ANDROID_NDK_HOME:?set ANDROID_NDK_HOME to NDK r28c}"

rm -rf "$WORK"; mkdir -p "$WORK" "$OUT"
git clone --filter=blob:none --quiet "https://github.com/${repo}" "$WORK/src"
git -C "$WORK/src" checkout --quiet "$ref"
FULL_REF="$(git -C "$WORK/src" rev-parse HEAD)"

shopt -s nullglob
for p in "$HERE"/patches/*.patch; do
  echo "apply $(basename "$p")"
  git -C "$WORK/src" apply --index "$p"
done

cd "$WORK/src"
# Mesa sources at the commit meson.build pins (mesa_commit), taken from the author's Mesa fork.
MESA_COMMIT="$(grep -E "mesa_commit" meson.build | head -n1 | sed -E "s/.*'([0-9a-f]{7,40})'.*/\1/")"
[ -n "$MESA_COMMIT" ] || { echo "mesa_commit not found in meson.build" >&2; exit 1; }
git init -q mesa
git -C mesa fetch -q --depth 1 "https://github.com/bmdhacks/armsx2-turnip.git" "$MESA_COMMIT"
git -C mesa checkout -q FETCH_HEAD

# The upstream cross file names a fixed NDK path; point it at ours.
sed "s#~/Android/Sdk/ndk/28.2.13676358#${ANDROID_NDK_HOME}#g" cross/android-aarch64.ini > "$WORK/android-aarch64.ini"
meson setup build-android --cross-file "$WORK/android-aarch64.ini" -Dpoly=enabled
ninja -C build-android

PKG="$WORK/pkg"; mkdir -p "$PKG"
"$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" \
  -o "$PKG/libvulkan_malisx2.so" build-android/src/libvulkan_malisx2.so

STAMP="$(date -u +%Y%m%d)"
cat > "$PKG/meta.json" <<EOF
{
  "schemaVersion": 1,
  "name": "malisx2 ${FULL_REF:0:7}",
  "description": "Mali Vulkan driver (kbase), Youri build",
  "author": "bmdhacks and ARMSX2, Youri build",
  "packageVersion": "1",
  "vendor": "Arm",
  "driverVersion": "${FULL_REF:0:7}",
  "minApi": 29,
  "libraryName": "libvulkan_malisx2.so"
}
EOF
cp LICENSE "$PKG/NOTICE.txt"

ASSET="youri-malisx2-${FULL_REF:0:7}-${STAMP}.zip"
( cd "$PKG" && zip -qr "$OUT/$ASSET" . )
SHA="$(sha256sum "$OUT/$ASSET" | cut -d' ' -f1)"
cat > "$OUT/BUILD_INFO" <<EOF
driver=malisx2
version=${FULL_REF:0:7}-${STAMP}
asset=${ASSET}
sha256=${SHA}
EOF
cat "$OUT/BUILD_INFO"
