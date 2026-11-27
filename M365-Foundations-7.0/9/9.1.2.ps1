# 9.1.2 Ensure External user invitations are restricted (Automated)
# E3 Level 1
# E5 Level 1

$AccessToken = Attend-Cis365AzureCli -Resource 'https://api.fabric.microsoft.com'

# Fetch tenant config
try {
    $Headers = @{Authorization = "Bearer $AccessToken"}
    $Uri = "https://api.fabric.microsoft.com/v1/admin/tenantsettings"
    $TenantSettings = Invoke-RestMethod -Method Get -Uri $Uri -Headers $Headers -ErrorAction Stop
} catch {
    switch ([int]$_.Exception.Response.StatusCode) {
        403 { Write-Host "** ERROR : Fabric access denied. Check Fabric Administrator role. **" }
        default { Write-Host "** ERROR : $($_.Exception.Message) **" }
    }
    return
} finally {
    Remove-Variable AccessToken, Headers -ErrorAction SilentlyContinue
}

# Audit the config
$Setting = @($TenantSettings.tenantSettings | Where-Object { $_.settingName -eq "ExternalSharingV2" })
if ($Setting.Count -eq 0) {
    $Setting = @($TenantSettings.tenantSettings | Where-Object { $_.title -eq "Users can invite guest users to collaborate through item sharing and permissions" })
}
if ($Setting.Count -ne 1 -or $Setting[0].enabled -isnot [bool]) {
    Write-Host "** ERROR : Setting missing, ambiguous or invalid. **"
    return
}
$Setting = $Setting[0]
$EnabledGroups = @($Setting.enabledSecurityGroups | Where-Object { $_.graphId -or $_.name })
$Audit = [PSCustomObject]@{
    SettingName           = $Setting.settingName
    Enabled               = $Setting.enabled
    EnabledSecurityGroups = ($EnabledGroups | ForEach-Object { $_.name }) -join ", "
    ExcludedSecurityGroups = ($Setting.excludedSecurityGroups | ForEach-Object { $_.name }) -join ", "
}
$Audit | Format-List

if ($Setting.enabled -eq $false) {
    Write-Host "** PASS : Setting is disabled. **"
} elseif ($EnabledGroups.Count -gt 0) {
    Write-Host "** PASS : Setting is restricted to specific security groups. **"
} else {
    Write-Host "** FAIL : Setting is not restricted. **"
}
