#!/usr/bin/env bash
# Install the LLVM 21 toolchain, libclc and SPIRV-LLVM-Translator 21 on an Ubuntu 24.04 runner.
# LLVM 21 comes from the LLVM apt repo; the translator is not packaged for it, so it is built from
# the release branch for LLVM 21 and installed under /usr/local. Needs sudo and network.
set -euo pipefail

sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://apt.llvm.org/llvm-snapshot.gpg.key | sudo tee /etc/apt/keyrings/apt.llvm.org.asc >/dev/null
echo "deb [signed-by=/etc/apt/keyrings/apt.llvm.org.asc] http://apt.llvm.org/noble/ llvm-toolchain-noble-21 main" \
  | sudo tee /etc/apt/sources.list.d/llvm21.list
sudo apt-get update
sudo apt-get install -y ninja-build cmake python3-pip glslang-tools zip pkg-config spirv-tools bison flex \
  llvm-21-dev clang-21 libclang-21-dev libclc-21-dev
pip install --break-system-packages "meson>=1.4" mako packaging pyyaml

T="$(mktemp -d)"
git clone --depth 1 -b llvm_release_210 https://github.com/KhronosGroup/SPIRV-LLVM-Translator "$T/tr"
git clone --depth 1 https://github.com/KhronosGroup/SPIRV-Headers "$T/hdr"
cmake -S "$T/tr" -B "$T/build" -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local \
  -DLLVM_DIR=/usr/lib/llvm-21/lib/cmake/llvm -DLLVM_EXTERNAL_SPIRV_HEADERS_SOURCE_DIR="$T/hdr" \
  -DLLVM_SPIRV_INCLUDE_TESTS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON
sudo ninja -C "$T/build" install
sudo ldconfig
pkg-config --modversion LLVMSPIRVLib

# malisx2 builds Rust code for Android: the target's std and bindgen 0.71.1 (0.72.0, 0.73.x are broken for it).
rustup target add aarch64-linux-android
cargo install bindgen-cli --version 0.71.1 --locked
