# AuroraOS Test Matrix

All local testing runs exclusively inside **VMware Workstation 17.6.0** UEFI VMs under `D:\Linux - VM\AuroraOS-Test\`. Physical host disks are never touched.

| Test Case | VM / Environment | Target Phase | Status | Evidence |
|---|---|---|---|---|
| ISO structural check (`squashfs`, kernel, initrd, `BOOTX64.EFI`, `grubx64.efi`, GRUB theme) | GitHub Actions (`verify-iso.sh`) | Phase 1 | Pending push | CI log |
| Live UEFI boot (2 GB RAM) + `AURORA_PHASE1_BOOT_OK` serial marker | `AuroraOS-2GB` | Phase 1 | Pending ISO | `logs\AuroraOS-2GB-serial.log` |
| Live UEFI boot (4 GB RAM) + `AURORA_PHASE1_BOOT_OK` serial marker | `AuroraOS-4GB` | Phase 1 | Pending ISO | `logs\AuroraOS-4GB-serial.log` |
| GRUB custom theme visual inspection + Rescue Shell entry | `AuroraOS-2GB` | Phase 1 | Pending ISO | Screenshot |
| Plymouth animation visual inspection | `AuroraOS-2GB` | Phase 1 | Pending ISO | Screenshot / GIF |
| Secure Boot (`uefi.secureBoot.enabled = "TRUE"`) boot test | `AuroraOS-2GB` | Phase 1 / 2 | Pending ISO | Serial log / screenshot |
| Simulated Windows 11 GPT+ESP layout (`prepare-sim-win11-vm.sh`) | `AuroraOS-4GB` | Phase 2 | Planned | `lsblk` output |
| Calamares "Install alongside Windows" (reuses ESP, `format: false`) | `AuroraOS-4GB` | Phase 2 | Planned | Installer log + `efibootmgr` |
| Reboot into AuroraOS AND reboot into simulated Windows Boot Manager | `AuroraOS-4GB` | Phase 2 | Planned | Dual-boot screenshots |
| Base Plasma 6 Wayland live + installed desktop (2 GB & 4 GB) | Both VMs | Phase 3 | Planned | Screenshots + RAM report |
| macOS-style UX animations, dock, menu bar, Control Center, Setup Assistant | `AuroraOS-4GB` | Phase 4 | Planned | Screenshots + GIFs |
| Developer toolchain smoke test (`git`, `python3`, `uv`, `node`, `go`, `rustc`, `codium`, `kitty`) | `AuroraOS-4GB` | Phase 5 | Planned | Test log |
| Idle RAM ≤ 900 MB verification (`free -m`, `smem`) | Both VMs | Phase 6 | Planned | `PERFORMANCE.md` |
