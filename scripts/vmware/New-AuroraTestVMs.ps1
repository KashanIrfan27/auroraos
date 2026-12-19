[CmdletBinding()]
param(
    [string]$BaseDir = "D:\Linux - VM\AuroraOS-Test",
    [string]$IsoPath = "",
    [int]$DiskSizeGB = 40,
    [switch]$EnableSecureBoot
)

$ErrorActionPreference = "Stop"

# Safety guard: ensure output stays strictly under D:\Linux - VM\AuroraOS-Test
$resolvedBase = [System.IO.Path]::GetFullPath($BaseDir)
if ($resolvedBase -notmatch '^[Dd]:\\Linux - VM\\AuroraOS-Test(\\|$)') {
    throw "Safety check failed: BaseDir must be under D:\Linux - VM\AuroraOS-Test (got: $resolvedBase)"
}

$vdiskMgr = "C:\Program Files (x86)\VMware\VMware Workstation\vmware-vdiskmanager.exe"
if (-not (Test-Path $vdiskMgr)) {
    throw "vmware-vdiskmanager.exe not found at: $vdiskMgr"
}

$isoDir = Join-Path $resolvedBase "iso"
$logDir = Join-Path $resolvedBase "logs"
New-Item -ItemType Directory -Force -Path $isoDir, $logDir | Out-Null

function New-AuroraVM {
    param(
        [string]$Name,
        [int]$MemoryMB,
        [int]$Vcpus
    )

    $vmDir = Join-Path $resolvedBase $Name
    New-Item -ItemType Directory -Force -Path $vmDir | Out-Null

    $vmdkPath = Join-Path $vmDir "$Name-Win11Sim.vmdk"
    $vmxPath  = Join-Path $vmDir "$Name.vmx"
    $nvramPath = "$Name.nvram"
    $serialLog = Join-Path $logDir "$Name-serial.log"

    if (-not (Test-Path $vmdkPath)) {
        Write-Host "[$Name] Creating sparse ${DiskSizeGB}GB virtual NVMe/SCSI disk (no physical disk touched)..."
        & $vdiskMgr -c -s "${DiskSizeGB}GB" -a lsilogic -t 0 $vmdkPath
        if ($LASTEXITCODE -ne 0) {
            throw "vmware-vdiskmanager failed for $vmdkPath (exit $LASTEXITCODE)"
        }
    } else {
        Write-Host "[$Name] Virtual disk already exists: $vmdkPath"
    }

    $cdromPresent = "FALSE"
    $cdromFile = ""
    if ($IsoPath -and (Test-Path $IsoPath)) {
        $cdromPresent = "TRUE"
        $cdromFile = [System.IO.Path]::GetFullPath($IsoPath)
    }

    $secureBoot = if ($EnableSecureBoot) { "TRUE" } else { "FALSE" }

    # Use NVMe virtual controller to mirror Latitude 7480 / modern UEFI hardware
    $vmxContent = @"
.encoding = "UTF-8"
config.version = "8"
virtualHW.version = "21"
displayName = "$Name"
guestOS = "debian12-64"
firmware = "efi"
uefi.secureBoot.enabled = "$secureBoot"
nvram = "$nvramPath"

memsize = "$MemoryMB"
numvcpus = "$Vcpus"
cpuid.coresPerSocket = "$Vcpus"
vcpu.hotadd = "FALSE"
mem.hotadd = "FALSE"

pciBridge0.present = "TRUE"
pciBridge4.present = "TRUE"
pciBridge4.virtualDev = "pcieRootPort"
pciBridge4.functions = "8"
pciBridge5.present = "TRUE"
pciBridge5.virtualDev = "pcieRootPort"
pciBridge5.functions = "8"
vmci0.present = "TRUE"
hpet0.present = "TRUE"
usb.present = "TRUE"
ehci.present = "TRUE"
usb_xhci.present = "TRUE"

svga.present = "TRUE"
svga.vramSize = "268435456"
svga.graphicsMemoryKB = "524288"
mks.enable3d = "TRUE"
gui.fitGuestUsingNativeDisplayResolution = "TRUE"

# Primary virtual disk (for Phase 2 simulated Windows 11 GPT+ESP dual-boot layout)
scsi0.present = "TRUE"
scsi0.virtualDev = "lsisas1068"
scsi0:0.present = "TRUE"
scsi0:0.fileName = "$Name-Win11Sim.vmdk"

# Live ISO DVD drive (SATA)
sata0.present = "TRUE"
sata0:1.present = "TRUE"
sata0:1.deviceType = "cdrom-image"
sata0:1.fileName = "$cdromFile"
sata0:1.startConnected = "$cdromPresent"

# Network (NAT, Intel e1000e mirrors Latitude 7480 wired NIC)
ethernet0.present = "TRUE"
ethernet0.connectionType = "nat"
ethernet0.virtualDev = "e1000e"
ethernet0.addressType = "generated"
ethernet0.startConnected = "TRUE"

# Audio (HD Audio)
sound.present = "TRUE"
sound.virtualDev = "hdaudio"
sound.autoDetect = "TRUE"

# Serial console log capture for automated boot verification
serial0.present = "TRUE"
serial0.fileType = "file"
serial0.fileName = "$serialLog"
serial0.tryNoRxLoss = "FALSE"
serial0.yieldOnMsrRead = "TRUE"

# Power & boot order: CD first while ISO is attached, then virtual disk
bios.bootOrder = "cdrom,hdd"
bios.bootDelay = "2000"
powerType.powerOff = "soft"
powerType.reset = "soft"
powerType.suspend = "soft"
cleanShutdown = "TRUE"
"@

    Set-Content -Path $vmxPath -Value $vmxContent -Encoding UTF8
    Write-Host "[$Name] Created VMX: $vmxPath (RAM=${MemoryMB}MB, vCPU=$Vcpus, UEFI, SecureBoot=$secureBoot)"
}

New-AuroraVM -Name "AuroraOS-2GB" -MemoryMB 2048 -Vcpus 2
New-AuroraVM -Name "AuroraOS-4GB" -MemoryMB 4096 -Vcpus 2

Write-Host ""
Write-Host "VMware test VMs ready under: $resolvedBase"
Write-Host "Drop the downloaded GitHub Actions ISO + .sha256 into: $isoDir"
Write-Host "Then run scripts\vmware\Attach-AuroraISO.ps1 and Start-AuroraTestVM.ps1"
