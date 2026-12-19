# SPPR: an experimental router OS

A custom Linux for a router, built with Buildroot. It runs in QEMU first (an
emulated ARM64 board), and on a Raspberry Pi later. Later stages add our own
router programs, drivers, OTA updates and secure boot.

## How it fits together

Building happens **inside a Docker container**. Running happens **on the host**.
The two share one directory: the repo is mounted into the container as `/work`,
so whatever the build writes to `out/` shows up on the host right away.

```text
 HOST (your laptop)                         DOCKER CONTAINER (router-br image)
 ──────────────────                         ──────────────────────────────────
 1. scripts/docker-build.sh  ── builds ──>  image: build tools + Buildroot in /opt/buildroot
 2. scripts/br-config.sh qemu ── runs ───>  make sppr_qemu_defconfig  ─┐
 3. scripts/br-make.sh qemu   ── runs ───>  make (kernel, rootfs)      ─┤ writes to /work/out
                                                                        │
    out/build-qemu/images/  <───────── same directory, bind mount ─────┘
      Image, rootfs.ext4
 4. scripts/run-qemu.sh       ── QEMU runs on the host, not in Docker
 5. scripts/ssh-qemu.sh       ── SSH to the VM via localhost:2222 (once Dropbear is in the image)
```

| Step | Script | Runs on | Input | Output | How often |
| --- | --- | --- | --- | --- | --- |
| 1. Build image | `docker-build.sh` | host (`docker build`) | `docker/Dockerfile` | Docker image `router-br:<version>` | once, or when the Buildroot version changes |
| 2. Configure | `br-config.sh qemu` | container | `br2-external/configs/sppr_qemu_defconfig` | `out/build-qemu/.config` | once, or to reset the config |
| 3. Build | `br-make.sh qemu` | container | `out/build-qemu/.config` | `out/build-qemu/images/Image`, `rootfs.ext4` | after every change |
| 4. Run | `run-qemu.sh` | host | `out/build-qemu/images/` | a running VM on your terminal | whenever you want to test |
| 5. SSH | `ssh-qemu.sh` | host | a running VM | a shell in the VM | optional |

Why QEMU is not run in Docker: the image does not contain QEMU, and it does not
need to. The build output is just two files in `out/`, and QEMU on the host can
use them directly, with your terminal as the serial console and port 2222 on
`localhost` forwarded to the VM.

Why the build is not run on the host: Buildroot needs a specific set of host
tools, and the container pins them. The build directory also records container
paths (`/work/...`), so `make` in `out/build-qemu` only works inside the
container. Always go through `br-make.sh`.

## Requirements

On the host:

- Linux (tested on Debian) with Docker; your user in the `docker` group
- QEMU to run the system: `sudo apt install qemu-system-arm`

## First run

```bash
scripts/docker-build.sh        # [host]      build the Docker image (once)
scripts/br-config.sh qemu      # [container] defconfig -> out/build-qemu/.config
scripts/br-make.sh qemu        # [container] full build; the first one takes 30-90 min
scripts/run-qemu.sh            # [host]      boot the system; log in as root, no password
```

To leave QEMU, run `poweroff` in the guest, or press `Ctrl+A`, then `X`.

## Everyday tasks

| I want to… | Command |
| --- | --- |
| change the system configuration | `scripts/br-make.sh qemu menuconfig`, then `scripts/br-make.sh qemu savedefconfig`, then `git diff` |
| build the system after a change | `scripts/br-make.sh qemu` |
| rebuild a single package | `scripts/br-make.sh qemu <package>-rebuild all` |
| run the system | `scripts/run-qemu.sh` |
| log in over SSH | `scripts/ssh-qemu.sh` (needs Dropbear in the image) |
| get a shell in the container | `scripts/docker-run.sh` |
| start over from the defconfig | `scripts/br-config.sh qemu` |
| rebuild everything from scratch | `scripts/br-make.sh qemu clean all` |

## Rules

1. **The defconfig in `br2-external/configs/` is the source of truth.** A
   `menuconfig` change lives only in `out/` until you run `savedefconfig`.
   `br-config.sh` overwrites `out/build-*/.config`, and unsaved changes are lost.
2. **Run Buildroot in the container, always with a build directory.**
   `/opt/buildroot` is read-only; every command goes to `out/build-<board>`.
   The scripts do this for you.
3. **Do not build while QEMU is running.** The build replaces `rootfs.ext4`,
   which the running system is using.
4. **`out/` is not tracked by git.** Everything in it can be recreated with the
   commands from "First run". Downloaded sources sit in `out/dl/` and survive
   `clean`.

## Changing the Buildroot version

Set `BR_VERSION` in `scripts/common.sh`, then rebuild the image and the system:

```bash
scripts/docker-build.sh
scripts/br-make.sh qemu clean all
```
