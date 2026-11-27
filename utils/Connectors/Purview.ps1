function Connect-Cis365Purview {
    param([string]$ConfigPath)

    Assert-Cis365InteractiveConnection 'Microsoft Purview'
    Import-Cis365ServiceModule -Name ExchangeOnlineManagement -ConfigPath $ConfigPath
    $Parameters = @{ ErrorAction = 'Stop' }
    if ((Get-Command Connect-IPPSSession -ErrorAction Stop).Parameters.ContainsKey('ShowBanner')) {
        $Parameters.ShowBanner = $false
    }
    Connect-IPPSSession @Parameters | Out-Null
}

function Attend-Cis365Purview {
    Import-Cis365ServiceModule -Name ExchangeOnlineManagement
    $Connection = Get-Cis365ExchangeConnection -Purview | Where-Object {
        $_.State -eq 'Connected' -and $_.TokenStatus -eq 'Active'
    }
    if (-not $Connection) { Connect-Cis365Purview }
}

function Disconnect-Cis365Purview {
    Import-Cis365ServiceModule -Name ExchangeOnlineManagement
    $Ids = @(Get-Cis365ExchangeConnection -Purview | ForEach-Object ConnectionId)
    if ($Ids.Count) { Disconnect-ExchangeOnline -ConnectionId $Ids -Confirm:$false -ErrorAction Stop }
}
