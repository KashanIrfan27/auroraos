# Dell Latitude 7480 Hardware Support Checklist

Target machine specs: Intel Kaby Lake (`i5-7300U` / `i7-7600U`), Intel HD Graphics 620, UEFI/GPT, SATA/NVMe, Intel Dual Band Wireless-AC 8265, Bluetooth 4.2, Realtek ALC3246 audio, precision touchpad, webcam, optional fingerprint reader, optional HiDPI/touch panel.

| Component | Linux Driver / Package | Phase | Expected Status / Caveat |
|---|---|---|---|
| CPU / Microcode | `intel-microcode`, `intel_pstate` | Phase 1 | Supported out of the box (Linux 6.12 LTS) |
| Intel HD Graphics 620 | `i915` + `firmware-intel-graphics` + `intel-media-va-driver` | Phase 1 / 6 | Full Wayland + VA-API H.264/VP9/HEVC hardware decode |
| Intel Wi-Fi 8265 | `iwlwifi` + `firmware-iwlwifi` | Phase 1 | Included (`iwlwifi-8265-*.ucode` checked by `aurora-boot-report`) |
| Bluetooth (Intel 8265) | `btusb` + `bluez` | Phase 1 / 3 | Supported natively |
| Wired Ethernet (Intel I219-LM) | `e1000e` (in-kernel) | Phase 1 | Supported natively |
| Audio (Realtek ALC3246) | `snd_hda_intel` + `firmware-sof-signed` + PipeWire (Phase 3) | Phase 1 / 3 | Test combo headset mic profile in Phase 3 |
| Precision Touchpad | `libinput` (Wayland native) | Phase 3 / 4 | 3/4-finger swipe, pinch, natural inertial scrolling |
| Webcam | `uvcvideo` (in-kernel) | Phase 3 | Standard UVC camera |
| Brightness & Fn keys | `acpi_video` / `dell_laptop` / `dell_wmi` | Phase 3 | Included in Linux 6.12 LTS |
| Suspend / Resume | `s2idle` / S3 deep sleep | Phase 6 | Verify on physical 7480; check TLP USB/PCIe autosuspend quirks |
| External displays (HDMI / USB-C DP) | `i915` DRM / Wayland `kscreen` | Phase 3 | Supports multi-monitor + per-display scaling |
| SD / MicroSD card reader | `rtsx_pci` / `sdhci` + `firmware-realtek` | Phase 1 | Verify media hotplug & Runtime PM stability on hardware |
| Lid close behavior | `systemd-logind` / PowerDevil | Phase 3 | Suspend on battery, optional stay-awake docked |
| Dell BIOS updates | `fwupd` (LVFS) | Phase 1 | Run `fwupdmgr refresh && fwupdmgr get-updates` |
| **Fingerprint reader (Broadcom BCM5880 / ControlVault 2, `0a5c:5834`)** | `fprintd` | Phase 3 | **Known limitation:** Upstream `libfprint` has no open-source driver for Dell's older ControlVault 2 chip (`0a5c:5834`). Only newer ControlVault 3 chips have official Dell Linux TOD drivers. AuroraOS ships `fprintd` for compatible sensors and documents optional community TOD workarounds honestly without bundling fragile proprietary blobs. |
