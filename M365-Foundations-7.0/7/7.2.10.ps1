# 7.2.10 Ensure reauthentication with verification code is restricted (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$SPOTenant = Get-SPOTenant

$Audit = [PSCustomObject]@{
    EmailAttestationRequired   = $SPOTenant.EmailAttestationRequired
    EmailAttestationReAuthDays = $SPOTenant.EmailAttestationReAuthDays
}

$Audit | Format-List

if (
    $SPOTenant.EmailAttestationRequired -eq $true -and
    $SPOTenant.EmailAttestationReAuthDays -le 15
) {
    Write-Host "** PASS : Reauthentication with verification code is restricted. **"
} else {
    Write-Host "** FAIL : Reauthentication with verification code is not correctly restricted. **"
}
