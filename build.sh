#!/usr/bin/env bash
set -euo pipefail

# AuroraOS reproducible live-build driver
# Usage:
#   PHASE=1 ./build.sh
#   OUTPUT_DIR=/workspace/dist PHASE=1 ./build.sh

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PHASE="${PHASE:-1}"
ARCH="${ARCH:-amd64}"
DEBIAN_SUITE="${DEBIAN_SUITE:-trixie}"
VERSION="${VERSION:-1.0.0-phase${PHASE}}"
BUILD_DIR="${BUILD_DIR:-${REPO_DIR}/build/phase${PHASE}}"
OUTPUT_DIR="${OUTPUT_DIR:-${REPO_DIR}/dist}"
LOG_DIR="${LOG_DIR:-${REPO_DIR}/logs}"

mkdir -p "$OUTPUT_DIR" "$LOG_DIR"
LOG_FILE="${LOG_DIR}/auroraos-${VERSION}-build.log"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: build.sh must run as root (inside the Debian trixie container)." >&2
    exit 1
fi

# Reproducible timestamp anchored to git commit time if available
if [ -z "${SOURCE_DATE_EPOCH:-}" ]; then
    if git -C "$REPO_DIR" rev-parse HEAD >/dev/null 2>&1; then
        SOURCE_DATE_EPOCH="$(git -C "$REPO_DIR" log -1 --format=%ct)"
    else
        SOURCE_DATE_EPOCH="$(date -u +%s)"
    fi
fi
export SOURCE_DATE_EPOCH

# Ensure at least a few loop device nodes exist inside privileged container builds
if [ -e /dev/loop-control ]; then
    for i in 0 1 2 3 4 5 6 7; do
        [ -b "/dev/loop${i}" ] || mknod -m 660 "/dev/loop${i}" b 7 "$i" 2>/dev/null || true
    done
fi

echo "================================================================" | tee "$LOG_FILE"
echo "  AuroraOS Build"                                                 | tee -a "$LOG_FILE"
echo "  Phase:             ${PHASE}"                                  | tee -a "$LOG_FILE"
echo "  Suite:             ${DEBIAN_SUITE} (${ARCH})"                 | tee -a "$LOG_FILE"
echo "  Version:           ${VERSION}"                                | tee -a "$LOG_FILE"
echo "  SOURCE_DATE_EPOCH: ${SOURCE_DATE_EPOCH}"                      | tee -a "$LOG_FILE"
echo "  Build Dir:         ${BUILD_DIR}"                              | tee -a "$LOG_FILE"
echo "  Output Dir:        ${OUTPUT_DIR}"                             | tee -a "$LOG_FILE"
echo "================================================================" | tee -a "$LOG_FILE"

{
    # Clean previous build directory (preserve only nothing stale)
    rm -rf "$BUILD_DIR"
    mkdir -p "$BUILD_DIR/config"

    # Generate original AuroraOS visual assets procedurally (no Apple trademarks/assets)
    echo "[AuroraOS] Generating boot theme assets..."
    python3 "${REPO_DIR}/scripts/generate-assets.py" --out-dir "${BUILD_DIR}/generated-assets"

    # Layer base config + phase overlays up to requested PHASE
    layer_overlay() {
        local src="$1"
        [ -d "$src" ] || return 0
        echo "[AuroraOS] Layering overlay: ${src}"
        for sub in package-lists hooks includes.chroot includes.binary archives preseed; do
            if [ -d "${src}/${sub}" ]; then
                mkdir -p "${BUILD_DIR}/config/${sub}"
                cp -a "${src}/${sub}/." "${BUILD_DIR}/config/${sub}/"
            fi
        done
    }

    layer_overlay "${REPO_DIR}/config/live-build/base"
    for p in $(seq 2 "$PHASE"); do
        for match in "${REPO_DIR}/config/live-build/phases/phase${p}-"*; do
            [ -d "$match" ] && layer_overlay "$match"
        done
    done

    # Stage AuroraOS os-release safely (applied in chroot hook 0100)
    mkdir -p "${BUILD_DIR}/config/includes.chroot/etc"
    cp -f "${REPO_DIR}/config/branding/os-release" "${BUILD_DIR}/config/includes.chroot/etc/aurora-os-release"

    # Stage Plymouth theme & generated sprites into chroot
    PLY_DST="${BUILD_DIR}/config/includes.chroot/usr/share/plymouth/themes/aurora"
    mkdir -p "$PLY_DST"
    cp -f "${REPO_DIR}/config/boot/plymouth/aurora/aurora.plymouth" "$PLY_DST/"
    cp -f "${REPO_DIR}/config/boot/plymouth/aurora/aurora.script" "$PLY_DST/"
    cp -f "${BUILD_DIR}/generated-assets/plymouth/"*.png "$PLY_DST/"

    # Stage original SVG emblem
    mkdir -p "${BUILD_DIR}/config/includes.chroot/usr/share/pixmaps"
    cp -f "${BUILD_DIR}/generated-assets/branding/aurora-logo.svg" "${BUILD_DIR}/config/includes.chroot/usr/share/pixmaps/aurora-logo.svg"

    # Restore executable permissions (Windows git checkouts may omit +x)
    find "${BUILD_DIR}/config/hooks" -type f -exec chmod 0755 {} + 2>/dev/null || true
    find "${BUILD_DIR}/config/includes.chroot/usr/local/bin" -type f -exec chmod 0755 {} + 2>/dev/null || true
    chmod 0755 "${REPO_DIR}/scripts/"*.sh "${REPO_DIR}/scripts/generate-assets.py" 2>/dev/null || true

    cd "$BUILD_DIR"

    echo "[AuroraOS] Running lb config..."
    lb config noauto \
        --mode debian \
        --distribution "$DEBIAN_SUITE" \
        --parent-distribution "$DEBIAN_SUITE" \
        --architectures "$ARCH" \
        --linux-flavours amd64 \
        --archive-areas "main contrib non-free non-free-firmware" \
        --parent-archive-areas "main contrib non-free non-free-firmware" \
        --security true \
        --updates true \
        --binary-images iso-hybrid \
        --bootloaders "syslinux,grub-efi" \
        --uefi-secure-boot auto \
        --iso-application "AuroraOS" \
        --iso-publisher "AuroraOS Project" \
        --iso-volume "AURORAOS_LIVE" \
        --memtest none \
        --apt-indices false \
        --apt-recommends true \
        --checksums sha256 \
        --bootappend-live "boot=live components quiet splash locales=en_US.UTF-8 console=tty1 console=ttyS0,115200n8" \
        --debian-installer false \
        --zsync false \
        --cache false

    # Prepare custom GRUB theme after lb config (using installed live-build templates)
    "${REPO_DIR}/scripts/prepare-bootloader.sh" "$BUILD_DIR" "$REPO_DIR"

    echo "[AuroraOS] Running lb build (this may take several minutes)..."
    lb build

    # Locate generated ISO and move to OUTPUT_DIR with deterministic name
    SRC_ISO="$(find "$BUILD_DIR" -maxdepth 1 -type f -name '*.iso' | head -n1 || true)"
    if [ -z "$SRC_ISO" ] || [ ! -s "$SRC_ISO" ]; then
        echo "ERROR: live-build finished without producing a non-empty ISO!"
        exit 1
    fi

    ISO_NAME="auroraos-${VERSION}-${ARCH}.iso"
    FINAL_ISO="${OUTPUT_DIR}/${ISO_NAME}"
    cp -f "$SRC_ISO" "$FINAL_ISO"

    # Generate SHA256 checksum
    (cd "$OUTPUT_DIR" && sha256sum "$ISO_NAME" > "${ISO_NAME}.sha256" && sha256sum -c "${ISO_NAME}.sha256")

    # Verify ISO layout & boot files
    "${REPO_DIR}/scripts/verify-iso.sh" "$FINAL_ISO"

    echo "[AuroraOS] SUCCESS: ${FINAL_ISO}"
    ls -lh "$FINAL_ISO" "${FINAL_ISO}.sha256"
} 2>&1 | tee -a "$LOG_FILE"
