if ($IsWindows) {
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force -ErrorAction Stop
}

Import-Module (Join-Path $PSScriptRoot 'CIS-365-Tools.psm1') -Global -DisableNameChecking -ErrorAction Stop
