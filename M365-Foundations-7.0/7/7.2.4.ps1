# 7.2.4 Ensure OneDrive content sharing is restricted (Automated)
# E3 Level 2
# E5 Level 2

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$SPOTenant = Get-SPOTenant
Write-Host "SPOTenant.OneDriveSharingCapability: $($SPOTenant.OneDriveSharingCapability)"

if ($SPOTenant.OneDriveSharingCapability -eq "Disabled") {
    Write-Host "** PASS : OneDrive content sharing is restricted. **"
} else {
    Write-Host "** FAIL : OneDrive content sharing is not restricted. **"
}
