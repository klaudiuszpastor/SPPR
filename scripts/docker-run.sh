#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

mkdir -p "$ROOT/out"
TTY=(); if [ -t 0 ] && [ -t 1 ]; then TTY=(-it); fi
exec docker run --rm "${TTY[@]}" -v "$ROOT":/work -w /work "$IMAGE" "${@:-bash}"
