#!/usr/bin/env bash
# Rebuilds KERNEL16 from scratch. Run from an empty working directory.
set -euo pipefail

KERNEL_BRANCH="16.0-raphael"
KERNEL_REPO="https://github.com/crdroidandroid/android_kernel_xiaomi_sm8150"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

git clone --depth=1 -b "$KERNEL_BRANCH" "$KERNEL_REPO" kernel
cd kernel

# Injection patches (Loukious). 07 = main qcacld-3.0 injection logic.
# 15 = flattened-include symlinks required by crDroid 16/17 (not needed on
# the 14.0-raphael branch).
git apply --whitespace=fix "$HERE/patches/07_packet_injection.patch"
git apply "$HERE/patches/15_wlan_injection_headers.patch"

# Allow RTL8188EU to be built statically instead of module-only.
git apply "$HERE/patches/rtl8188eu-allow-builtin.patch"

export ARCH=arm64
A=arch/arm64/configs/vendor
mkdir -p out
scripts/kconfig/merge_config.sh -O out -m \
  "$A/sm8150-perf_defconfig" "$A/xiaomi/sm8150-common.config" \
  "$A/xiaomi/raphael.config" "$HERE/configs/inject16.config"

M="O=out ARCH=arm64 CC=clang LD=ld.lld AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy \
   CROSS_COMPILE=aarch64-linux-gnu- CROSS_COMPILE_ARM32=arm-linux-gnueabi- \
   CLANG_TRIPLE=aarch64-linux-gnu- LLVM_IAS=1"

make $M olddefconfig
make $M -j"$(nproc)" Image.gz
make $M -j"$(nproc)" modules

echo "Kernel image: kernel/out/arch/arm64/boot/Image.gz"
echo "Pack it into an AnyKernel3 zip (https://github.com/osm0sis/AnyKernel3) for raphael/raphaelin."
echo "In-tree OTG modules (ath9k_htc + deps): find under out/ with 'find out -name ath*.ko'"

# --- out-of-tree Realtek OTG drivers (RTL8812AU/88XXAU, RTL88X2BU) ---
cd "$HERE"
KDIR="$HERE/kernel"
ODIR="$KDIR/out"

git clone --depth=1 https://github.com/aircrack-ng/rtl8812au.git rtl8812au-src
sed -i 's/^EXTRA_CFLAGS += -Wno-stringop-overread/#EXTRA_CFLAGS += -Wno-stringop-overread/' rtl8812au-src/Makefile
make -C "$KDIR" O="$ODIR" M="$HERE/rtl8812au-src" ARCH=arm64 CC=clang LD=ld.lld \
  AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy CROSS_COMPILE=aarch64-linux-gnu- \
  CLANG_TRIPLE=aarch64-linux-gnu- LLVM_IAS=1 CONFIG_PLATFORM_I386_PC=n \
  CONFIG_PLATFORM_ANDROID_ARM64=y CONFIG_88XXAU=m modules

git clone --depth=1 https://github.com/morrownr/88x2bu-20210702.git rtl88x2bu-src
sed -i 's/^ccflags-y += -Wno-stringop-overread/#ccflags-y += -Wno-stringop-overread/' rtl88x2bu-src/Makefile
make -C "$KDIR" O="$ODIR" M="$HERE/rtl88x2bu-src" ARCH=arm64 CC=clang LD=ld.lld \
  AR=llvm-ar NM=llvm-nm OBJCOPY=llvm-objcopy CROSS_COMPILE=aarch64-linux-gnu- \
  CLANG_TRIPLE=aarch64-linux-gnu- LLVM_IAS=1 CONFIG_RTL8822BU=m modules

echo "rtl8812au-src/88XXau.ko and rtl88x2bu-src/88x2bu.ko built."
echo "Strip everything before distributing: llvm-strip --strip-debug --strip-unneeded <file>.ko"
echo "(unstripped .ko for these out-of-tree drivers can be 100+ MB each)"
