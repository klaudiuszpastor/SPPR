#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

BOARD="${1:?give a board, e.g. qemu}"
DEFCONFIG="sppr_${BOARD}_defconfig"
[ -f "$ROOT/br2-external/configs/$DEFCONFIG" ] || die "missing br2-external/configs/$DEFCONFIG"

exec "$ROOT/scripts/docker-run.sh" make -C /opt/buildroot \
    BR2_EXTERNAL=/work/br2-external O="/work/out/build-$BOARD" "$DEFCONFIG"
