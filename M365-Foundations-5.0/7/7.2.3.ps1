# 7.2.3 Ensure external content sharing is restricted (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$PassStatus = @(
    "ExternalUserSharingOnly"
    "ExistingExternalUserSharingOnly"
    "Disabled"
)

$SPOTenant = Get-SPOTenant
Write-Host "SPOTenant.SharingCapability: $($SPOTenant.SharingCapability)"

if ($PassStatus -contains $SPOTenant.SharingCapability) {
    Write-Host "** PASS : External content sharing is restricted. **"
} else {
    Write-Host "** FAIL : External content sharing is not restricted. **"
}
