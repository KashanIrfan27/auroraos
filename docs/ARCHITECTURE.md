# AuroraOS Architecture Decisions

## 1. Base OS & Build Tooling
- **Choice:** Debian 13 (`trixie`) + `live-build` + `main contrib non-free non-free-firmware`.
- **Reasoning:** Debian 13 ships Linux 6.12 LTS (excellent mature Kaby Lake / HD 620 / Intel 8265 support), KDE Plasma 6, Calamares, `fonts-inter`, `firmware-intel-graphics`, `firmware-iwlwifi`, `firmware-sof-signed`, `keyd`, `zram-tools`, `earlyoom`, and `starship` in official signed repositories. Using `live-build` inside a Debian `trixie` Docker container on GitHub Actions keeps builds 100% reproducible, scriptable, and off the constrained 8 GB laptop.

## 2. Desktop Environment: KDE Plasma 6 (Wayland) vs GNOME
- **Choice:** KDE Plasma 6 on Wayland.
- **Evaluation:**
  - *macOS UX Fidelity:* Plasma 6 natively supports a Global Menu (`Application Menu Bar`), floating dock panels with Dodge Windows, KRunner (Spotlight-style launcher with calculator/units/web fallback), Overview & Present Windows (Mission Control / App Exposé), Magic Lamp minimize, rounded corners, blur shaders, fractional scaling, and native Wayland touchpad gestures — without relying on fragile version-pinned shell extensions.
  - *RAM Budget (≤ 900 MB idle):* GNOME Shell + Mutter + extension stack + Tracker indexing typically consumes ~850–1,200 MB idle out of the box. Stripped KDE Plasma 6 Wayland (with Baloo indexing, Akonadi/PIM, Discover notifier, and unnecessary kded modules disabled) reliably sits lower (~580–850 MB target, to be measured on VMware in Phases 3 and 6).
  - *Note on Latte Dock:* Latte Dock is unmaintained (Qt5) and does not work on Plasma 6. AuroraOS uses a native Plasma 6 floating panel configured as a dock.

## 3. Bootloader & Secure Boot
- **Choice:** `syslinux` (legacy fallback) + `grub-efi` (UEFI primary) on the ISO, `shim-signed` + `grub-efi-amd64-signed` + `os-prober` (`GRUB_DISABLE_OS_PROBER=false`) on installed systems.
- **Theme:** Original AuroraOS dark glass GRUB2 theme with build-time generated `.pf2` fonts (`Inter` / `DejaVu`).

## 4. Installer & Dual-Boot Strategy
- **Choice:** Calamares (`calamares-settings-debian`), configured in Phase 2 with:
  - *Install alongside Windows* (shrinks/uses unallocated space, **reuses** existing Windows EFI System Partition with `format: false`).
  - *Manual partitioning* (for power users / Btrfs subvolumes).
  - Pre-install read-only checklist (`scripts/preinstall-dualboot-check.ps1`).
  - Bootable Rescue/Repair entry in GRUB.

## 5. Filesystem, Swap & OOM Protection
- **Default:** `ext4` (lowest RAM/CPU overhead, rock-solid recovery on 2 GB systems) with optional **Btrfs** (`@` + `@home` subvolumes + Timeshift snapshots) offered in Phase 2/4.
- **Swap:** `zram-tools` (`zstd`, 50% of RAM, priority 100) + `earlyoom` (protects compositor and session under heavy compiler/browser load).

## 6. Legal & Branding Policy
- Zero Apple trademarks, logos, SF Pro/Mono fonts, macOS wallpapers/icons, or proprietary code.
- Open-source fonts (`Inter`, `JetBrains Mono`), GPL/MIT WhiteSur-style themes/icons (Phase 3+), and procedurally generated AuroraOS artwork (`scripts/generate-assets.py`).
