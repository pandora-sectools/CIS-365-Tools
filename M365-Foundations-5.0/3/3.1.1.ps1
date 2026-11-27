# 3.1.1 Ensure Microsoft 365 audit log search is Enabled (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline

$AdminAuditLogStatus = Get-AdminAuditLogConfig
$AdminAuditLogStatus | Format-List UnifiedAuditLogIngestionEnabled

if ($AdminAuditLogStatus.UnifiedAuditLogIngestionEnabled) {
    Write-Host "** PASS **"
} else {
    Write-Host "** FAIL **"
}
