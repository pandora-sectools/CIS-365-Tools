# 2.1.13 Ensure the connection filter safe list is off (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline

$ConnectionFilter = Get-HostedConnectionFilterPolicy -Identity Default
$ConnectionFilter | Format-List EnableSafeList

if ($ConnectionFilter.EnableSafeList) {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
