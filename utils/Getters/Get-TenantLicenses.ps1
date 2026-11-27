#Requires -Version 7.4

# Gather Microsoft 365 tenant licences.
# Interactive Microsoft Graph authentication.

[CmdletBinding()]
param(
    [string]$TenantId,

    [string]$GraphModuleVersion = '2.36.1',

    [switch]$InstallMissingModules,

    [switch]$ExportCsv,

    [string]$ExportPath = (
        Join-Path $PWD.Path 'Tenant-License-Report.csv'
    )
)

$ErrorActionPreference = 'Stop'

# Required Microsoft Graph modules
$Modules = @(
    'Microsoft.Graph.Authentication'
    'Microsoft.Graph.Identity.DirectoryManagement'
)

foreach ($Module in $Modules) {

    Write-Host "Loading $Module ($GraphModuleVersion)" -ForegroundColor Cyan

    if ($InstallMissingModules) {

        $Installed = Get-Module -ListAvailable -Name $Module |
            Where-Object {
                $_.Version -eq [version]$GraphModuleVersion
            }

        if (-not $Installed) {
            Install-Module `
                -Name $Module `
                -RequiredVersion $GraphModuleVersion `
                -Scope CurrentUser `
                -Force
        }
    }

    Import-Module `
        -Name $Module `
        -RequiredVersion $GraphModuleVersion `
        -ErrorAction Stop
}

# Required delegated permissions
$Scopes = @(
    'Organization.Read.All'
    'LicenseAssignment.Read.All'
)

# Interactive authentication
$ConnectParams = @{
    Scopes       = $Scopes
    ContextScope = 'Process'
    NoWelcome    = $true
}

if ($TenantId) {
    $ConnectParams.TenantId = $TenantId
}

Write-Host ''
Write-Host 'Connecting to Microsoft Graph...' -ForegroundColor Cyan

Connect-MgGraph @ConnectParams

$Context = Get-MgContext

Write-Host "Account: $($Context.Account)"
Write-Host "Tenant:  $($Context.TenantId)"

# Retrieve subscribed licences
Write-Host ''
Write-Host 'Retrieving Microsoft 365 licences...' -ForegroundColor Cyan

$SubscribedSkus = @(Get-MgSubscribedSku -All)

# Build licence report
$LicenseReport = @(
    foreach ($Sku in $SubscribedSkus) {

        [PSCustomObject]@{
            SkuPartNumber    = $Sku.SkuPartNumber
            SkuId            = $Sku.SkuId
            AppliesTo        = $Sku.AppliesTo
            CapabilityStatus = $Sku.CapabilityStatus
            ConsumedUnits    = $Sku.ConsumedUnits
            EnabledUnits     = $Sku.PrepaidUnits.Enabled
            SuspendedUnits   = $Sku.PrepaidUnits.Suspended
            WarningUnits     = $Sku.PrepaidUnits.Warning

            AvailableUnits = (
                $Sku.PrepaidUnits.Enabled -
                $Sku.ConsumedUnits
            )

            ServicePlans = (
                $Sku.ServicePlans.ServicePlanName -join ', '
            )

            AuditState = if ($Sku.CapabilityStatus -eq 'Enabled') {
                'VALID'
            }
            else {
                'REVIEW'
            }
        }
    }
)

# Classify licences
$ValidLicenses = @(
    $LicenseReport | Where-Object AuditState -eq 'VALID'
)

$ReviewLicenses = @(
    $LicenseReport | Where-Object AuditState -eq 'REVIEW'
)

# Size the columns before formatting so the host can wrap cells without dropping fields.
function Write-LicenseTable {
    param(
        [object[]]$Licenses,
        [int]$Width,
        [switch]$Review
    )

    $Labels = [ordered]@{
        CapabilityStatus = 'Status'
        EnabledUnits     = 'Enabled'
    }
    if ($Review) {
        $Labels['SuspendedUnits'] = 'Susp'
        $Labels['WarningUnits'] = 'Warn'
    }
    $Labels['ConsumedUnits'] = 'Used'
    if (!$Review) {
        $Labels['AvailableUnits'] = 'Free'
    }
    $Labels['AuditState'] = 'Audit'

    $ValueWidths = @{}
    $Columns = @(
        foreach ($Name in $Labels.Keys) {
            $ValueWidth = 0
            foreach ($License in $Licenses) {
                $ValueWidth = [Math]::Max($ValueWidth, ([string]$License.$Name).Length)
            }
            $ValueWidths[$Name] = $ValueWidth
            @{
                Label = $Name
                Expression = $Name
                Width = [Math]::Max($Name.Length, $ValueWidth)
                Alignment = if ($Name.EndsWith('Units')) { 'Right' } else { 'Left' }
            }
        }
    )

    # PowerShell uses one separating space between adjacent columns.
    $SkuWidth = $Width - $Columns.Count
    foreach ($Column in $Columns) {
        $SkuWidth -= $Column.Width
    }
    $SkuLabel = 'SkuPartNumber'

    if ($SkuWidth -lt $SkuLabel.Length) {
        $SkuLabel = 'SKU'
        $SkuWidth = $Width - $Columns.Count
        foreach ($Column in $Columns) {
            $Column.Label = $Labels[$Column.Expression]
            $Column.Width = [Math]::Max($Column.Label.Length, $ValueWidths[$Column.Expression])
            $SkuWidth -= $Column.Width
        }
    }

    if ($SkuWidth -lt 8) {
        $WidthPerColumn = [Math]::Max(1, [Math]::Floor(($Width - 8 - $Columns.Count) / $Columns.Count))
        $SkuWidth = $Width - $Columns.Count
        foreach ($Column in $Columns) {
            $Column.Width = [Math]::Min($Column.Width, $WidthPerColumn)
            $SkuWidth -= $Column.Width
        }
    }

    # Use the cleaned name for display and sizing, preserving the original CSV value.
    $DisplaySku = { $_.SkuPartNumber -replace '[\u200B\uFEFF]', '' }
    $LongestSku = ($Licenses | ForEach-Object $DisplaySku | Measure-Object -Property Length -Maximum).Maximum
    $ContentWidth = [Math]::Max($SkuLabel.Length, $LongestSku)
    $SkuColumn = @{
        Label = $SkuLabel
        Expression = $DisplaySku
        Width = [Math]::Max(1, [Math]::Min($ContentWidth, $SkuWidth))
    }
    $Licenses | Format-Table -Property (@($SkuColumn) + $Columns) -Wrap | Out-Host
}

# Leave the terminal's last column clear to avoid an extra line at the wrap boundary.
$ReportWidth = [Math]::Min($Host.UI.RawUI.WindowSize.Width, $Host.UI.RawUI.BufferSize.Width) - 1
if ($ReportWidth -lt 1) {
    $ReportWidth = 79
}

# Display summary
Write-Host ''
Write-Host ('=' * [Math]::Min(65, $ReportWidth)) -ForegroundColor Cyan
Write-Host ' MICROSOFT 365 LICENCE REPORT' -ForegroundColor Cyan
Write-Host ('=' * [Math]::Min(65, $ReportWidth)) -ForegroundColor Cyan
Write-Host ''

Write-Host " Tenant:          $($Context.TenantId)"
Write-Host " Total SKUs:      $($LicenseReport.Count)"
Write-Host " Valid SKUs:      $($ValidLicenses.Count)" -ForegroundColor Green
Write-Host " SKUs for review: $($ReviewLicenses.Count)" -ForegroundColor Yellow

Write-Host ''

# Display all subscribed licences
if ($LicenseReport.Count -eq 0) {

    Write-Host 'No subscribed SKUs found for this tenant.' `
        -ForegroundColor Yellow
}
else {

    Write-Host 'ALL SUBSCRIBED LICENCES' -ForegroundColor Cyan

    Write-LicenseTable -Licenses ($LicenseReport | Sort-Object SkuPartNumber) -Width $ReportWidth

    # Highlight licences requiring review
    if ($ReviewLicenses.Count -gt 0) {

        Write-Host 'LICENCES REQUIRING REVIEW' -ForegroundColor Yellow
        Write-LicenseTable -Licenses $ReviewLicenses -Width $ReportWidth -Review
    }
    else {
        Write-Host 'All subscribed SKUs are in an Enabled state.' `
            -ForegroundColor Green
    }
}

# Optional CSV export
if ($ExportCsv) {

    $LicenseReport | Export-Csv `
        -LiteralPath $ExportPath `
        -NoTypeInformation `
        -Encoding utf8

    Write-Host "Report exported to: $ExportPath" -ForegroundColor Green
}

Write-Host ''
Write-Host 'Licence collection completed.' -ForegroundColor Green
Write-Host 'Microsoft Graph session remains connected.'
