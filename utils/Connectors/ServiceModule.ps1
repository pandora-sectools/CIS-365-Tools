function Import-Cis365ServiceModule {
    param(
        [Parameter(Mandatory)]
        [string]$Name,
        [string]$ConfigPath
    )

    if (-not $ConfigPath) {
        $ConfigPath = Join-Path $PSScriptRoot '../PSModules/PSModules.json'
    }
    $Config = Get-Content -LiteralPath $ConfigPath -Raw -ErrorAction Stop | ConvertFrom-Json -AsHashtable
    $Version = $Config.modules[$Name]

    if (-not $Version) {
        throw "Module not defined in PSModules.json: $Name"
    }

    $RequiredVersion = [version]$Version

    # Check for conflicting loaded versions
    $Loaded = @(Get-Module -Name $Name)

    $Conflicting = @(
        $Loaded | Where-Object {
            $_.Version -ne $RequiredVersion
        }
    )

    if ($Conflicting.Count -gt 0) {
        $LoadedVersions = $Conflicting.Version -join ', '

        throw (
            "Conflicting module version loaded: $Name " +
            "(loaded: $LoadedVersions, required: $Version). " +
            "Restart PowerShell."
        )
    }

    # Skip if the correct version is already loaded
    if ($Loaded.Count -gt 0) {
        return
    }

    # Locate the exact installed version
    $Module = Get-Module -ListAvailable -Name $Name |
        Where-Object {
            $_.Version -eq $RequiredVersion
        } |
        Select-Object -First 1

    if (-not $Module) {
        throw "Required module not installed: $Name ($Version)"
    }

    write_info "Importing $Name ($Version)"

    # Import the exact module version from its installed path
    Import-Module -Name $Module.Path `
        -RequiredVersion $RequiredVersion `
        -Global `
        -DisableNameChecking `
        -ErrorAction Stop

    # Verify the imported version
    $Imported = @(Get-Module -Name $Name)

    $Incorrect = @(
        $Imported | Where-Object {
            $_.Version -ne $RequiredVersion
        }
    )

    if ($Imported.Count -eq 0 -or $Incorrect.Count -gt 0) {
        throw "Module version verification failed: $Name ($Version)"
    }
}

function Assert-Cis365InteractiveConnection {
    param([string]$Service)

    if ($env:CLOUDAUDIT_NONINTERACTIVE -eq '1') {
        throw "$Service needs a connection. Run this check in the interactive session."
    }
}
