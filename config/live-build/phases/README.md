# Phase Overlays

`build.sh` layers `config/live-build/base/` with every phase overlay up to `PHASE` (1..7):

- **Phase 1 (`base/`):** Minimal bootable Debian 13 (trixie) Live ISO, UEFI Secure Boot (`shim-signed` + `grub-efi-amd64-signed`), custom GRUB theme, Plymouth splash, Latitude 7480 firmware (`iwlwifi`, `sof`, `intel-graphics`), `zram-tools`, `earlyoom`, diagnostics.
- **Phase 2 (`phase2-installer/`):** Calamares installer, Windows 11 dual-boot-safe alongside configuration (reuses existing ESP, `format: false`), `aurora-boot-repair`. *(Pending Phase 1 VMware verification.)*
- **Phase 3 (`phase3-desktop/`):** KDE Plasma 6 Wayland, SDDM theme, Inter & JetBrains Mono, legal WhiteSur-style GTK/KDE themes & icons, original AuroraOS wallpapers.
- **Phase 4 (`phase4-ux/`):** Global menu bar, floating dock, Control Center, Launchpad, KRunner Spotlight, Mission Control, Magic Lamp, touchpad gestures, Finder-like Dolphin + Quick Look, `keyd` Cmd remap, First-boot Setup Assistant, screenshot/record shortcuts, Time Machine (Timeshift) & AirDrop (LocalSend) & KDE Connect.
- **Phase 5 (`phase5-devtools/`):** VSCodium/VS Code, Git, `gh`, Python 3 + `venv` + `uv`, Node.js (`fnm`), Go, Rust (`rustup`), GCC/Clang, CMake, Podman/Docker, OpenJDK, Kitty + zsh + starship, Firefox, optional LibreOffice, `aurora-devmode`, Flatpak store.
- **Phase 6 (`phase6-optimization/`):** Baloo/Akonadi disable, TLP + Intel P-state tuning, HD 620 VA-API tuning, systemd trim, RAM ≤ 900 MB idle verification.
- **Phase 7 (`phase7-release/`):** Full test matrix pass, screenshots/GIFs, release notes, finalized docs.
