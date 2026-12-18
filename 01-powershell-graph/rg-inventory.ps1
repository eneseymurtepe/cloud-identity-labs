param(
    [Parameter(Mandatory = $false)]
    [string]$ResourceGroup = "rg-eeymurte-test",

    [switch]$ExportMarkdown
)

az account show --query name -o tsv | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "Azure CLI oturumu acik degil. Once 'az login' calistir."
}

$ErrorActionPreference = "Stop"

$jsonText = az resource list -g $ResourceGroup --query "[].{Name:name, Type:type, Location:location, Status:provisioningState}" -o json
if ($LASTEXITCODE -ne 0) {
    throw "Kaynaklar listelenemedi ($ResourceGroup)."
}

$parsed = $jsonText | Out-String | ConvertFrom-Json
$raw = if ($null -eq $parsed) { @() } else { @($parsed) }

if ($raw.Count -eq 0) {
    Write-Host "Bilgi: '$ResourceGroup' icinde listelenecek kaynak yok." -ForegroundColor Yellow
    return
}

Write-Host "`nKaynak Sayisi: $($raw.Count) ($ResourceGroup)" -ForegroundColor Cyan
$raw | Select-Object Name, Type, Location, Status | Format-Table -AutoSize
$raw | Group-Object Type | Select-Object Name, Count | Sort-Object Count -Descending | Format-Table -AutoSize

if ($ExportMarkdown) {
    New-Item -ItemType Directory -Force -Path "output" | Out-Null

    $lines = @(
        "# Azure Resource Inventory ($ResourceGroup)"
        ""
        "| Name | Type | Location | Status |"
        "| :--- | :--- | :--- | :--- |"
    )

    foreach ($item in $raw) {
        $lines += "| $($item.Name) | $($item.Type) | $($item.Location) | $($item.Status) |"
    }

    $lines | Set-Content -Path "output\inventory.md" -Encoding UTF8
    Write-Host "Markdown raporu olusturuldu: output\inventory.md" -ForegroundColor Green
}