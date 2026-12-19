# AuroraOS Performance & Battery Report

> **Honesty Policy:** No benchmark figures are fabricated. All cells remain `Pending` until measured on an actual booted VMware VM or Dell Latitude 7480 hardware via `aurora-boot-report` / `smem` / `systemd-analyze` / `powertop`.

## Target Budgets
- **Idle RAM after login (GUI desktop, Phase 6):** **≤ 900 MB** (`free -m` "used" column, 1 minute after login with no browser open)
- **Usability floor:** Bootable & usable at **2 GB RAM** (`zram-tools` `zstd` 50% + `earlyoom`)
- **Recommended floor:** Smooth multitasking at **4 GB+ RAM**

## Configured Tuning (Phase 1 Baseline)
- `zram-tools`: `ALGO=zstd`, `PERCENT=50`, `PRIORITY=100`
- `earlyoom`: `-r 60 -m 10 -s 10`, avoids killing session/compositor/NetworkManager, prefers browsers/compilers
- `sysctl`: `vm.swappiness=100`, `vm.page-cluster=0`, `vm.vfs_cache_pressure=50`, `vm.dirty_ratio=10`, `vm.dirty_background_ratio=5`, `kernel.nmi_watchdog=0`
- `systemd-journald`: capped at `SystemMaxUse=64M`, `RuntimeMaxUse=32M`
- `NetworkManager-wait-online.service`: disabled
- `intel-media-va-driver` + `firmware-intel-graphics` preinstalled for HD 620 VA-API hardware decode

## Measured Results

| Phase | Environment | Boot Time (`systemd-analyze`) | Idle RAM (`free -m` used) | Idle RAM (`smem` total PSS) | CPU Idle % | ZRAM Active | Battery Est. | Evidence |
|---|---|---|---|---|---|---|---|---|
| Phase 1 (CLI minimal) | VMware UEFI 2 GB | Pending | Pending | Pending | Pending | Pending | N/A (VM) | Awaiting GitHub Actions ISO + VMware boot |
| Phase 1 (CLI minimal) | VMware UEFI 4 GB | Pending | Pending | Pending | Pending | Pending | N/A (VM) | Awaiting GitHub Actions ISO + VMware boot |
| Phase 3 (Base Plasma 6) | VMware UEFI 2 GB | Pending | Pending | Pending | Pending | Pending | N/A (VM) | — |
| Phase 6 (Tuned Plasma 6) | VMware UEFI 2 GB | Pending | Pending (target ≤ 900 MB) | Pending | Pending | Pending | N/A (VM) | — |
| Phase 6 (Tuned Plasma 6) | VMware UEFI 4 GB | Pending | Pending (target ≤ 900 MB) | Pending | Pending | Pending | N/A (VM) | — |
| Phase 7 (Hardware) | Dell Latitude 7480 | Pending | Pending | Pending | Pending | Pending | Pending | Run `sudo powertop` on battery |

## How Measurements Will Be Collected
```bash
# Inside AuroraOS after waiting 60 s idle post-login:
systemd-analyze
systemd-analyze blame | head -n 15
free -m
swapon --show
sudo smem -t -k -c "name pss rss" | tail -n 20
top -bn2 -d2 | grep "Cpu(s)" | tail -n 1
sudo aurora-boot-report /tmp/aurora-report.txt
```
