#!/bin/bash
#
# Download PenguinOS and build it for redwood with the 6.18 kernel (no keys).
#
# Run it from an empty folder, with redwood.xml next to this script:
#   ~/setup/build.sh [-i] [-s]
#
#   -i  installclean before building
#   -s  skip downloading/syncing, only build
#
# Env vars: ROM_MANIFEST, ROM_BRANCH (default penguin-redwood/manifest, celerity)

set -euo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
ROM_MANIFEST=${ROM_MANIFEST:-https://github.com/penguin-redwood/manifest}
ROM_BRANCH=${ROM_BRANCH:-celerity}
OUT=out/target/product/redwood

clean=()
skip=0
while getopts "is" opt; do
    case $opt in
        i) clean=(-i) ;;
        s) skip=1 ;;
        *) echo "usage: $0 [-i] [-s]" >&2; exit 1 ;;
    esac
done

die() { echo "build: $*" >&2; exit 1; }

if [ "$skip" -eq 0 ]; then
    command -v repo >/dev/null || die "repo isn't installed"
    [ -f "$HERE/redwood.xml" ] || die "redwood.xml not found in $HERE"

    if [ ! -d .repo ]; then
        [ -z "$(ls -A .)" ] || die "run this from an empty folder"
        echo "==> repo init"
        repo init -u "$ROM_MANIFEST" -b "$ROM_BRANCH" --git-lfs
    fi

    echo "==> Redwood local manifest"
    mkdir -p .repo/local_manifests
    cp "$HERE/redwood.xml" .repo/local_manifests/redwood.xml

    echo "==> repo sync (this takes a while)"
    repo sync -c --no-tags --force-sync --optimized-fetch --prune -j"$(nproc --all)"
fi

[ -f rom-build.sh ] || die "no ROM tree here"
grep -q "redwood-kernel-6.18" device/xiaomi/redwood/BoardConfig.mk ||
    die "device/xiaomi/redwood isn't the 6.18 device tree"
[ -f device/xiaomi/redwood-kernel-6.18/Image ] || die "no 6.18 kernel prebuilt"

echo "==> Building"
./rom-build.sh redwood -t user "${clean[@]}"

zip=$(ls -t ./*redwood*.zip "$OUT"/*redwood*.zip 2>/dev/null | grep -v target_files | head -n 1 || true)
[ -n "$zip" ] || die "no zip found, the build failed"

mkdir -p images
for img in boot vendor_boot dtbo; do
    [ -f "$OUT/$img.img" ] && cp "$OUT/$img.img" images/
done

echo
echo "Kernel: $(sed -n 's/^release=//p' device/xiaomi/redwood-kernel-6.18/build-info.txt)"
echo "ROM:    $(realpath "$zip")"
echo "Images: $(pwd)/images/"
