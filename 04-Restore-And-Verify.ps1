<#
.SYNOPSIS
    Generalized Step 4: Restore RDS to Execute Mode and verify installation/policy state.

.NOTES
    Replace all <PLACEHOLDER_...> values before use.
#>

[CmdletBinding()]
param(
    [string]$ExpectedVersion = "<PLACEHOLDER_TARGET_VERSION>",
    [string]$TargetProductCode = "<PLACEHOLDER_MSI_PRODUCT_CODE_GUID>",
    [string]$PolicyPath = "<PLACEHOLDER_HKLM_POLICY_PATH>"
)

$ErrorActionPreference = "Stop"

# Restore RDS to Execute Mode on server OS
$OsInfo = Get-CimInstance -ClassName Win32_OperatingSystem
if ($OsInfo.ProductType -ne 1) {
    & change.exe user /execute | Out-Null
    Write-Output "RDS restored to Execute Mode."
}

if ($PolicyPath -notlike "<PLACEHOLDER_*" -and (-not (Test-Path -LiteralPath $PolicyPath))) {
    throw "Expected policy path not found: $PolicyPath"
}

if ($TargetProductCode -notlike "<PLACEHOLDER_*" -and ($ExpectedVersion -notlike "<PLACEHOLDER_*")) {
    $RegEntry = Get-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\$TargetProductCode" -ErrorAction SilentlyContinue
    if (-not $RegEntry -or $RegEntry.DisplayVersion -ne $ExpectedVersion) {
        throw "Version check failed. Expected '$ExpectedVersion', found '$($RegEntry.DisplayVersion)'."
    }
    Write-Output "Verified $($RegEntry.DisplayName) version $($RegEntry.DisplayVersion)."
}

Write-Output "Step 4 verification completed."
