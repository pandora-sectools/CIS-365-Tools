$script:Cis365TeamsTenantId = $null

function Connect-Cis365Teams {
    param([string]$TenantId, [string]$ConfigPath)

    Assert-Cis365InteractiveConnection 'Microsoft Teams'
    Import-Cis365ServiceModule -Name MicrosoftTeams -ConfigPath $ConfigPath
    $Parameters = @{ ErrorAction = 'Stop' }
    if ($TenantId) { $Parameters.TenantId = $TenantId }
    Connect-MicrosoftTeams @Parameters | Out-Null
    $script:Cis365TeamsTenantId = $TenantId
}

function Attend-Cis365Teams {
    Import-Cis365ServiceModule -Name MicrosoftTeams
    try {
        Get-CsTenant -ErrorAction Stop | Out-Null
    }
    catch {
        Connect-Cis365Teams -TenantId $script:Cis365TeamsTenantId
    }
}

function Disconnect-Cis365Teams {
    Import-Cis365ServiceModule -Name MicrosoftTeams
    Disconnect-MicrosoftTeams -ErrorAction Stop | Out-Null
    $script:Cis365TeamsTenantId = $null
}
