#!/usr/bin/env bash
set -euo pipefail

# Safely overlay live-build's native bootloader templates with AuroraOS theme.
# Running this inside the build container guarantees placeholder macros match
# the exact Debian trixie live-build version installed.

BUILD_DIR="${1:?Usage: prepare-bootloader.sh <build_dir> <repo_dir>}"
REPO_DIR="${2:?Usage: prepare-bootloader.sh <build_dir> <repo_dir>}"
ASSETS_DIR="${BUILD_DIR}/generated-assets"

echo "[AuroraOS bootloader] Preparing custom GRUB theme and fonts..."

THEME_SRC="${REPO_DIR}/config/boot/grub"
THEME_DST="${BUILD_DIR}/config/includes.binary/boot/grub/themes/aurora"
mkdir -p "$THEME_DST"

cp -f "${THEME_SRC}/theme.txt" "${THEME_DST}/theme.txt"
cp -f "${ASSETS_DIR}/grub/"*.png "${THEME_DST}/"

# Generate GRUB .pf2 bitmap fonts from open-source Inter or DejaVu
FONT_REG="$(find /usr/share/fonts -type f \( -name 'Inter-Regular.ttf' -o -name 'Inter-Regular.otf' -o -name 'DejaVuSans.ttf' \) | head -n1 || true)"
FONT_BOLD="$(find /usr/share/fonts -type f \( -name 'Inter-SemiBold.ttf' -o -name 'Inter-Bold.ttf' -o -name 'DejaVuSans-Bold.ttf' \) | head -n1 || true)"
FONT_MONO="$(find /usr/share/fonts -type f \( -name 'JetBrainsMono-Regular.ttf' -o -name 'DejaVuSansMono.ttf' \) | head -n1 || true)"

[ -n "$FONT_REG" ]  || { echo "ERROR: No suitable sans font found for GRUB"; exit 1; }
[ -n "$FONT_BOLD" ] || FONT_BOLD="$FONT_REG"
[ -n "$FONT_MONO" ] || FONT_MONO="$FONT_REG"

grub-mkfont -s 16 -n "Aurora Sans"      -o "${THEME_DST}/aurora-sans-16.pf2"      "$FONT_REG"
grub-mkfont -s 13 -n "Aurora Sans"      -o "${THEME_DST}/aurora-sans-13.pf2"      "$FONT_REG"
grub-mkfont -s 12 -n "Aurora Sans"      -o "${THEME_DST}/aurora-sans-12.pf2"      "$FONT_REG"
grub-mkfont -s 16 -n "Aurora Sans Bold" -o "${THEME_DST}/aurora-sans-bold-16.pf2" "$FONT_BOLD"
grub-mkfont -s 14 -n "Aurora Mono"      -o "${THEME_DST}/aurora-mono-14.pf2"      "$FONT_MONO"

# Overlay live-build bootloader templates from installed live-build
LB_BOOT_SRC="/usr/share/live/build/bootloaders"
mkdir -p "${BUILD_DIR}/config/bootloaders"

for bdir in grub-pc grub-efi; do
    if [ -d "${LB_BOOT_SRC}/${bdir}" ]; then
        rm -rf "${BUILD_DIR}/config/bootloaders/${bdir}"
        cp -a "${LB_BOOT_SRC}/${bdir}" "${BUILD_DIR}/config/bootloaders/${bdir}"
    fi
done

# Append theme override AFTER live-build's defaults so AuroraOS theme wins
append_grub_theme() {
    local cfg="$1"
    [ -f "$cfg" ] || return 0
    if grep -q "themes/aurora/theme.txt" "$cfg"; then
        return 0
    fi
    cat >> "$cfg" <<'EOF'

# AuroraOS custom GRUB theme configuration (overrides defaults)
set default=0
set timeout=5
set gfxmode=auto
set gfxpayload=keep
insmod all_video
insmod gfxterm
insmod png
insmod font
if loadfont /boot/grub/themes/aurora/aurora-sans-16.pf2; then
    loadfont /boot/grub/themes/aurora/aurora-sans-13.pf2
    loadfont /boot/grub/themes/aurora/aurora-sans-12.pf2
    loadfont /boot/grub/themes/aurora/aurora-sans-bold-16.pf2
    loadfont /boot/grub/themes/aurora/aurora-mono-14.pf2
fi
terminal_output gfxterm
set theme=/boot/grub/themes/aurora/theme.txt
export theme
EOF
    echo "[AuroraOS bootloader] Appended theme config to ${cfg}"
}

append_grub_extras() {
    local cfg="$1"
    [ -f "$cfg" ] || return 0
    if grep -q "AuroraOS — Firmware Setup" "$cfg"; then
        return 0
    fi
    cat >> "$cfg" <<'EOF'

# AuroraOS Additional Recovery & Firmware Options
menuentry "AuroraOS — Rescue Shell (text mode, nomodeset)" {
    set gfxpayload=text
    if [ -e /live/vmlinuz ]; then
        linux /live/vmlinuz boot=live components nomodeset systemd.unit=rescue.target console=tty1 console=ttyS0,115200n8
        initrd /live/initrd.img
    elif [ -e /live/vmlinuz1 ]; then
        linux /live/vmlinuz1 boot=live components nomodeset systemd.unit=rescue.target console=tty1 console=ttyS0,115200n8
        initrd /live/initrd1.img
    else
        echo "Kernel not found under /live/"
        sleep 5
    fi
}

menuentry "AuroraOS — Firmware Setup (UEFI BIOS)" {
    fwsetup
}
EOF
    echo "[AuroraOS bootloader] Appended recovery entries to ${cfg}"
}

for dir in "${BUILD_DIR}/config/bootloaders/grub-pc" "${BUILD_DIR}/config/bootloaders/grub-efi"; do
    if [ -d "$dir" ]; then
        if [ -f "${dir}/theme.cfg" ]; then
            cat > "${dir}/theme.cfg" <<'EOF'
# Overridden by AuroraOS theme
set theme=/boot/grub/themes/aurora/theme.txt
export theme
EOF
        fi
        if [ -f "${dir}/live-theme/theme.txt" ]; then
            cp -f "${THEME_SRC}/theme.txt" "${dir}/live-theme/theme.txt"
            cp -f "${ASSETS_DIR}/grub/"*.png "${dir}/live-theme/"
        fi
        if [ -f "${dir}/config.cfg" ]; then
            append_grub_theme "${dir}/config.cfg"
        elif [ -f "${dir}/grub.cfg" ]; then
            append_grub_theme "${dir}/grub.cfg"
        fi
        if [ -f "${dir}/grub.cfg" ]; then
            append_grub_extras "${dir}/grub.cfg"
        fi
        if [ -f "${dir}/live.cfg.in" ]; then
            append_grub_extras "${dir}/live.cfg.in"
        fi
    fi
done

# Also drop a copy of custom.cfg in binary tree for easy inspection/manual sourcing
mkdir -p "${BUILD_DIR}/config/includes.binary/boot/grub"
cat > "${BUILD_DIR}/config/includes.binary/boot/grub/aurora-theme-info.txt" <<'EOF'
AuroraOS 1.0 (Nebula) GRUB2 theme installed at /boot/grub/themes/aurora/theme.txt
EOF

echo "[AuroraOS bootloader] Done."
