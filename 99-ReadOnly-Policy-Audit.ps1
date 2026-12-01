<#
.SYNOPSIS
    Read-only script to inspect registry keys/values across one or more servers
    without modifying any settings.

.NOTES
    Safe for read-only inspection; makes no registry changes.
#>

[CmdletBinding()]
param(
    [string[]]$Servers = @("<PLACEHOLDER_SERVER_1>", "<PLACEHOLDER_SERVER_2>"),
    [string[]]$RegistryPaths = @(
        "<PLACEHOLDER_REGISTRY_PATH_1>",
        "<PLACEHOLDER_REGISTRY_PATH_2>"
    )
)

$ReadOnlyBlock = {
    param($Paths)
    foreach ($Path in $Paths) {
        if ($Path -like "<PLACEHOLDER_*") { continue }
        if (Test-Path -LiteralPath $Path) {
            $Item = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
            $Props = Get-ItemProperty -LiteralPath $Path -ErrorAction SilentlyContinue
            foreach ($PropName in $Item.Property) {
                [PSCustomObject]@{
                    ComputerName = $env:COMPUTERNAME
                    RegistryPath = $Path
                    ValueName    = $PropName
                    ValueData    = $Props.$PropName
                    ValueType    = $Item.GetValueKind($PropName)
                }
            }
        }
        else {
            [PSCustomObject]@{
                ComputerName = $env:COMPUTERNAME
                RegistryPath = $Path
                ValueName    = "<Path Not Found>"
                ValueData    = $null
                ValueType    = $null
            }
        }
    }
}

foreach ($Server in $Servers) {
    if ($Server -like "<PLACEHOLDER_*") { continue }
    if ($Server -ieq $env:COMPUTERNAME) {
        & $ReadOnlyBlock -Paths $RegistryPaths | Format-Table -AutoSize
    }
    else {
        try {
            Invoke-Command -ComputerName $Server -ScriptBlock $ReadOnlyBlock -ArgumentList (,$RegistryPaths) -ErrorAction Stop | Format-Table -AutoSize
        }
        catch {
            Write-Warning "Failed to query ${Server}: $($_.Exception.Message)"
        }
    }
}
