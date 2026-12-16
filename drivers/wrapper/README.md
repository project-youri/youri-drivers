# Vulkan wrapper

A thin layer between DXVK/Wine and the real driver. DXVK 1.10.3 does not need it; DXVK 2.x on PanVK may.

Candidates, in the order `build-unified.sh` tries them. All are Mesa forks, so Mesa's MIT license
covers the Mesa files; each wrapper's own files carry their own notices.

1. `Pipetto-crypto/mesa`, branch `wrapper-25`: Mesa fork, MIT per file.
2. `leegao/bionic-vulkan-wrapper`, branch `wrapper`: Mesa fork, MIT per file; own added files read, MIT where a header is present.
3. `mexicanbr0auth/bionic-vulkan-wrapper-powervr`: fork of 2 with a PowerVR fix, own files MIT where a header is present.
4. `amphora-build/wrapper-bionic`: standalone, `wrapper_android.c` carries SPDX MIT, the bundled astcenc
   is Apache-2.0.

`build-unified.sh` tries the four in order, setting `WRAPPER_REPO` / `WRAPPER_REF`; the first one whose
`build.sh` run succeeds wins. `build.sh` itself builds one candidate (default
`amphora-build/wrapper-bionic@b83b056`): meson with `-Dvulkan-drivers=wrapper` and an NDK cross file
(Bionic shims from `shims.zip` when the fork ships it), `ninja src/vulkan/wrapper/libvulkan_wrapper.so`,
strip, package `out/youri-wrapper.zip` + `out/youri-wrapper.build.json`.
