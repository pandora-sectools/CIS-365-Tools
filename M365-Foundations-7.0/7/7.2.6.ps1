# 7.2.6 Ensure SharePoint external sharing is restricted (Automated)
# E3 Level 2
# E5 Level 2

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


# Organization-approved domains permitted for external sharing
$ApprovedDomains = @(
    "partner.example.com"
    "supplier.example.com"
)

$SPOTenant = Get-SPOTenant

$AllowedDomains = @(
    $SPOTenant.SharingAllowedDomainList -split '\s+' |
        Where-Object { $_ }
)

$UnapprovedDomains = @(
    $AllowedDomains |
        Where-Object { $_ -notin $ApprovedDomains }
)

$Audit = [PSCustomObject]@{
    SharingCapability            = $SPOTenant.SharingCapability
    SharingDomainRestrictionMode = $SPOTenant.SharingDomainRestrictionMode
    SharingAllowedDomainList     = $AllowedDomains -join ", "
    UnapprovedDomains            = $UnapprovedDomains -join ", "
}

$Audit | Format-List

if ($SPOTenant.SharingCapability -eq "Disabled") {
    Write-Host "** PASS : SharePoint external sharing is disabled. **"
}
elseif (
    $SPOTenant.SharingDomainRestrictionMode -eq "AllowList" -and
    $AllowedDomains.Count -gt 0 -and
    $UnapprovedDomains.Count -eq 0
) {
    Write-Host "** PASS : SharePoint external sharing is restricted to approved domains. **"
}
else {
    Write-Host "** FAIL : SharePoint external sharing is not correctly restricted. **"
}
