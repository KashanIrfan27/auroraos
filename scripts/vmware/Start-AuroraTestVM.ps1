[CmdletBinding()]
param(
    [ValidateSet("AuroraOS-2GB", "AuroraOS-4GB")]
    [string]$VM = "AuroraOS-2GB",
    [string]$BaseDir = "D:\Linux - VM\AuroraOS-Test",
    [switch]$Headless
)

$ErrorActionPreference = "Stop"

$vmrun = "C:\Program Files (x86)\VMware\VMware Workstation\vmrun.exe"
$vmx = Join-Path (Join-Path $BaseDir $VM) "$VM.vmx"
$serialLog = Join-Path (Join-Path $BaseDir "logs") "$VM-serial.log"

if (-not (Test-Path $vmx)) {
    throw "VMX not found: $vmx"
}

# Remove stale serial log before starting fresh verification
if (Test-Path $serialLog) {
    Remove-Item -Path $serialLog -Force
}

$mode = if ($Headless) { "nogui" } else { "gui" }
Write-Host "Starting $VM ($mode)..."
& $vmrun -T ws start $vmx $mode
if ($LASTEXITCODE -ne 0) {
    throw "vmrun failed to start $VM (exit $LASTEXITCODE)"
}

Write-Host "Started! Serial log will stream to: $serialLog"
Write-Host "Wait ~30-60s for AURORA_PHASE1_BOOT_OK in the serial log."
