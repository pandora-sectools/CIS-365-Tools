# 4.1 Ensure devices without a compliance policy are marked 'not compliant' (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Graph -Scopes "DeviceManagementConfiguration.Read.All"

$URI = "https://graph.microsoft.com/v1.0/deviceManagement/settings"
$DeviceManagementSettings = Invoke-MgGraphRequest -Method GET -Uri $URI
Write-Host "DeviceManagement.secureByDefault: $($DeviceManagementSettings.secureByDefault)"

if ($DeviceManagementSettings.secureByDefault -eq $true) {
    Write-Host "** PASS **"
} else {
    Write-Host "** FAIL **"
}
