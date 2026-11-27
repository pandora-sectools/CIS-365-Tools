
# 8.1.1 Ensure external file sharing in Teams is enabled
# only for approved cloud storage services
# E3 Level 2 / E5 Level 2
# Microsoft Graph API - Unattended

$TenantId = '<TENANT-ID>'
$ClientId = '<CLIENT-ID>'
$CertificateThumbprint = '<CERTIFICATE-THUMBPRINT>'

$ErrorActionPreference = 'Stop'

$ShareProviders = @(
    'AllowDropBox'
    'AllowBox'
    'AllowGoogleDrive'
    'AllowShareFile'
    'AllowEgnyte'
)

# Create a Teams configuration snapshot
$ConfigUri = 'https://graph.microsoft.com/v1.0/admin/configurationManagement/configurationSnapshots/createSnapshot'


try {
    Attend-Cis365Graph `
        -TenantId $TenantId `
        -ClientId $ClientId `
        -CertificateThumbprint $CertificateThumbprint


    $Body = @{
        displayName = 'Teams External File Sharing Audit'
        resources   = @('microsoft.teams.clientconfiguration')
    } | ConvertTo-Json -Depth 10

    $Job = Invoke-MgGraphRequest `
        -Method POST `
        -Uri $ConfigUri `
        -Body $Body `
        -ContentType 'application/json'

    if (-not $Job.id) {
        throw 'Snapshot job ID was not returned.'
    }

    # Wait for snapshot completion
    $JobUri = "https://graph.microsoft.com/v1.0/admin/configurationManagement/configurationSnapshotJobs/$($Job.id)"

    $Completed = $false

    for ($i = 0; $i -lt 30; $i++) {
        Start-Sleep -Seconds 10

        $Job = Invoke-MgGraphRequest -Method GET -Uri $JobUri

        if ($Job.status -eq 'succeeded') {
            $Completed = $true
            break
        }

        if ($Job.status -eq 'failed') {
            throw 'Teams configuration snapshot failed.'
        }
    }

    if (-not $Completed -or -not $Job.resourceLocation) {
        throw 'Snapshot unavailable or timed out.'
    }

    # Retrieve configuration snapshot
    $Snapshot = Invoke-RestMethod `
        -Method GET `
        -Uri $Job.resourceLocation

    # Display the external sharing settings
    Write-Host "`nTeams External File Sharing Configuration"
    Write-Host "-----------------------------------------"

    foreach ($Provider in $ShareProviders) {
        $Matches = @(
            $Snapshot | ConvertTo-Json -Depth 100 |
                ConvertFrom-Json |
                Select-Object -ExpandProperty $Provider `
                    -ErrorAction SilentlyContinue
        )

        if ($Matches.Count -eq 0) {
            Write-Host "${Provider}: Not found"
        }
        else {
            Write-Host "${Provider}: $($Matches -join ', ')"
        }
    }
}
catch {
    Write-Host "ERROR: $($_.Exception.Message)"
    throw
}
