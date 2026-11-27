function Get-Cis365ExchangeConnection {
    param([switch]$Purview)

    Get-ConnectionInformation -ErrorAction Stop | Where-Object {
        [bool]$_.IsEopSession -eq $Purview.IsPresent
    }
}

function Connect-Cis365ExchangeOnline {
    param([string]$ConfigPath)

    Assert-Cis365InteractiveConnection 'Exchange Online'
    Import-Cis365ServiceModule -Name ExchangeOnlineManagement -ConfigPath $ConfigPath
    Connect-ExchangeOnline -ShowBanner:$false -ErrorAction Stop | Out-Null
}

function Attend-Cis365ExchangeOnline {
    Import-Cis365ServiceModule -Name ExchangeOnlineManagement
    $Connection = Get-Cis365ExchangeConnection | Where-Object {
        $_.State -eq 'Connected' -and $_.TokenStatus -eq 'Active'
    }
    if (-not $Connection) { Connect-Cis365ExchangeOnline }
}

function Disconnect-Cis365ExchangeOnline {
    Import-Cis365ServiceModule -Name ExchangeOnlineManagement
    $Ids = @(Get-Cis365ExchangeConnection | ForEach-Object ConnectionId)
    if ($Ids.Count) { Disconnect-ExchangeOnline -ConnectionId $Ids -Confirm:$false -ErrorAction Stop }
}
