[CmdletBinding()]
param(
    [ValidateSet("AuroraOS-2GB", "AuroraOS-4GB")]
    [string]$VM = "AuroraOS-2GB",
    [string]$BaseDir = "D:\Linux - VM\AuroraOS-Test",
    [int]$TimeoutSeconds = 120
)

$ErrorActionPreference = "Stop"
$serialLog = Join-Path (Join-Path $BaseDir "logs") "$VM-serial.log"
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)

Write-Host "Waiting up to ${TimeoutSeconds}s for Phase 1 boot marker in $serialLog..."
while ((Get-Date) -lt $deadline) {
    if (Test-Path $serialLog) {
        $text = Get-Content $serialLog -Raw -ErrorAction SilentlyContinue
        if ($text -and $text.Contains("AURORA_PHASE1_BOOT_OK")) {
            Write-Host "[PASS] Detected AURORA_PHASE1_BOOT_OK!"
            Write-Host "--- Serial Log Tail ---"
            Get-Content $serialLog -Tail 40
            exit 0
        }
    }
    Start-Sleep -Seconds 3
}

Write-Warning "Timed out waiting for AURORA_PHASE1_BOOT_OK."
if (Test-Path $serialLog) {
    Write-Host "--- Serial Log Captured So Far ---"
    Get-Content $serialLog -Tail 60
}
exit 1
