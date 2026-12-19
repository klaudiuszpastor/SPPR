#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

IMG="$ROOT/out/build-qemu/images"
[ -f "$IMG/Image" ] && [ -f "$IMG/rootfs.ext4" ] || die "no image in $IMG - run scripts/br-make.sh qemu first"
command -v qemu-system-aarch64 >/dev/null || die "QEMU not found - sudo apt install qemu-system-arm"

exec "$ROOT/br2-external/board/qemu/run-qemu.sh" "$ROOT/out/build-qemu"
