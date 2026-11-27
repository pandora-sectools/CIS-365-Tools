. (Join-Path $PSScriptRoot 'utils/Log/info.ps1')
. (Join-Path $PSScriptRoot 'utils/Log/warn.ps1')

. (Join-Path $PSScriptRoot 'utils/Connectors/ServiceModule.ps1')
. (Join-Path $PSScriptRoot 'utils/Connectors/AzureCli.ps1')
. (Join-Path $PSScriptRoot 'utils/Connectors/ExchangeOnline.ps1')
. (Join-Path $PSScriptRoot 'utils/Connectors/MgGraph.ps1')
. (Join-Path $PSScriptRoot 'utils/Connectors/MicrosoftTeams.ps1')
. (Join-Path $PSScriptRoot 'utils/Connectors/Purview.ps1')
. (Join-Path $PSScriptRoot 'utils/Connectors/SharePoint.ps1')

Set-Alias -Name Connect-CloudAuditGraph -Value Attend-Cis365Graph
Export-ModuleMember -Function Connect-Cis365*, Attend-Cis365*, Disconnect-Cis365*, write_info, write_warn -Alias Connect-CloudAuditGraph
