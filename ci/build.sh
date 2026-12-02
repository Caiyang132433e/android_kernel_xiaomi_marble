#!/usr/bin/env bash
#
# Build the Melt kernel Image for marble (Redmi Note 12 Turbo / Poco F5).
# Toolchain: Slim LLVM 23.1.7 (same as Pzqqt's Bouquet CI).
#
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

TOOLCHAIN="${LLVM_DIR:-$HOME/build_toolchain/llvm-23.1.7-x86_64}"
export PATH="$TOOLCHAIN/bin:$PATH"

if ! command -v clang >/dev/null 2>&1; then
    echo "clang not found in $TOOLCHAIN/bin" >&2
    exit 1
fi

VERSION_TAG="${VERSION_TAG:-v5.3-ci}"
SHORT_SHA="$(git rev-parse --short=7 HEAD)"
export LOCALVERSION="-${VERSION_TAG}-${SHORT_SHA}"
export KBUILD_BUILD_USER="github-actions"
export KBUILD_BUILD_HOST="github"

echo "== Kernel =="
echo "source : $ROOT"
echo "HEAD   : $(git rev-parse HEAD)"
echo "version: 5.10.x-Melt-${VERSION_TAG}-${SHORT_SHA}"

echo "== Toolchain =="
clang --version | head -n 1
ld.lld --version | head -n 1

MAKE=(make ARCH=arm64 LLVM=1 LLVM_IAS=1 O=out)
KCFLAGS="-D__ANDROID_COMMON_KERNEL__ -O3"
KBUILD_LDFLAGS="-O3 --lto-O3"

echo "== defconfig =="
"${MAKE[@]}" marble_defconfig

# Slim LLVM is built without Polly support, so the kernel must not pass -mllvm -polly.
./scripts/config --file out/.config -d LLVM_POLLY

# Keep the same MODVERSIONS behaviour as the stock GKI kernel so that the
# vendor modules shipped in vendor_boot/vendor_dlkm can still be loaded.
./scripts/config --file out/.config -e MODVERSIONS

echo "== build Image =="
"${MAKE[@]}" \
    KCFLAGS="$KCFLAGS" \
    KBUILD_LDFLAGS="$KBUILD_LDFLAGS" \
    -j"$(nproc)" \
    Image

echo "== artifacts =="
ls -lh out/arch/arm64/boot/Image out/vmlinux.symvers
strings out/arch/arm64/boot/Image | grep -m1 'Linux version' || true
