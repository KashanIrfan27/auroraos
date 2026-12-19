[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$IsoPath,
    [string]$BaseDir = "D:\Linux - VM\AuroraOS-Test",
    [string[]]$VMs = @("AuroraOS-2GB", "AuroraOS-4GB"),
    [switch]$SkipChecksum
)

$ErrorActionPreference = "Stop"

$fullIso = [System.IO.Path]::GetFullPath($IsoPath)
if (-not (Test-Path $fullIso)) {
    throw "ISO file not found: $fullIso"
}

if (-not $SkipChecksum) {
    $shaFile = "$fullIso.sha256"
    if (Test-Path $shaFile) {
        $expected = (Get-Content $shaFile -Raw).Trim().Split(" ", [StringSplitOptions]::RemoveEmptyEntries)[0].ToUpperInvariant()
        $actual = (Get-FileHash -Path $fullIso -Algorithm SHA256).Hash.ToUpperInvariant()
        if ($expected -ne $actual) {
            throw "SHA256 mismatch! Expected=$expected Actual=$actual"
        }
        Write-Host "[OK] SHA256 verified: $actual"
    } else {
        Write-Warning "No checksum file found at $shaFile — skipping verification."
    }
}

foreach ($vm in $VMs) {
    $vmx = Join-Path (Join-Path $BaseDir $vm) "$vm.vmx"
    if (-not (Test-Path $vmx)) {
        throw "VMX not found: $vmx (run New-AuroraTestVMs.ps1 first)"
    }
    $lines = Get-Content $vmx
    $updated = foreach ($line in $lines) {
        if ($line -match '^sata0:1\.fileName\s*=') {
            "sata0:1.fileName = `"$fullIso`""
        } elseif ($line -match '^sata0:1\.startConnected\s*=') {
            'sata0:1.startConnected = "TRUE"'
        } elseif ($line -match '^sata0:1\.present\s*=') {
            'sata0:1.present = "TRUE"'
        } else {
            $line
        }
    }
    Set-Content -Path $vmx -Value $updated -Encoding UTF8
    Write-Host "[$vm] Attached ISO: $fullIso"
}
