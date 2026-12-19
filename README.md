# AuroraOS

**AuroraOS 1.0 (Nebula)** is a reproducible, Debian 13 (`trixie`) based Linux distribution engineered for the **Dell Latitude 7480** (Intel Kaby Lake, HD Graphics 620, Intel Wi-Fi 8265, UEFI/GPT dual-boot alongside Windows 11) with a polished, **100% legally clean macOS-style user experience**.

- **Zero Apple trademarks, logos, SF fonts, wallpapers, or proprietary code.** Uses open-source fonts (`Inter`, `JetBrains Mono`), GPL/MIT WhiteSur-style themes/icons (Phase 3+), and procedurally generated original AuroraOS artwork.
- **Idle RAM target:** ≤ 900 MB after login (usable at 2 GB RAM, smooth at 4 GB+).
- **Reproducible cloud build:** Built via `live-build` inside a Debian `trixie` Docker container on GitHub Actions, outputting ISO + SHA256 + build log artifacts.
- **Safe local testing:** Tested solely inside VMware Workstation UEFI VMs under `D:\Linux - VM\AuroraOS-Test\`. Physical disks are never touched.

## Current Status
- **Phase 1 (Minimal Bootable ISO):** Repo, `live-build` config, `non-free-firmware`, custom GRUB theme, animated Plymouth splash, `zram-tools` + `earlyoom`, serial boot diagnostics, GitHub Actions workflow, and VMware UEFI 2 GB / 4 GB test harness are complete. Awaiting first cloud build + VMware boot review before starting Phase 2.

## Repository Layout
- `.github/workflows/build-iso.yml` — Cloud ISO builder (artifacts: ISO, SHA256, build log)
- `Dockerfile` — Debian `trixie` `live-build` container definition
- `build.sh` — Reproducible build driver (`PHASE=1..7`)
- `config/branding/` — AuroraOS `os-release` identity
- `config/boot/` — Original GRUB2 theme & Plymouth animation script
- `config/live-build/base/` — Phase 1 package lists, chroot hooks, system configs, diagnostic tools
- `config/live-build/phases/` — Overlays for Phases 2–7
- `scripts/generate-assets.py` — Procedural original artwork generator
- `scripts/prepare-bootloader.sh` — Safe GRUB template overlay + `.pf2` font generator
- `scripts/verify-iso.sh` — Post-build ISO structure & Secure Boot check
- `scripts/preinstall-dualboot-check.ps1` — Read-only Windows 11 dual-boot audit script
- `scripts/vmware/` — VMware Workstation 2 GB & 4 GB UEFI test VM helpers

## Quick Start
1. **Build the ISO in GitHub Actions:** follow [docs/GITHUB_SETUP.md](docs/GITHUB_SETUP.md).
2. **Verify & attach to VMware test VMs:**
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\vmware\Attach-AuroraISO.ps1 `
     -IsoPath "D:\Linux - VM\AuroraOS-Test\iso\auroraos-1.0.0-phase1-amd64.iso"
   powershell -ExecutionPolicy Bypass -File scripts\vmware\Start-AuroraTestVM.ps1 -VM AuroraOS-2GB
   powershell -ExecutionPolicy Bypass -File scripts\vmware\Wait-AuroraBoot.ps1 -VM AuroraOS-2GB
   ```
3. **Build locally on Linux (optional):**
   ```bash
   docker build -t auroraos-builder:trixie .
   docker run --rm --privileged -e PHASE=1 -v "$PWD:/workspace" -w /workspace \
     auroraos-builder:trixie bash /workspace/build.sh
   ```

## Documentation
- [Architecture Decisions](docs/ARCHITECTURE.md)
- [GitHub Setup & Cloud Build Steps](docs/GITHUB_SETUP.md)
- [Dual-Boot Safety Guide (Windows 11 + BitLocker)](docs/DUAL_BOOT_SAFETY.md)
- [Dell Latitude 7480 Hardware Checklist](docs/HARDWARE_7480.md)
- [Test Matrix](docs/TEST_MATRIX.md)
- [Feature Matrix](FEATURES.md)
- [Performance Report](PERFORMANCE.md)

## Flashing to USB (Once Ready for Real Hardware)
- **Ventoy:** Copy the verified `.iso` to the Ventoy USB drive (verify SHA256 first).
- **Rufus (Windows):** Select the `.iso`, choose **DD Image mode** when prompted.
- **Linux `dd` (only after double-checking target device):**
  ```bash
  sha256sum -c auroraos-1.0.0-phase1-amd64.iso.sha256
  sudo dd if=auroraos-1.0.0-phase1-amd64.iso of=/dev/sdX bs=4M status=progress oflag=sync
  ```

## Troubleshooting
- **Build fails with loop mount error in Docker:** Ensure `--privileged` is passed (already set in `.github/workflows/build-iso.yml`).
- **GRUB falls back to text menu:** Confirm `/boot/grub/themes/aurora/theme.txt` and `.pf2` files passed `scripts/verify-iso.sh`.
- **Blank screen on VMware/Intel GPU:** Select `AuroraOS — Rescue Shell (text mode, nomodeset)` from GRUB.
- **Wi-Fi missing on Latitude 7480:** Check `dmesg | grep iwlwifi` and confirm `firmware-iwlwifi` is loaded (included in Phase 1).
