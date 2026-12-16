# Vulkan wrapper

A thin layer between DXVK/Wine and the real driver. DXVK 1.10.3 does not need it; DXVK 2.x on PanVK may.

Candidates, in the order we would try them:

1. `Pipetto-crypto/mesa`, branch `wrapper-25`: Mesa based, so Mesa's MIT license covers its files.
   No separate license file at the top of the tree; the Orion app notice calls it MIT.
2. `leegao/bionic-vulkan-wrapper`, branch `wrapper`: the most used one for Mali, Adreno and Xclipse.
   No license file in the tree, so we must not copy or redistribute a build until the author says so.
3. `amphora-build/wrapper-bionic`: standalone, no license file.
4. `mexicanbr0auth/bionic-vulkan-wrapper-powervr`: fork of 2 with a PowerVR fix, no license file.

Nothing is built here yet. The first step is to ask the authors of 2 to 4 for a license, and to open the
Mesa tree of 1 and confirm its wrapper files carry SPDX headers.
