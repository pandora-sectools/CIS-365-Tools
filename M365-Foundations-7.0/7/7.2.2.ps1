# 7.2.2 Ensure SharePoint and OneDrive integration with Azure AD B2B is enabled (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline


Attend-Cis365SharePoint


$SPOTenant = Get-SPOTenant
Write-Host "SPOTenant.EnableAzureADB2BIntegration: $($SPOTenant.EnableAzureADB2BIntegration)"

if ($SPOTenant.EnableAzureADB2BIntegration -eq $true) {
    Write-Host "** PASS : SharePoint and OneDrive integration with Azure AD B2B is enabled. **"
} else {
    Write-Host "** FAIL : SharePoint and OneDrive integration with Azure AD B2B is disabled. **"
}
