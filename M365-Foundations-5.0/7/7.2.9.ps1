# 7.2.9 Ensure guest access to a site or OneDrive will expire automatically (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$SPOTenant = Get-SPOTenant

$Audit = [PSCustomObject]@{
    ExternalUserExpirationRequired = $SPOTenant.ExternalUserExpirationRequired
    ExternalUserExpireInDays       = $SPOTenant.ExternalUserExpireInDays
}

$Audit | Format-List

if (
    $SPOTenant.ExternalUserExpirationRequired -eq $true -and
    $SPOTenant.ExternalUserExpireInDays -le 30
) {
    Write-Host "** PASS : Guest access expires automatically within 30 days. **"
} else {
    Write-Host "** FAIL : Guest access expiration is not correctly configured. **"
}
