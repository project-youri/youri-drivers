# Vulkan wrapper

A thin layer between DXVK/Wine and the real driver. DXVK 1.10.3 does not need it; DXVK 2.x on PanVK may.

Candidates, in the order we would try them. All are Mesa forks, so Mesa's MIT license covers the Mesa
files; the headers of the wrapper's own files decide the rest.

1. `Pipetto-crypto/mesa`, branch `wrapper-25`: no license file of its own beyond Mesa's.
2. `leegao/bionic-vulkan-wrapper`, branch `wrapper`: the most used one for Mali, Adreno and Xclipse.
   Its own added files (such as the artifacts and graphics env hooks) showed no license header in the
   samples read; ask the author to confirm before copying.
3. `amphora-build/wrapper-bionic`: standalone, `wrapper_android.c` carries SPDX MIT, the bundled astcenc
   is Apache-2.0.
4. `mexicanbr0auth/bionic-vulkan-wrapper-powervr`: fork of 2 with a PowerVR fix, not read.

Nothing is built here yet. The first step is to open the wrapper files of 1 and 3 and confirm their headers.
