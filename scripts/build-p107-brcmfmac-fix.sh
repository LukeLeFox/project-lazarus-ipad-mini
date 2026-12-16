#!/usr/bin/env bash
# Build brcmfmac.ko with patches/linux/0001-brcmfmac-* for the P107 RAM image.
# Needs the kernel already built by sources/orchard/kernel/build (same tree,
# same output directory) and its toolchain container.
# Output: build/p107-wifi-fix/brcmfmac.ko
set -euo pipefail
cd "$(dirname "$0")/.."
tree=sources/linux-armv7
patch=$PWD/patches/linux/0001-brcmfmac-turn-off-firmware-supplicant-when-the-host-does-4-way-handshake.patch
if git -C "$tree" apply --reverse --check "$patch" 2>/dev/null; then
    echo "Patch già applicata"
else
    git -C "$tree" apply "$patch"
fi
podman run --rm -v "$PWD/$tree:/src:Z" -w /src localhost/orchard-hardware-kernel-toolchain:bookworm \
    make O=.orchard-out/apple-armv7/output LLVM=-19 ARCH=arm -j"$(nproc)" \
    LOCALVERSION=-orchard-apple-armv7 KBUILD_MODPOST_WARN=1 \
    drivers/net/wireless/broadcom/brcm80211/brcmfmac/brcmfmac.ko
ko=$tree/.orchard-out/apple-armv7/output/drivers/net/wireless/broadcom/brcm80211/brcmfmac/brcmfmac.ko
vm=$(modinfo -F vermagic "$ko")
[[ $vm == 6.12.0-orchard-apple-armv7\ * ]] || { echo "vermagic inattesa: $vm" >&2; exit 1; }
mkdir -p build/p107-wifi-fix
cp "$ko" build/p107-wifi-fix/brcmfmac.ko
sha256sum build/p107-wifi-fix/brcmfmac.ko
