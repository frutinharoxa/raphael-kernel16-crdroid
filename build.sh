#!/usr/bin/env bash
# Rebuilds the kernel from scratch. Run from an empty working directory.
set -euo pipefail

KERNEL_BRANCH="16.0-raphael"
KERNEL_REPO="https://github.com/crdroidandroid/android_kernel_xiaomi_sm8150"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

git clone --depth=1 -b "$KERNEL_BRANCH" "$KERNEL_REPO" kernel
cd kernel

# Optional: the Loukious QCACLD-3.0 frame-injection patch applies 100% clean
# on this base (verified with `git apply --check`). Not applied by default
# here; see patches/README.md and raphael-kernel14-crdroid/patches/ for the
# patch file and notes if you want to add it.

export ARCH=arm64
A=arch/arm64/configs/vendor
scripts/kconfig/merge_config.sh -O out -m \
  "$A/sm8150-perf_defconfig" "$A/xiaomi/sm8150-common.config" \
  "$A/xiaomi/raphael.config" "$HERE/configs/rt2800usb.config"

M="O=out ARCH=arm64 CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy \
   CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi- \
   CLANG_TRIPLE=aarch64-linux-gnu-"

make $M olddefconfig
make $M -j"$(nproc)" Image.gz

echo "Kernel image: kernel/out/arch/arm64/boot/Image.gz"
echo "Pack it into an AnyKernel3 zip (https://github.com/osm0sis/AnyKernel3) for raphael/raphaelin."
