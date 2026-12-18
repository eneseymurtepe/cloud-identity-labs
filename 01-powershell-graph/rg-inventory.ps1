param(
    [Parameter(Mandatory = $false)]
    [string]$ResourceGroup = "rg-eeymurte-test"
)

az account show --query name -o tsv | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "Azure CLI oturumu acik degil. Once 'az login' calistir."
}

$ErrorActionPreference = "Stop"

$raw = @(az resource list -g $ResourceGroup --query "[].{Name:name, Type:type, Location:location, Status:provisioningState}" -o json | ConvertFrom-Json)

if ($raw.Count -eq 0) {
    Write-Host "Bilgi: '$ResourceGroup' icinde listelenecek kaynak yok." -ForegroundColor Yellow
    return
}

Write-Host "`nKaynak Sayisi: $($raw.Count) ($ResourceGroup)" -ForegroundColor Cyan
$raw | Format-Table -AutoSize
$raw | Group-Object Type | Select-Object Name, Count | Sort-Object Count -Descending | Format-Table -AutoSize
