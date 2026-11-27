# 2.1.2 Ensure the Common Attachment Types Filter is enabled (Automated)
# E3 Level 1
# E5 Level 1

Attend-Cis365ExchangeOnline

# Create a collection of required extensions
$RequiredExtensions = [System.Collections.Generic.HashSet[string]]::new(
    [System.StringComparer]::OrdinalIgnoreCase
)

@(
"ani", "apk", "app", "appx", "arj", "bat", "cab", "cmd", "com", "deb", "dex", "dll", "docm",
"elf", "exe", "hta", "img", "iso", "jar", "jnlp", "kext", "lha", "lib", "library", "lnk", "lzh",
"macho", "msc", "msi", "msix", "msp", "mst", "pif", "ppa", "ppam", "reg", "rev", "scf", "scr",
"sct", "sys", "uif", "vb", "vbe", "vbs", "vxd", "wsc", "wsf", "wsh", "xll", "xz", "z", "ace"
) | ForEach-Object { [void]$RequiredExtensions.Add($_) }

$ConfiguredFileTypes = @()

Write-Host "`nGet-MalwareFilterPolicy | Where-Object { `$_.Name -eq `"Default`" }"
$DefaultPolicy = Get-MalwareFilterPolicy | Where-Object { $_.Name -eq "Default" }

foreach ($Extension in $DefaultPolicy.FileTypes) {
    [void]$RequiredExtensions.Remove($Extension)
    $ConfiguredFileTypes += ".$Extension"
}


if (-not $DefaultPolicy) {
    Write-Host "`n** FAIL : Default Malware Filter Policy not found. **"
    return
}

Write-Host "`nEnableFileFilter: $($DefaultPolicy.EnableFileFilter)"
if (-not $DefaultPolicy.EnableFileFilter) {
    Write-Host "`n** FAIL : EnableFileFilter is disabled. **"
    return
}

if ($RequiredExtensions.Count -gt 0) {
    $MissingExtensions = ($RequiredExtensions | Sort-Object ) -join ', '
    Write-Host "`n** FAIL : Missing Extensions ** `n $MissingExtensions"
    return
}

Write-Host "`n** PASS : All required Default extensions are configured. **"
