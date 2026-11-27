# 2.1.12 Ensure the connection filter IP allow list is not used (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline

$ConnectionFilter = Get-HostedConnectionFilterPolicy -Identity Default
$ConnectionFilter | Format-List IPAllowList

if (($ConnectionFilter.IPAllowList).Count -gt 0) {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
