# Check Secure Boot Status with fallback
try {
    $SecureBoot = if ((Get-CimInstance -ClassName Win32_ComputerSystem).SecureBoot -eq "On") { "Enabled" } else { "Disabled or Not Supported" }
} catch { $SecureBoot = "Disabled or Not Supported" }

# Check Antivirus Status (Windows Defender)
try {
    $Defender = (Get-MpComputerStatus).AMServiceEnabled
    $AntivirusStatus = if ($Defender -eq $true) { "Enabled" } else { "Disabled" }
} catch { $AntivirusStatus = "Disabled" }

# Check Firewall Status for all profiles
try {
    $FirewallProfiles = Get-NetFirewallProfile | Where-Object { $_.Enabled -eq $true }
    $FirewallStatus = if ($FirewallProfiles) { "Enabled" } else { "Disabled" }
} catch { $FirewallStatus = "Disabled" }

# Check Reputation-based Protection
try {
    $RepProtection = (Get-MpPreference).EnableControlledFolderAccess
    $RepProtectionStatus = if ($RepProtection -eq $true) { "Enabled" } else { "Disabled" }
} catch { $RepProtectionStatus = "Disabled" }

# Check Exploit Protection Settings
try {
    $ExploitProtection = Get-ProcessMitigation -System
    $ExploitProtectionStatus = if ($ExploitProtection.Count -gt 0) { "Enabled" } else { "Disabled" }
} catch { $ExploitProtectionStatus = "Disabled" }

# Check Kernel Isolation
try {
    $KernelIsolation = (Get-CimInstance -Namespace root/Microsoft/Windows/DeviceGuard -ClassName Win32_DeviceGuard).VirtualizationBasedSecurityStatus
    $KernelIsolationStatus = if ($KernelIsolation -eq 1) { "Enabled" } else { "Disabled" }
} catch { $KernelIsolationStatus = "Disabled" }

# Check Defender Services
try {
    $DefenderService = (Get-Service -Name WinDefend).Status
    $DefenderServiceStatus = if ($DefenderService -eq "Running") { "Running" } else { "Stopped" }
} catch { $DefenderServiceStatus = "Stopped" }

# Check Hyper-V Status
try {
    $HyperV = (Get-WindowsOptionalFeature -Online | Where-Object { $_.FeatureName -like "*Hyper-V*" }).State
    $HyperVStatus = if ($HyperV -eq "Enabled") { "Enabled" } else { "Disabled" }
} catch { $HyperVStatus = "Disabled" }

# Check UAC Status
try {
    $UAC = (Get-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Policies\System" -Name EnableLUA -ErrorAction SilentlyContinue).EnableLUA
    $UACStatus = if ($UAC -eq 1) { "Enabled" } else { "Disabled" }
} catch { $UACStatus = "Disabled" }

# Check TPM Status with version
try {
    $TPM = Get-Tpm
    $TPMStatus = if ($TPM.TpmPresent -eq $true) { "Enabled" } else { "Not Present or Disabled" }
} catch { $TPMStatus = "Not Present or Disabled" }

# Check BIOS Mode
try {
    $BIOSMode = (Get-CimInstance -ClassName Win32_ComputerSystem).PCSystemType
    $BIOSModeStatus = if ($BIOSMode -eq 0) { "Legacy" } else { "UEFI" }
} catch { $BIOSModeStatus = "Legacy" }

# Output to file
$Output = @"
Secure Boot Status: $SecureBoot
Antivirus Status (Windows Defender): $AntivirusStatus
Firewall Status: $FirewallStatus
Reputation-based Protection: $RepProtectionStatus
Exploit Protection Settings: $ExploitProtectionStatus
Kernel Isolation: $KernelIsolationStatus
Defender Services: $DefenderServiceStatus
Hyper-V Status: $HyperVStatus
UAC Status: $UACStatus
TPM Status: $TPMStatus
BIOS Mode: $BIOSModeStatus
"@
$Output | Out-File -Encoding ASCII "$PSScriptRoot\temp.txt"