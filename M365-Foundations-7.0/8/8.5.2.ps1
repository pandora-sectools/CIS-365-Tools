# 8.5.2 Ensure anonymous users and dial-in callers can't start a meeting (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365Teams

$AnonDialStatus = Get-CsTeamsMeetingPolicy -Identity Global 
$AnonDialStatus | Format-List AllowAnonymousUsersToStartMeeting

if ($AnonDialStatus.AllowAnonymousUsersToStartMeeting) {
    Write-Host "** FAIL **"
} else {
    Write-Host "** PASS **"
}
