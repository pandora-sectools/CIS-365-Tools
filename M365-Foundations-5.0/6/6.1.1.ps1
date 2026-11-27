# 6.1.1 Ensure 'AuditDisabled' organizationally is set to 'False' (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline

$OrganizationConfig = Get-OrganizationConfig
$OrganizationConfig | Format-List AuditDisabled

if ($OrganizationConfig.AuditDisabled) {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
