#!/usr/bin/env bash
set -euo pipefail

# Creates a simulated Windows 11 GPT + ESP + MSR + NTFS + Recovery layout
# on a VMware VIRTUAL disk INSIDE a test VM (Phase 2 dual-boot testing).
# Refuses to run unless the target disk vendor/model contains "VMware" or "QEMU".

DEV="${1:?Usage: sudo prepare-sim-win11-vm.sh /dev/sda}"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: run as root inside the test VM." >&2
    exit 1
fi

MODEL="$(lsblk -dn -o VENDOR,MODEL "$DEV" 2>/dev/null || true)"
case "$MODEL" in
    *VMware*|*QEMU*|*VBOX*)
        echo "[OK] Safety check passed — virtual disk detected: ${DEV} (${MODEL})"
        ;;
    *)
        echo "REFUSING TO RUN: ${DEV} does not look like a virtual disk (VENDOR/MODEL='${MODEL}')." >&2
        exit 1
        ;;
esac

echo "Partitioning simulated Windows 11 GPT layout on ${DEV} (leaves ~19 GB unallocated for AuroraOS)..."
sgdisk --zap-all "$DEV"
sgdisk -n 1:2048:+260M   -t 1:EF00 -c 1:"EFI system partition" "$DEV"
sgdisk -n 2:0:+16M      -t 2:0C01 -c 2:"Microsoft reserved partition" "$DEV"
sgdisk -n 3:0:+20G      -t 3:0700 -c 3:"Basic data partition" "$DEV"
sgdisk -n 4:0:+550M     -t 4:2700 -c 4:"Recovery" "$DEV"
partprobe "$DEV" || true
sleep 2

mkfs.vfat -F32 -n "SYSTEM" "${DEV}1"
mkfs.ntfs -Q -L "Windows11" "${DEV}3" 2>/dev/null || mkfs.vfat -F32 -n "WIN11SIM" "${DEV}3"
mkfs.ntfs -Q -L "Recovery" "${DEV}4" 2>/dev/null || true

TMPMNT="$(mktemp -d)"
mount "${DEV}1" "$TMPMNT"
mkdir -p "${TMPMNT}/EFI/Microsoft/Boot"
printf "SIMULATED_WIN11_BOOTMGFW_MARKER\n" > "${TMPMNT}/EFI/Microsoft/Boot/BCD"
cp -f /usr/lib/shim/shimx64.efi.signed "${TMPMNT}/EFI/Microsoft/Boot/bootmgfw.efi" 2>/dev/null || \
    printf "STUB_EFI\n" > "${TMPMNT}/EFI/Microsoft/Boot/bootmgfw.efi"
sync
umount "$TMPMNT"
rmdir "$TMPMNT"

echo "[OK] Simulated Windows 11 GPT layout created on ${DEV}:"
lsblk -o NAME,SIZE,FSTYPE,PARTLABEL,LABEL "$DEV"
