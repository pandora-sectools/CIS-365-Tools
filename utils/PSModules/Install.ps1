#Requires -Version 7.4



[CmdletBinding()]
param(
    [ValidateSet("CurrentUser", "AllUsers")]
    [string]$Scope,

    [Alias('h')]
    [switch]$Help,

    [switch]$Clean,

    [string]$ConfigPath = (
        Join-Path $PSScriptRoot 'PSModules.json'
    )
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function usage {
    $usagetext = @(
        'OPTIONS:                                                                                         ',
        '  -h, -Help             Display this help message.                                               ',
        '  -Scope CurrentUser    Install modules for the current user only.                               ',
        '  -Scope AllUsers       Install modules for all users. Requires administrator privileges.        ',
        '  -Clean                Remove configured modules before reinstalling them.                      ',
        '                                                                                                 ',
        'EXAMPLES:                                                                                        ',
        '  Command                                                Action                                  ',
        '  Install-PSModules.ps1 -Scope CurrentUser               Install for the current user            ',
        '  Install-PSModules.ps1 -Scope AllUsers                  Install for all users                   ',
        '  Install-PSModules.ps1 -Clean -Scope CurrentUser        Clean and reinstall for the current user',
        '  Install-PSModules.ps1 -Clean -Scope AllUsers           Clean and reinstall for all users       ')

    Write-Host ($usagetext -join [Environment]::NewLine)
}

if ($Help -or -not $PSBoundParameters.ContainsKey('Scope')) {
    usage
    return
}

# ============================================================
# Logging
# ============================================================

. (Join-Path $PSScriptRoot '../Log/info.ps1')
. (Join-Path $PSScriptRoot '../Log/warn.ps1')

# ============================================================
# Configuration
# ============================================================

write_info "Loading module configuration: $ConfigPath"

if (-not (Test-Path -LiteralPath $ConfigPath -PathType Leaf)) {
    throw "Configuration file not found: $ConfigPath"
}

Import-Module Microsoft.PowerShell.PSResourceGet -ErrorAction Stop

$Config = Get-Content -LiteralPath $ConfigPath -Raw |
    ConvertFrom-Json -AsHashtable

if (
    -not $Config.Contains('repository') -or
    -not $Config.Contains('modules')
) {
    throw 'Configuration must contain repository and modules.'
}

$Repository = $Config.repository
$PinnedModules = $Config.modules

if (-not $PinnedModules -or -not $Repository) {
    throw 'Configuration must contain repository and modules.'
}

# Validate every entry before installing or removing anything.
foreach ($Entry in $PinnedModules.GetEnumerator()) {

    if (
        $Entry.Key -eq 'Az' -or
        $Entry.Key -like 'Az.*' -or
        $Entry.Key -eq 'Microsoft.Graph'
    ) {
        throw "Prohibited module: $($Entry.Key)"
    }

    if (
        $Entry.Key -notmatch '^[a-zA-Z0-9_.-]+$' -or
        $Entry.Value -notmatch '^\d+\.\d+\.\d+(\.\d+)?$'
    ) {
        throw "Invalid module name or pinned version: $($Entry.Key)"
    }
}

write_info "Loaded $($PinnedModules.Count) pinned module entries"
write_info "Repository: $Repository"
write_info "Installation scope: $Scope"

# ============================================================
# Clean installation
# ============================================================

function Clear-ConfiguredModules {
    param(
        [Parameter(Mandatory)]
        [string[]]$ModuleNames,

        [Parameter(Mandatory)]
        [string]$InstallScope
    )

    write_info "Starting clean installation"

    # Do not remove modules from an active authenticated process.
    $Loaded = @(Get-Module -Name $ModuleNames)

    $Assemblies = @(
        [AppDomain]::CurrentDomain.GetAssemblies() |
            Where-Object {
                $_.GetName().Name -like 'Microsoft.Graph*'
            }
    )

    if ($Loaded.Count -gt 0 -or $Assemblies.Count -gt 0) {
        throw 'Start a fresh pwsh -NoProfile session before clean installation.'
    }

    # Remove authentication dependencies last.
    $Targets = $ModuleNames | Sort-Object @{
        Expression = {
            if ($_ -eq 'Microsoft.Graph.Authentication') {
                2
            }
            else {
                1
            }
        }
    }, @{
        Expression = { $_ }
    }

    foreach ($Name in $Targets) {

        $Installed = @(
            Get-InstalledPSResource `
                -Name $Name `
                -Scope $InstallScope `
                -ErrorAction SilentlyContinue
        )

        if ($Installed.Count -eq 0) {
            write_info "Not installed: $Name"
            continue
        }

        foreach ($Resource in $Installed) {

            $Version = $Resource.Version.ToString()

            write_info "Removing $Name ($Version)"

            try {
                Uninstall-PSResource `
                    -Name $Name `
                    -Version "[$Version]" `
                    -Scope $InstallScope `
                    -SkipDependencyCheck `
                    -Confirm:$false `
                    -ErrorAction Stop

                write_info "Removed $Name ($Version)"
            }
            catch {
                write_warn "Failed to remove $Name ($Version)"
                write_warn $_.Exception.Message
            }
        }
    }

    # Verify that no configured modules remain discoverable.
    $Remaining = @(
        Get-Module -ListAvailable -Name $ModuleNames |
            Sort-Object Name, Version, ModuleBase -Unique
    )

    if ($Remaining.Count -gt 0) {

        write_warn "Configured modules remain installed"

        $Remaining |
            Format-Table Name, Version, ModuleBase -AutoSize |
            Out-Host

        throw (
            'Clean installation failed. Check module scope, ' +
            'permissions or manually installed modules.'
        )
    }

    write_info "Clean installation removal completed"
}

if ($Clean) {
    Clear-ConfiguredModules `
        -ModuleNames @($PinnedModules.Keys) `
        -InstallScope $Scope
}

# ============================================================
# Install pinned modules
# ============================================================

write_info "Installing configured module versions"

$Results = foreach ($Entry in $PinnedModules.GetEnumerator()) {

    $Name = $Entry.Key
    $Version = $Entry.Value

    write_info "Checking $Name ($Version)"

    try {

        $Installed = @(
            Get-Module -ListAvailable -Name $Name |
                Where-Object {
                    $_.Version -eq [version]$Version
                }
        )

        if ($Installed.Count -gt 0) {

            write_info "Already installed: $Name ($Version)"

            [PSCustomObject]@{
                Name    = $Name
                Version = $Version
                Status  = 'Already installed'
                Error   = $null
            }

            continue
        }

        write_info "Installing $Name ($Version)"

        Install-PSResource `
            -Name $Name `
            -Version "[$Version]" `
            -Repository $Repository `
            -Scope $Scope `
            -TrustRepository `
            -ErrorAction Stop

        # Verify the exact pinned version is available.
        $Installed = @(
            Get-Module -ListAvailable -Name $Name |
                Where-Object {
                    $_.Version -eq [version]$Version
                }
        )

        if ($Installed.Count -eq 0) {
            throw "Pinned version not found after installation"
        }

        write_info "Installed $Name ($Version)"

        [PSCustomObject]@{
            Name    = $Name
            Version = $Version
            Status  = 'Installed'
            Error   = $null
        }
    }
    catch {

        write_warn "Failed to install $Name ($Version)"
        write_warn $_.Exception.Message

        [PSCustomObject]@{
            Name    = $Name
            Version = $Version
            Status  = 'Failed'
            Error   = $_.Exception.Message
        }
    }
}

# ============================================================
# Installation summary
# ============================================================

write_info "Installation summary"

$Results |
    Format-Table Name, Version, Status, Error -AutoSize -Wrap |
    Out-Host

$InstalledCount = @(
    $Results | Where-Object Status -eq 'Installed'
).Count

$ExistingCount = @(
    $Results | Where-Object Status -eq 'Already installed'
).Count

$FailedCount = @(
    $Results | Where-Object Status -eq 'Failed'
).Count

write_info "Installed: $InstalledCount"
write_info "Already installed: $ExistingCount"

if ($FailedCount -gt 0) {
    write_warn "Failed: $FailedCount"
}
else {
    write_info "Failed: 0"
}

# ============================================================
# Check for conflicting versions
# ============================================================

write_info "Checking for conflicting module versions"

$ConflictCount = 0

foreach ($Entry in $PinnedModules.GetEnumerator()) {

    $Name = $Entry.Key
    $Version = $Entry.Value

    $Conflicts = @(
        Get-Module -ListAvailable -Name $Name |
            Where-Object {
                $_.Version -ne [version]$Version
            }
    )

    if ($Conflicts.Count -gt 0) {

        $ConflictCount += $Conflicts.Count

        $Versions = (
            $Conflicts.Version |
                Sort-Object -Unique
        ) -join ', '

        write_warn "${Name}: additional versions present: $Versions"
    }
}

# ============================================================
# Check for unwanted modules
# ============================================================

$Unwanted = @(
    Get-Module -ListAvailable -Name @(
        'Az'
        'Az.*'
        'Microsoft.Graph'
    ) |
        Sort-Object Name, Version -Unique
)

if ($Unwanted.Count -gt 0) {

    write_warn "Unwanted modules detected (not removed)"

    $Unwanted |
        Format-Table Name, Version, ModuleBase -AutoSize |
        Out-Host
}

# ============================================================
# Final status
# ============================================================

if ($FailedCount -gt 0) {
    throw "$FailedCount module installations failed."
}

if ($ConflictCount -gt 0) {

    if ($Clean) {
        throw 'Conflicting module versions remain after clean installation.'
    }

    write_warn "Conflicting module versions detected"
    write_warn "Consider running this script with -Clean"
}

write_info "All requested pinned versions are available."
write_info "Module installation completed."
