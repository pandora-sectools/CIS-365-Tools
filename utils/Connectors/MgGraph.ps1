$script:Cis365DefaultGraphScopes = @(
    'Application.Read.All'
    'Organization.Read.All'
    'Directory.Read.All'
    'Policy.Read.All'
    'Domain.Read.All'
    'User.Read.All'
    'Group.Read.All'
    'AuditLog.Read.All'
    'AccessReview.Read.All'
    'RoleManagement.Read.Directory'
    'RoleManagementPolicy.Read.Directory'
    'UserAuthenticationMethod.Read.All'
    'OrgSettings-Forms.Read.All'
    'OrgSettings-AppsAndServices.Read.All'
    'DeviceManagementConfiguration.Read.All'
    'DeviceManagementManagedDevices.Read.All'
    'DeviceManagementServiceConfig.Read.All'
    'RoleAssignmentSchedule.Read.Directory'
    'OnPremDirectorySynchronization.Read.All'
)

function Connect-Cis365Graph {
    [CmdletBinding()]
    param(
        [string[]]$Scopes,
        [string]$TenantId,
        [string]$ClientId,
        [string]$CertificateThumbprint,
        [string]$ConfigPath
    )

    if (-not $CertificateThumbprint) { Assert-Cis365InteractiveConnection 'Microsoft Graph' }
    Import-Cis365ServiceModule -Name Microsoft.Graph.Authentication -ConfigPath $ConfigPath
    $Parameters = @{ ContextScope = 'Process'; NoWelcome = $true; ErrorAction = 'Stop' }
    if ($TenantId) { $Parameters.TenantId = $TenantId }
    if ($ClientId) { $Parameters.ClientId = $ClientId }
    if ($CertificateThumbprint) {
        $Parameters.CertificateThumbprint = $CertificateThumbprint
    }
    else {
        $Parameters.Scopes = if ($Scopes) { $Scopes } else { $script:Cis365DefaultGraphScopes }
    }
    Connect-MgGraph @Parameters | Out-Null
}

function Attend-Cis365Graph {
    [CmdletBinding()]
    param(
        [string[]]$Scopes,
        [string]$TenantId,
        [string]$ClientId,
        [string]$CertificateThumbprint
    )

    Import-Cis365ServiceModule -Name Microsoft.Graph.Authentication
    try { $Context = Get-MgContext -ErrorAction Stop }
    catch { $Context = $null }
    if ($CertificateThumbprint) {
        if ($Context -and $Context.AuthType -eq 'AppOnly' -and
            $Context.TenantId -eq $TenantId -and $Context.ClientId -eq $ClientId -and
            $Context.CertificateThumbprint -eq $CertificateThumbprint) {
            return
        }
        Connect-Cis365Graph -TenantId $TenantId -ClientId $ClientId -CertificateThumbprint $CertificateThumbprint
        return
    }

    if (-not $Scopes) { $Scopes = $script:Cis365DefaultGraphScopes }
    if ($Context -and $Context.AuthType -eq 'Delegated' -and
        (-not $TenantId -or $Context.TenantId -eq $TenantId) -and
        (-not $ClientId -or $Context.ClientId -eq $ClientId)) {
        if (-not ($Scopes | Where-Object { $_ -notin $Context.Scopes })) { return }
        $Scopes = @($Scopes + $Context.Scopes | Sort-Object -Unique)
        $TenantId = $Context.TenantId
        $ClientId = $Context.ClientId
    }
    Connect-Cis365Graph -Scopes $Scopes -TenantId $TenantId -ClientId $ClientId
    $Context = Get-MgContext -ErrorAction Stop
    if (-not $Context -or $Context.AuthType -ne 'Delegated' -or
        ($TenantId -and $Context.TenantId -ne $TenantId) -or
        ($ClientId -and $Context.ClientId -ne $ClientId) -or
        ($Scopes | Where-Object { $_ -notin $Context.Scopes })) {
        throw 'Microsoft Graph did not return the requested delegated session and scopes.'
    }
}

function Disconnect-Cis365Graph {
    Import-Cis365ServiceModule -Name Microsoft.Graph.Authentication
    if (Get-MgContext -ErrorAction Stop) { Disconnect-MgGraph -ErrorAction Stop | Out-Null }
}
