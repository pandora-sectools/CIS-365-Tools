# 5.1.4.5 Ensure Local Administrator Password Solution is enabled (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Graph -Scopes "Policy.Read.All"

$DeviceRegistrationPolicy = Invoke-MgGraphRequest `
    -Method GET `
    -Uri "https://graph.microsoft.com/v1.0/policies/deviceRegistrationPolicy"

$AzureADJoin = $DeviceRegistrationPolicy.localAdminPassword
Write-Host "`nLocalAdminPassword Enabled: $($AzureADJoin.isEnabled)"

if ($AzureADJoin.isEnabled -eq $true) {
    Write-Host "`n** PASS **"
} else {
    Write-Host "`n** FAIL **"
}
