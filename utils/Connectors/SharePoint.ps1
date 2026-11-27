$script:Cis365SharePointUrl = $null

function Connect-Cis365SharePoint {
    param([string]$Url)

    Assert-Cis365InteractiveConnection 'SharePoint Online'
    Import-Cis365ServiceModule -Name Microsoft.Online.SharePoint.PowerShell
    if (-not $Url) {
        Attend-Cis365ExchangeOnline
        $Domain = Get-AcceptedDomain -ErrorAction Stop |
            Where-Object { $_.DomainName -like '*.onmicrosoft.com' -and -not $_.IsCoExistenceDomain } |
            Select-Object -First 1 -ExpandProperty DomainName
        if (-not $Domain) { throw 'Cannot determine the SharePoint admin URL. Supply -Url when connecting.' }
        $Tenant = $Domain.ToString().Split('.')[0]
        $Url = "https://$Tenant-admin.sharepoint.com"
    }
    Connect-SPOService -Url $Url -UseSystemBrowser $true -ErrorAction Stop
    $script:Cis365SharePointUrl = $Url
}

function Attend-Cis365SharePoint {
    Import-Cis365ServiceModule -Name Microsoft.Online.SharePoint.PowerShell
    try {
        Get-SPOTenant -ErrorAction Stop | Out-Null
    }
    catch {
        Connect-Cis365SharePoint -Url $script:Cis365SharePointUrl
    }
}

function Disconnect-Cis365SharePoint {
    Import-Cis365ServiceModule -Name Microsoft.Online.SharePoint.PowerShell
    Disconnect-SPOService -ErrorAction Stop
    $script:Cis365SharePointUrl = $null
}
