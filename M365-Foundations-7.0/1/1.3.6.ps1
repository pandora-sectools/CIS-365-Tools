# 1.3.6 Ensure the customer lockbox feature is enabled (Automated)
# E5 Level 2

Attend-Cis365ExchangeOnline

$LockboxStatus = Get-OrganizationConfig | Select-Object CustomerLockBoxEnabled
Write-Host "isOfficeStoreEnabled: $($LockboxStatus.CustomerLockBoxEnabled)"

if ($LockboxStatus.CustomerLockBoxEnabled -eq $true) {
    Write-Host "** PASS **"
} else {
    Write-Host "** FAIL **"
}
