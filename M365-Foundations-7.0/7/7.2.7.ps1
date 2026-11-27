# 7.2.7 Ensure link sharing is restricted in SharePoint and OneDrive (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$PassStatus = @(
    "Direct"
    "Internal"
)

$SPOTenant = Get-SPOTenant
Write-Host "SPOTenant.DefaultSharingLinkType: $($SPOTenant.DefaultSharingLinkType)"

if ($PassStatus -contains $SPOTenant.DefaultSharingLinkType) {
    Write-Host "** PASS : Default sharing links are restricted. **"
} else {
    Write-Host "** FAIL : Default sharing links are not restricted. **"
}
