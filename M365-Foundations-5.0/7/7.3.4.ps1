# 7.3.4 Ensure custom script execution is restricted on site collections (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$Sites = Get-SPOSite -Limit All |
    Where-Object { $_.Url -notlike "*-my.sharepoint.com/" }

$SiteReport = [System.Collections.Generic.List[Object]]::new()

foreach ($Site in $Sites) {

    $Obj = [PSCustomObject]@{
        Title                      = $Site.Title
        Url                        = $Site.Url
        DenyAddAndCustomizePages   = $Site.DenyAddAndCustomizePages
        AuditState                 = "PASS"
    }

    if ($Obj.DenyAddAndCustomizePages -ne "Enabled") { $Obj.AuditState = "FAIL" }
    $SiteReport.Add($Obj)
}

$FailingSites = $SiteReport |
    Where-Object { $_.AuditState -eq "FAIL" }

if (@($FailingSites).Count -gt 0) {
    Write-Host "** FAIL : Custom script execution is not restricted on one or more site collections. **"
    $FailingSites | Format-List
} else {
    Write-Host "** PASS : Custom script execution is restricted on all site collections. **"
    $SiteReport | Format-List
}
