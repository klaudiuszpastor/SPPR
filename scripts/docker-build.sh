#!/bin/bash
set -euo pipefail
source "$(dirname "$0")/common.sh"

docker build -t "$IMAGE" \
    --build-arg BR_VERSION="$BR_VERSION" \
    --build-arg UID="$(id -u)" --build-arg GID="$(id -g)" \
    "$ROOT/docker"
