# Dual-Boot Safety Guide (Windows 11 + AuroraOS on Dell Latitude 7480)

> **Important:** Do **not** install AuroraOS on your real Latitude 7480 until you have tested the Phase 2+ installer inside VMware and completed every step below.

## Pre-Install Checklist
Run our read-only audit script in PowerShell first (it never writes to disks):
```powershell
powershell -ExecutionPolicy Bypass -File scripts\preinstall-dualboot-check.ps1
```

Then verify each item manually:
1. **Back up all personal data** to an external drive or cloud storage.
2. **Suspend BitLocker** (if enabled) and record your 48-digit recovery key offline:
   ```powershell
   # Run in elevated PowerShell only when you are ready to install:
   manage-bde -protectors -get C:
   Suspend-BitLocker -MountPoint "C:" -RebootCount 2
   ```
3. **Disable Windows Fast Startup**:
   Control Panel → Power Options → *Choose what the power buttons do* → *Change settings that are currently unavailable* → uncheck **Turn on fast startup** → Save → perform a full **Shift + Shut down**.
4. **Shrink your Windows partition from Windows Disk Management** (`diskmgmt.msc`) — never force-shrink a hibernated NTFS partition from Linux. Leave at least **35–60 GB unallocated space** for AuroraOS.
5. **Check BIOS SATA Operation (Latitude 7480):**
   Linux handles NVMe/SATA cleanly in **AHCI** mode (Dell defaults sometimes ship in RAID/Intel RST). If switching RAID → AHCI on an existing Windows 11 install, boot Windows once in Safe Mode during the switch so Windows loads `storahci` cleanly without a BSOD.
6. **Secure Boot:**
   AuroraOS ships `shim-signed` + `grub-efi-amd64-signed` so Secure Boot can remain **enabled** after install (you may enroll/trust the shim if prompted on first boot).

## Installer Guarantees (Phase 2)
- Calamares **reuses** the existing Windows EFI System Partition (`/dev/nvme0n1p1` or `/dev/sda1`) mounted at `/boot/efi` with **`format: false`**.
- Windows MSR, `C:`, and Recovery partitions are **never** touched or formatted.
- `os-prober` is enabled (`GRUB_DISABLE_OS_PROBER=false`) so **Windows Boot Manager** appears automatically in the AuroraOS GRUB menu.

## Emergency Recovery
- Pressing **F12** at Dell boot opens the one-time UEFI boot menu — select **Windows Boot Manager** anytime to bypass GRUB.
- Booting the AuroraOS USB → **AuroraOS — Rescue Shell (text mode, nomodeset)** (and `aurora-boot-repair` in Phase 2) lets you inspect EFI entries (`sudo efibootmgr -v`) and restore GRUB without touching Windows partitions.
