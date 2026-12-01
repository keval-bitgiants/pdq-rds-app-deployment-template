<#
.SYNOPSIS
    Generalized Step 1: Check current state, optionally switch RDS to Install Mode,
    and remove older/conflicting installations when needed.

.NOTES
    Replace all <PLACEHOLDER_...> values before use.
    Test thoroughly on a test device before deploying to RDS servers.
#>

[CmdletBinding()]
param(
    [string]$TargetVersion = "<PLACEHOLDER_TARGET_VERSION>",
    [string]$TargetProductCode = "<PLACEHOLDER_MSI_PRODUCT_CODE_GUID>",
    [string]$AppNamePattern = "<PLACEHOLDER_APP_DISPLAY_NAME_REGEX>",
    [string]$ExpectedExePath = "<PLACEHOLDER_EXPECTED_EXE_PATH>",
    [string]$PolicyPath = "<PLACEHOLDER_HKLM_POLICY_PATH>",
    [string[]]$ProcessesToStop = @("<PLACEHOLDER_PROCESS_1>", "<PLACEHOLDER_PROCESS_2>")
)

$ErrorActionPreference = "Stop"

# Optional state check: skip removal/reinstall if already at target state
$ExeExists = if ($ExpectedExePath -notlike "<PLACEHOLDER_*") { Test-Path -LiteralPath $ExpectedExePath } else { $false }
$PolicyExists = if ($PolicyPath -notlike "<PLACEHOLDER_*") { Test-Path -LiteralPath $PolicyPath } else { $false }

$UninstallPaths = @(
    "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
    "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$MatchingApps = @()
if ($AppNamePattern -notlike "<PLACEHOLDER_*") {
    $MatchingApps = @(Get-ItemProperty -Path $UninstallPaths -ErrorAction SilentlyContinue | Where-Object {
        $_.DisplayName -match $AppNamePattern -and $_.PSChildName -match "^\{[A-F0-9-]+\}$"
    })
}

$AlreadyCompliant = ($MatchingApps.Count -eq 1) -and
                    ($TargetProductCode -notlike "<PLACEHOLDER_*") -and
                    ($MatchingApps[0].PSChildName -ieq $TargetProductCode) -and
                    ($MatchingApps[0].DisplayVersion -eq $TargetVersion) -and
                    $ExeExists -and
                    $PolicyExists

if ($AlreadyCompliant) {
    Write-Output "Target version $TargetVersion and policy path already present. Skipping removal."
    exit 0
}

# Stop active processes to avoid file locks
foreach ($ProcName in $ProcessesToStop) {
    if ($ProcName -notlike "<PLACEHOLDER_*") {
        Get-Process -Name $ProcName -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    }
}

# Switch Windows Server RDS session host to Install Mode (Workstation ProductType is typically 1)
$OsInfo = Get-CimInstance -ClassName Win32_OperatingSystem
if ($OsInfo.ProductType -ne 1) {
    Write-Output "Server OS detected. Switching RDS to Install Mode..."
    & change.exe user /install | Out-Null
}

# Uninstall older or conflicting MSI entries
foreach ($App in $MatchingApps) {
    if ($App.PSChildName -ieq $TargetProductCode -and $App.DisplayVersion -eq $TargetVersion) {
        continue
    }
    Write-Output "Removing $($App.DisplayName) ($($App.DisplayVersion)) [$($App.PSChildName)]..."
    $MsiArgs = "/x `"$($App.PSChildName)`" /qn /norestart"
    $Proc = Start-Process -FilePath "msiexec.exe" -ArgumentList $MsiArgs -Wait -PassThru
    if ($Proc.ExitCode -notin @(0, 1605, 3010)) {
        throw "Uninstall failed for $($App.DisplayName) with exit code $($Proc.ExitCode)"
    }
}

Write-Output "Step 1 completed."
