# AuroraOS Feature Matrix (macOS-Style Experience)

Status legend:
- `done` — Implemented and verified in VMware boot test
- `planned (Phase N)` — Scheduled in our approved 7-phase roadmap
- `partial` — Working with documented platform limitation
- `substitute` — Best legal open-source equivalent

> **Legal Notice:** Zero Apple trademarks, logos, SF fonts, macOS wallpapers/icons, or proprietary code are used anywhere in AuroraOS.

| # | macOS-Style Feature | Planned / Used Implementation | Status | Notes |
|---|---|---|---|---|
| 1 | Top menu bar (global menu, tray, Wi-Fi, BT, battery, clock, Control Center) | Plasma 6 top panel + native Application Menu Bar widget + Control Center-style plasmoid/layout | planned (Phase 4) | Global menu works natively for Qt/KDE & most GTK3 apps; some Electron/GTK4 apps need app-menu flags |
| 2 | Floating dock (magnification, bounce-on-launch, running dots, stacks, trash) | Native Plasma 6 floating panel (`float`, Dodge Windows, Icons-Only Task Manager, Folder View stack, Trash) | planned (Phase 4) | Latte Dock is unmaintained/Qt5; Plasma 6 native panel fits RAM budget better. True parabolic zoom magnification has limited parity vs macOS (documented in Phase 4) |
| 3 | Launchpad-style app grid with paging & search | Plasma 6 Application Dashboard / fullscreen app grid widget | planned (Phase 4) | Fullscreen paged grid + instant search |
| 4 | Spotlight-style search (apps, files, calculator, units, web fallback) | KRunner (styled centered glass launcher, `Super+Space` / `Cmd+Space`) | planned (Phase 4) | Built into Plasma 6, minimal extra RAM vs Ulauncher |
| 5 | Mission Control, Spaces, App Exposé, hot corners | KWin Overview effect + Virtual Desktops + Present Windows (current app) + Screen Edges | planned (Phase 4) | Native Wayland compositor effects |
| 6 | Window animations (genie/magic-lamp, blur, translucency, rounded corners, shadows, animated wallpaper) | KWin Magic Lamp, Blur, Background Contrast, Rounded Corners effect (Phase 4), optional video/shader wallpaper plugin | planned (Phase 4) | Animated wallpaper disabled by default on 2 GB RAM / battery profile |
| 7 | Touchpad gestures (3/4-finger swipe, pinch, natural inertial scrolling) | KWin Wayland native libinput gestures + natural scrolling enabled by default | planned (Phase 4) | Native 1:1 touchpad gestures on Wayland |
| 8 | Finder-like file manager (column view, Quick Look, tags, sidebar) | Dolphin (Details/Tree + Preview + Places sidebar + Baloo tags fallback/file tags) + Spacebar Quick Look helper | substitute / planned (Phase 4) | Classic macOS Miller Columns view has no exact Dolphin equivalent; Tree/Split view + side Preview pane + Quick Look (`kpreview`/custom Qt previewer) is the closest lean substitute |
| 9 | Notification center + widgets, Focus/DND, lock screen, SDDM login theme | Plasma 6 Notification History + DND + aurora lock screen + custom AuroraOS SDDM theme | planned (Phase 3–4) | Styled with original AuroraOS midnight/daylight glass |
| 10 | Dark/light auto-switching, accent colors, macOS-style System Settings | Plasma 6 day/night theme switcher (`aurora-theme-switch`) + accent colors + customized System Settings sidebar layout | planned (Phase 3–4) | Automatic schedule or sunset/sunrise |
| 11 | Screenshot/record (`Cmd+Shift+3/4/5`) + `Super` as `Cmd` remapping | Spectacle shortcuts + `keyd` daemon (`Super`↔`Cmd` for C/V/X/Z/Q/W/Tab/Space with terminal awareness) | planned (Phase 4) | Wayland-safe via kernel `keyd` evdev layer |
| 12 | Time Machine, AirDrop, Continuity/phone sync, Handoff clipboard | Timeshift (Btrfs snapshots or rsync) + LocalSend + KDE Connect | substitute / planned (Phase 4) | Cross-platform AirDrop alternative (`LocalSend`) works with Android/iOS/Windows/Linux |
| 13 | Universal fonts & HiDPI rendering + fractional scaling | `Inter` + `JetBrains Mono`, tuned `fontconfig` (slight hinting, grayscale/RGB AA), Wayland fractional scaling | planned (Phase 3) | Original open-source replacements for SF Pro / SF Mono |
| 14 | First-boot Setup Assistant (language, account, Wi-Fi, appearance, privacy) | Custom AuroraOS PyQt6/QML Setup Assistant (`aurora-welcome`) | planned (Phase 4) | Smooth animated welcome triggered once on first user login |
| B1 | Custom GRUB2 theme (UEFI/Secure Boot ready) | Original AuroraOS midnight glass GRUB theme + `shim-signed` + `grub-efi-amd64-signed` | implemented (Phase 1, awaiting VM test) | Verified statically; pending first GitHub Actions build + VMware boot |
| B2 | Animated Plymouth boot splash | Custom `aurora` Plymouth script theme (procedural glow + progress bar) | implemented (Phase 1, awaiting VM test) | Uses `//` comments, procedural PNG sprites |
