# 7.2.8 Ensure external sharing is restricted by security group (Automated)
# E3 Level 2
# E5 Level 2

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$SPOTenant = Get-SPOTenant

$SecurityGroups = @(
    $SPOTenant.WhoCanShareAuthenticatedGuestAllowList
)

$Audit = [PSCustomObject]@{
    SharingCapability                         = $SPOTenant.SharingCapability
    WhoCanShareAuthenticatedGuestAllowList    = $SecurityGroups -join ", "
}

$Audit | Format-List

if ($SPOTenant.SharingCapability -eq "Disabled") {
    Write-Host "** PASS : External sharing is disabled. **"
}
elseif ($SecurityGroups.Count -gt 0) {
    Write-Host "** PASS : External sharing is restricted by security group. **"
}
else {
    Write-Host "** FAIL : External sharing is not restricted by security group. **"
}
