# 7.2.1 Ensure modern authentication for SharePoint applications is required (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$SPOTenant = Get-SPOTenant
Write-Host "SPOTenant.LegacyAuthProtocolsEnabled: $($SPOTenant.LegacyAuthProtocolsEnabled)"

if ($SPOTenant.LegacyAuthProtocolsEnabled -eq $false) {
    Write-Host "** PASS : Modern authentication for SharePoint applications is required. **"
} else {
    Write-Host "** FAIL : Legacy authentication for SharePoint applications is enabled. **"
}
