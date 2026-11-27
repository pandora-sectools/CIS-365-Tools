# 9.1.1 Ensure guest user access is restricted (Automated)
# E3 Level 1
# E5 Level 1

$AccessToken = Attend-Cis365AzureCli -Resource 'https://api.fabric.microsoft.com'

try {
    $Headers = @{Authorization = "Bearer $($AccessToken)"}
    $Uri = "https://api.fabric.microsoft.com/v1/admin/tenantsettings"
    $TenantSettings = Invoke-RestMethod -Method Get -Uri $Uri -Headers $Headers -ErrorAction Stop
} catch {
    switch ($_.Exception.Response.StatusCode.value__) {
        403 {Write-Host "** FAIL : Fabric Access is denied. (need Fabric admin?) **"}
    } return
}

# Audit the config
$GuestAccess = $TenantSettings.tenantSettings |
    Where-Object { $_.settingName -eq "AllowGuestUserToAccessSharedContent" }

$Audit = [PSCustomObject]@{
    SettingName           = $GuestAccess.settingName
    Enabled               = $GuestAccess.enabled
    EnabledSecurityGroups = ($GuestAccess.enabledSecurityGroups | ForEach-Object { $_.name }) -join ", "
}

$Audit | Format-List

if ($GuestAccess.enabled -eq $false) {
    Write-Host "** PASS : Guest Access is disabled. **"
}
elseif ($GuestAccess.enabled -eq $true -and @($GuestAccess.enabledSecurityGroups).Count -gt 0) {
    Write-Host "** PASS : Guest User access is restricted.**"
} else {
    Write-Host "** FAIL : Guest User access is not restricted. **"
}