# 1.3.9 Ensure shared bookings pages are restricted to select users (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline

$MBXPolicy = Get-OwaMailboxPolicy -Identity OwaMailboxPolicy-Default | Format-List BookingsMailboxCreationEnabled
$MBXPolicy | Format-List AccountEnabled

if ($MBXPolicy.BookingsMailboxCreationEnabled) {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
