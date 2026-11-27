# 7.2.11 Ensure the SharePoint default sharing link permission is set (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$SPOTenant = Get-SPOTenant
Write-Host "SPOTenant.DefaultLinkPermission: $($SPOTenant.DefaultLinkPermission)"

if ($SPOTenant.DefaultLinkPermission -eq "View") {
    Write-Host "** PASS : The default sharing link permission is set to View. **"
} else {
    Write-Host "** FAIL : The default sharing link permission is not set to View. **"
}
