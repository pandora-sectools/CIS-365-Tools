# 5.1.2.2 Ensure users cannot register applications (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Graph -Scopes "Policy.Read.All"

$UserAppRegistrationStatus = $(Get-MgPolicyAuthorizationPolicy).DefaultUserRolePermissions
$UserAppRegistrationStatus | Format-List AllowedToCreateApps

if ($UserAppRegistrationStatus.AllowedToCreateApps) {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
