#!/usr/bin/env bash
set -euo pipefail

ISO="${1:?Usage: verify-iso.sh <path/to/auroraos.iso>}"

if [ ! -s "$ISO" ]; then
    echo "ERROR: ISO not found or empty: $ISO" >&2
    exit 1
fi

echo "[verify-iso] Inspecting ${ISO}..."
LISTING="$(xorriso -indev "$ISO" -find / 2>/dev/null | sed "s/^'//; s/'$//; s/^\.//")"

check_path() {
    local pattern="$1"
    local label="$2"
    if echo "$LISTING" | grep -Eqi "$pattern"; then
        echo "  [OK] ${label}"
    else
        echo "  [MISSING] ${label} (pattern: ${pattern})" >&2
        MISSING=1
    fi
}

MISSING=0
check_path '^/live/filesystem\.squashfs$' "Live root squashfs (/live/filesystem.squashfs)"
check_path '^/live/vmlinuz'                "Kernel image (/live/vmlinuz*)"
check_path '^/live/initrd'                 "Initramfs (/live/initrd*)"
check_path '^/EFI/boot/bootx64\.efi$'      "UEFI x64 boot binary (/EFI/boot/bootx64.efi)"
check_path '^/boot/grub/themes/aurora/theme\.txt$' "AuroraOS GRUB theme"
check_path '^/boot/grub/themes/aurora/background\.png$' "AuroraOS GRUB backdrop"

# Report whether Secure Boot shim + signed GRUB binary are present
if echo "$LISTING" | grep -Eqi '^/EFI/boot/grubx64\.efi$'; then
    echo "  [OK] UEFI Secure Boot chain present (bootx64.efi + grubx64.efi)"
else
    echo "  [WARN] /EFI/boot/grubx64.efi not found — verify shim-signed / --uefi-secure-boot status"
fi

if [ "$MISSING" -ne 0 ]; then
    echo "[verify-iso] FAILED: One or more required ISO components are missing." >&2
    exit 1
fi

SIZE_MB="$(du -m "$ISO" | cut -f1)"
echo "[verify-iso] PASSED (${SIZE_MB} MiB)"
