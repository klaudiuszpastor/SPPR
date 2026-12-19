FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential libncurses-dev \
        sed binutils diffutils bash patch gzip bzip2 perl tar cpio unzip \
        rsync file bc findutils gawk wget git ca-certificates python3 \
        libssl-dev locales cmake ninja-build gdb vim \
    && rm -rf /var/lib/apt/lists/*

# Passed in by scripts/docker-build.sh; the version is set in scripts/common.sh.
ARG BR_VERSION
RUN test -n "$BR_VERSION" || { echo "BR_VERSION not set - use scripts/docker-build.sh" >&2; exit 1; }; \
    git clone --depth 1 --branch "$BR_VERSION" \
        https://gitlab.com/buildroot.org/buildroot.git /opt/buildroot

ARG UID=1000
ARG GID=1000
RUN userdel -r ubuntu 2>/dev/null || true; \
    groupadd -g "$GID" builder && \
    useradd -m -u "$UID" -g "$GID" -s /bin/bash builder

ENV BR2_DL_DIR=/work/out/dl
USER builder
WORKDIR /work
