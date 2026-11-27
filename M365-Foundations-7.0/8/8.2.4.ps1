# 8.2.4 Ensure the organization cannot communicate with accounts in trial Teams tenants (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Teams

$TrialComsStatus = Get-CsTenantFederationConfiguration -Identity Global 
$TrialComsStatus | Format-List ExternalAccessWithTrialTenants

if ($TrialComsStatus.ExternalAccessWithTrialTenants -ne "Blocked") {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
