# 2.1.3 Ensure notifications for internal users sending malware is Enabled (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline

Write-Host "Get-MalwareFilterPolicy | Where-Object { $_.Name -eq `"Default`" }"
$DefaultPolicy = Get-MalwareFilterPolicy | Where-Object { $_.Name -eq "Default" }

$DefaultPolicy | Format-List Identity, EnableInternalSenderAdminNotifications, InternalSenderAdminAddress

if ($DefaultPolicy.EnableInternalSenderAdminNotifications -eq $true) {
    Write-Host "** PASS : Notifications for internal users sending malware are enabled. **"
} else {
    Write-Host "** FAIL : Notifications for internal users sending malware are disabled. **"
}
