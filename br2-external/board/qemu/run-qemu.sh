#!/bin/sh
# The QEMU command line for the qemu board: aarch64 "virt" machine, serial console
# on stdio, user-mode networking with host port 2222 forwarded to guest port 22.
# Runs on the host as a regular user; scripts/run-qemu.sh checks prerequisites and calls it.
# Usage: br2-external/board/qemu/run-qemu.sh out/build-qemu
IMG="${1:?give the build dir, e.g. out/build-qemu}/images"
exec qemu-system-aarch64 -M virt -cpu cortex-a53 -smp 1 -m 256 -nographic \
    -kernel "$IMG/Image" -append "rootwait root=/dev/vda console=ttyAMA0" \
    -drive file="$IMG/rootfs.ext4",if=none,format=raw,id=hd0 \
    -device virtio-blk-device,drive=hd0 \
    -netdev user,id=wan,hostfwd=tcp:127.0.0.1:2222-:22 \
    -device virtio-net-device,netdev=wan
