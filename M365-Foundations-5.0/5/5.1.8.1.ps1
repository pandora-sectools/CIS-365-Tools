# 5.1.8.1 Ensure that password hash sync is enabled for hybrid deployments (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Graph -Scopes "OnPremDirectorySynchronization.Read.All"

$URI = "https://graph.microsoft.com/v1.0/directory/onPremisesSynchronization"

try {
    $OnPremSync = (Invoke-MgGraphRequest -Method GET -Uri $URI -ErrorAction Stop).value
}
catch {
    Write-Host "`n** FAIL : Unable to query on-premises synchronization configuration. **"
    Write-Host "`n$($_.Exception.Message)"
    return
}

$SyncReport = [System.Collections.Generic.List[Object]]::new()

foreach ($Sync in $OnPremSync) {

    Write-Host "." -NoNewline

    $Obj = [PSCustomObject]@{
        PasswordSyncEnabled = $Sync.features.passwordSyncEnabled
        AuditState          = "PASS"
    }

    if ($Obj.PasswordSyncEnabled -ne $true) {
        $Obj.AuditState = "FAIL"
    }

    $SyncReport.Add($Obj)
}

$FailingSync = $SyncReport |
    Where-Object { $_.AuditState -eq "FAIL" }

if (@($SyncReport).Count -eq 0) {
    Write-Host "`n** N/A : No on-premises synchronization configuration was found. **"
}
elseif (@($FailingSync).Count -gt 0) {
    Write-Host "`n** FAIL : Password hash synchronization is not enabled. **"
    $SyncReport | Format-List
} else {
    Write-Host "`n** PASS : Password hash synchronization is enabled. **"
    $SyncReport | Format-List
}