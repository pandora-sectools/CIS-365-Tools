# 1.3.4 Ensure 'User owned apps and services' is restricted (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Graph -Scopes "OrgSettings-AppsAndServices.Read.All"

$Uri = "https://graph.microsoft.com/beta/admin/appsAndServices/settings"
$AppsAndServicesStatus = Invoke-MgGraphRequest -Uri $Uri -ErrorAction Stop

$OfficeStoreEnabled = $AppsAndServicesStatus.isOfficeStoreEnabled
$AppAndServicesTrialEnabled = $AppsAndServicesStatus.isAppAndServicesTrialEnabled

Write-Host "`nisOfficeStoreEnabled: $OfficeStoreEnabled"
Write-Host "`nisAppAndServicesTrialEnabled: $AppAndServicesTrialEnabled"

if ($OfficeStoreEnabled -isnot [bool] -or $AppAndServicesTrialEnabled -isnot [bool]) {
    Write-Host "`n** ERROR : Unable to retrieve User owned apps and services settings. **"
    return
}

if ($OfficeStoreEnabled -or $AppAndServicesTrialEnabled) {
    Write-Host "`n** FAIL : Office Store or app and service trials are enabled. **"
} else {
    Write-Host "`n** PASS : Office Store and app and service trials are disabled. **"
}
