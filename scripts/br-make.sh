#!/bin/bash
# Usage: scripts/br-make.sh qemu                   full build
#        scripts/br-make.sh qemu menuconfig        configuration menu
#        scripts/br-make.sh qemu savedefconfig     save changes back to br2-external/configs
#        scripts/br-make.sh qemu dropbear-rebuild  rebuild a single package
set -euo pipefail
source "$(dirname "$0")/common.sh"

BOARD="${1:?give a board, e.g. qemu}"; shift
[ -f "$ROOT/out/build-$BOARD/.config" ] || die "missing out/build-$BOARD - run scripts/br-config.sh $BOARD first"

exec "$ROOT/scripts/docker-run.sh" make -C "/work/out/build-$BOARD" "$@"
