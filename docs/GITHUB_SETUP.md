# GitHub Setup & Cloud ISO Build Steps

Because this laptop has 8 GB RAM and no WSL2/Docker installed, AuroraOS ISOs are built cleanly in the cloud via **GitHub Actions** (Debian `trixie` container running `live-build`), producing downloadable `.iso`, `.sha256`, and build log artifacts.

## 1. Create a New GitHub Repository
1. Go to https://github.com/new
2. Repository name: `auroraos`
3. Visibility: **Public** (free unlimited Actions minutes for public repos) or **Private** (uses free monthly minutes).
4. **Do NOT** initialize with a README, `.gitignore`, or license (our local repo already has them).
5. Click **Create repository**.

## 2. Push the Local Repo from PowerShell
Open PowerShell and run (replace `<YOUR_USERNAME>` with your GitHub username):

```powershell
cd C:\Users\backu\.gemini\antigravity\scratch\auroraos
git remote add origin https://github.com/<YOUR_USERNAME>/auroraos.git
git branch -M main
git push -u origin main
```

*(If prompted to sign in, Git Credential Manager will open your browser.)*

## 3. Monitor the Phase 1 Cloud Build
1. Pushing to `main` automatically triggers **Build AuroraOS ISO** (Phase 1).
2. Open `https://github.com/<YOUR_USERNAME>/auroraos/actions`.
3. Click the running workflow → **Build Debian trixie Live ISO (Phase 1)**.
   - Expected duration for Phase 1 minimal CLI ISO: ~8–15 minutes.
4. When it succeeds, scroll to **Artifacts** and download:
   - `auroraos-1.0.0-phase1-amd64` (contains `.iso` and `.iso.sha256`)
   - `auroraos-1.0.0-phase1-amd64-build-log` (contains full `live-build` log)

*(To manually trigger any phase later: Actions → Build AuroraOS ISO → **Run workflow** → choose `phase`.)*

## 4. Place the ISO on `D:` and Boot in VMware
Unzip the downloaded artifact into `D:\Linux - VM\AuroraOS-Test\iso\`, then run:

```powershell
cd C:\Users\backu\.gemini\antigravity\scratch\auroraos

powershell -ExecutionPolicy Bypass -File scripts\vmware\Attach-AuroraISO.ps1 `
  -IsoPath "D:\Linux - VM\AuroraOS-Test\iso\auroraos-1.0.0-phase1-amd64.iso"

powershell -ExecutionPolicy Bypass -File scripts\vmware\Start-AuroraTestVM.ps1 -VM AuroraOS-2GB
powershell -ExecutionPolicy Bypass -File scripts\vmware\Wait-AuroraBoot.ps1 -VM AuroraOS-2GB
```

*(Repeat for `-VM AuroraOS-4GB` to verify 4 GB RAM as well.)*
