function Connect-Cis365AzureCli {
    param([string]$TenantId, [string]$Scope)

    Assert-Cis365InteractiveConnection 'Azure CLI'

    if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
        throw 'Azure CLI is not installed or available on PATH.'
    }

    $AzArgs = @(
        'login'
        '--allow-no-subscriptions'
        '--only-show-errors'
        '--output'
        'none'
    )

    if ($TenantId) {
        $AzArgs += @('--tenant', $TenantId)
    }

    if ($Scope) { $AzArgs += @('--scope', $Scope) }

    # Retain interactive tenant and subscription selection
    & az @AzArgs

    if ($LASTEXITCODE -ne 0) {
        throw "Azure CLI login exited with code $LASTEXITCODE"
    }

    # Retrieve the selected tenant and subscription
    $AccountJson = & az account show `
        --only-show-errors `
        --output json

    if ($LASTEXITCODE -ne 0) {
        throw "Failed to retrieve Azure CLI account information"
    }

    $Account = $AccountJson | ConvertFrom-Json

    write_info "Tenant: $($Account.tenantId)"
    write_info "Subscription: $($Account.name)"
    write_info "Subscription ID: $($Account.id)"
}

function Attend-Cis365AzureCli {
    param([string]$Resource)

    if (-not (Get-Command az -ErrorAction SilentlyContinue)) {
        throw 'Azure CLI is not installed or available on PATH.'
    }
    if (-not $Resource) {
        & az account show --output none --only-show-errors 2>$null
        if ($LASTEXITCODE -ne 0) { Connect-Cis365AzureCli }
        return
    }

    $TokenArgs = @('account', 'get-access-token', '--resource', $Resource, '--query', 'accessToken', '-o', 'tsv')
    $Token = & az @TokenArgs 2>$null
    if ($LASTEXITCODE -ne 0 -or -not $Token) {
        Connect-Cis365AzureCli -Scope "$($Resource.TrimEnd('/'))/.default"
        $Token = & az @TokenArgs
        if ($LASTEXITCODE -ne 0 -or -not $Token) {
            throw "Azure CLI could not obtain an access token for $Resource."
        }
    }
    $Token
}

function Disconnect-Cis365AzureCli {
    & az logout
    if ($LASTEXITCODE -ne 0) { throw "Azure CLI logout exited with code $LASTEXITCODE" }
}
