<#
.SYNOPSIS
    Generalized Step 3: Apply machine-level (HKLM) policy or configuration keys
    designed to persist across application updates.

.NOTES
    Replace all <PLACEHOLDER_...> values with your target registry path and values.
#>

[CmdletBinding()]
param(
    [string]$PolicyRootPath = "<PLACEHOLDER_HKLM_POLICY_PATH>",
    [string]$SubKeyName = "<PLACEHOLDER_OPTIONAL_SUBKEY_OR_EMPTY>"
)

$ErrorActionPreference = "Stop"

if ($PolicyRootPath -like "<PLACEHOLDER_*") {
    throw "Set -PolicyRootPath (or replace <PLACEHOLDER_HKLM_POLICY_PATH>) before running."
}

New-Item -Path $PolicyRootPath -Force | Out-Null

$TargetPath = if (-not [string]::IsNullOrWhiteSpace($SubKeyName) -and ($SubKeyName -notlike "<PLACEHOLDER_*")) {
    $p = Join-Path -Path $PolicyRootPath -ChildPath $SubKeyName
    New-Item -Path $p -Force | Out-Null
    $p
} else {
    $PolicyRootPath
}

# Example policy DWORD entries — replace names and values as needed
# New-ItemProperty -Path $TargetPath -Name "<PLACEHOLDER_DWORD_NAME_1>" -Value 1 -PropertyType DWord -Force | Out-Null
# New-ItemProperty -Path $TargetPath -Name "<PLACEHOLDER_DWORD_NAME_2>" -Value 0 -PropertyType DWord -Force | Out-Null

Write-Output "Policy keys applied under $TargetPath."
