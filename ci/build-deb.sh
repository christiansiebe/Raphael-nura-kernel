#!/bin/sh
# Assemble Debian kernel .deb (UEFI-Install-Layout) from a built nura kernel.
# Expects env: REL, OUT, SRC, ARCH, CROSS_COMPILE (see workflow)
set -eu
: "${REL:?REL unset}"; : "${OUT:?OUT unset}"; : "${SRC:?SRC unset}"
PKG="linux-image-$REL"
rm -rf pkg
mkdir -p pkg/boot pkg/DEBIAN
echo "== kopiere Boot-Dateien (REL=$REL) =="
cp "$OUT/arch/arm64/boot/Image" "pkg/boot/vmlinuz-$REL"
cp "$OUT/arch/arm64/boot/dts/qcom/sm8150-xiaomi-raphael.dtb" "pkg/boot/dtb-$REL"
cp "$OUT/.config" "pkg/boot/config-$REL"
cp "$OUT/System.map" "pkg/boot/System.map-$REL"
ls -la pkg/boot
echo "== modules_install =="
mkdir -p logs
make -C "$SRC" O="$(pwd)/$OUT" ARCH="$ARCH" CROSS_COMPILE="$CROSS_COMPILE" \
    INSTALL_MOD_PATH="$(pwd)/pkg" modules_install >logs/modinst.log 2>&1 \
    || { echo "MODULES_INSTALL FEHLER (tail):"; tail -40 logs/modinst.log; exit 1; }
echo "== pkg-Struktur =="
find pkg -maxdepth 3 | head -25
SIZE=$(du -sk pkg | awk '{print int($1)}')
cat > "pkg/DEBIAN/control" <<CTL
Package: $PKG
Version: $REL-1
Architecture: arm64
Maintainer: nura-ci <nura@christiansiebe>
Section: kernel
Priority: optional
Installed-Size: $SIZE
Description: Nura mainline kernel $REL for Xiaomi Mi 9T Pro / Redmi K20 Pro (raphael)
CTL
echo "== dpkg-deb =="
dpkg-deb --build --root-owner-group pkg "$PKG.deb"
sha256sum "$PKG.deb"
