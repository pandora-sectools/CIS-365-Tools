# 5.1.4.3 Ensure the GA role is not added as a local administrator during Entra join (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Graph -Scopes "Policy.Read.All"

$DeviceRegistrationPolicy = Invoke-MgGraphRequest `
    -Method GET `
    -Uri "https://graph.microsoft.com/beta/policies/deviceRegistrationPolicy"

$AzureADJoin = $DeviceRegistrationPolicy.azureADJoin
Write-Host "`nenableGlobalAdmins: $($azureADJoin.localAdmins.enableGlobalAdmins)"

if ($azureADJoin.localAdmins.enableGlobalAdmins) {
    Write-Host "`n** FAIL **"
} else {
    Write-Host "`n** PASS **"
}
