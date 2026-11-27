#Requires -Version 7.4

[CmdletBinding()]
param(
    [string]$TenantId,

    [string]$ConfigPath = (
        Join-Path $PSScriptRoot '../PSModules/PSModules.json'
    )
)

$ErrorActionPreference = 'Stop'

Import-Module (Join-Path $PSScriptRoot '../../CIS-365-Tools.psm1') -Global -DisableNameChecking -ErrorAction Stop

# ============================================================
# Configuration
# ============================================================

write_info "Loading module configuration: $ConfigPath"

if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
    throw "Configuration file not found: $ConfigPath"
}

$Config = Get-Content -LiteralPath $ConfigPath -Raw |
    ConvertFrom-Json -AsHashtable

if (-not $Config.modules) {
    throw "No modules defined in $ConfigPath"
}

$Results = [System.Collections.Generic.List[object]]::new()

# ============================================================
# Service connection helper
# ============================================================

function Invoke-ServiceConnection {
    param(
        [Parameter(Mandatory)]
        [string]$Name,

        [Parameter(Mandatory)]
        [scriptblock]$Action
    )

    write_info "Connecting to $Name..."

    try {
        & $Action

        $Results.Add([PSCustomObject]@{
            Service = $Name
            Status  = 'Connected'
            Error   = $null
        })

        write_info "Connected to $Name"
    }
    catch {
        $Results.Add([PSCustomObject]@{
            Service = $Name
            Status  = 'Failed'
            Error   = $_.Exception.Message
        })

        write_warn "Failed to connect to $Name"
        write_warn $_.Exception.Message
    }
}

# Connect to services

Invoke-ServiceConnection -Name 'Azure CLI' -Action {
    Connect-Cis365AzureCli -TenantId $TenantId
}

Invoke-ServiceConnection -Name 'Exchange Online' -Action {
    Connect-Cis365ExchangeOnline -ConfigPath $ConfigPath
}

Invoke-ServiceConnection -Name 'Microsoft Purview' -Action {
    Connect-Cis365Purview -ConfigPath $ConfigPath
}

Invoke-ServiceConnection -Name 'Microsoft Teams' -Action {
    Connect-Cis365Teams -TenantId $TenantId -ConfigPath $ConfigPath
}

Invoke-ServiceConnection -Name 'Microsoft Graph' -Action {
    Connect-Cis365Graph -TenantId $TenantId -ConfigPath $ConfigPath
}

# ============================================================
# Connection summary
# ============================================================

$Connected = @(
    $Results | Where-Object Status -eq 'Connected'
).Count

$Failed = @(
    $Results | Where-Object Status -eq 'Failed'
).Count

write_info "Connection summary"

$Results |
    Format-Table Service, Status, Error -AutoSize -Wrap |
    Out-Host

write_info "Connected: $Connected"

if ($Failed -gt 0) {
    write_warn "Failed: $Failed"
}
else {
    write_info "Failed: 0"
}

write_info "Authenticated sessions remain open."
