<#
.SYNOPSIS
    Read-only Windows 11 pre-install safety audit for dual-booting AuroraOS
    on a Dell Latitude 7480. NEVER modifies disks, partitions, or settings.
#>
[CmdletBinding()]
param()

Write-Host "================================================================"
Write-Host "  AuroraOS Dual-Boot Pre-Install Safety Checklist (READ-ONLY)"
Write-Host "================================================================"
Write-Host ""

# 1. Hardware & BIOS
$cs = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
Write-Host "[1] Hardware / BIOS"
Write-Host "    Model:        $($cs.Manufacturer) $($cs.Model)"
Write-Host "    BIOS Version: $($bios.SMBIOSBIOSVersion) ($($bios.ReleaseDate))"

# 2. UEFI & Secure Boot
Write-Host ""
Write-Host "[2] Boot Mode & Secure Boot"
$fwType = try { (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control' -Name PEFirmwareType -ErrorAction Stop).PEFirmwareType } catch { $null }
if ($fwType -eq 2 -or $env:firmware_type -eq 'UEFI') {
    Write-Host "    [OK] UEFI mode"
} elseif ((Get-Partition -ErrorAction SilentlyContinue | Where-Object { $_.Type -eq 'System' })) {
    Write-Host "    [OK] UEFI mode (GPT EFI System Partition detected)"
} else {
    Write-Host "    [CHECK] Firmware type=$fwType / env=$env:firmware_type (expected UEFI)"
}
try {
    $sb = Confirm-SecureBootUEFI -ErrorAction Stop
    Write-Host "    Secure Boot: $sb (AuroraOS ships shim-signed + grub-efi-amd64-signed)"
} catch {
    Write-Host "    Secure Boot: Unable to query without admin (check BIOS or run PowerShell as Admin)"
}

# 3. Fast Startup
Write-Host ""
Write-Host "[3] Windows Fast Startup (hiberboot)"
$hb = try { (Get-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power' -Name HiberbootEnabled -ErrorAction Stop).HiberbootEnabled } catch { $null }
if ($hb -eq 0) {
    Write-Host "    [OK] Fast Startup is DISABLED (HiberbootEnabled=0)"
} else {
    Write-Host "    [ACTION] Fast Startup appears ENABLED (HiberbootEnabled=$hb). Disable in Control Panel -> Power Options before dual-booting."
}

# 4. BitLocker status
Write-Host ""
Write-Host "[4] BitLocker Encryption"
try {
    $bl = Get-BitLockerVolume -ErrorAction Stop | Select-Object MountPoint, VolumeStatus, ProtectionStatus
    $bl | Format-Table -AutoSize
    Write-Host "    [ACTION] If ProtectionStatus is On, SUSPEND BitLocker and save your 48-digit recovery key before shrinking/installing."
} catch {
    Write-Host "    Unable to query BitLocker without Admin. Run 'manage-bde -status' in an elevated prompt."
}

# 5. Disk partition style & SATA mode hint
Write-Host ""
Write-Host "[5] Disks & Partition Styles (Read-Only)"
try {
    Get-Disk | Select-Object Number, FriendlyName, PartitionStyle, @{N='SizeGB';E={[math]::Round($_.Size/1GB,1)}} | Format-Table -AutoSize
    Get-Partition | Where-Object { $_.Type -in @('System','Basic','Recovery') } |
        Select-Object DiskNumber, PartitionNumber, DriveLetter, Type, @{N='SizeGB';E={[math]::Round($_.Size/1GB,2)}} |
        Format-Table -AutoSize
} catch {
    Write-Host "    Unable to list disks cleanly: $($_.Exception.Message)"
}

Write-Host ""
Write-Host "[6] Manual Checklist Before Installing AuroraOS:"
Write-Host "    [ ] Full backup of personal data completed"
Write-Host "    [ ] BitLocker suspended + 48-digit recovery key saved offline"
Write-Host "    [ ] Windows Fast Startup disabled (and full shutdown performed)"
Write-Host "    [ ] Windows partition shrunk from Windows Disk Management (>= 35 GB free unallocated)"
Write-Host "    [ ] BIOS SATA Operation set to AHCI (check Dell BIOS; if RAID is currently used by Windows, switch safely first)"
Write-Host "    [ ] Calamares installer verified NOT to format the existing Windows EFI System Partition"
