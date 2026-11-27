# 8.2.2 Ensure communication with unmanaged Teams users is disabled (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Teams

$UnmanagedComsStatus = Get-CsExternalAccessPolicy -Identity Global 
$UnmanagedComsStatus | Format-List EnableTeamsConsumerAccess

if ($UnmanagedComsStatus.EnableTeamsConsumerAccess) {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
