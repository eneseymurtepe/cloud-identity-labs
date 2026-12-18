param(
    [switch]$ShowNames
)

az account show --query name -o tsv | Out-Null
if ($LASTEXITCODE -ne 0) {
    throw "Azure CLI oturumu acik degil. Once 'az login' calistir."
}

$ErrorActionPreference = "Stop"

# Salt okunur Microsoft Graph sorgusu (ek modul gerektirmez)
$jsonText = az rest --method GET --url "https://graph.microsoft.com/v1.0/me/transitiveMemberOf" -o json
if ($LASTEXITCODE -ne 0) {
    throw "Graph sorgusu basarisiz oldu. Token suresi dolduysa yeniden 'az login' calistir."
}

$parsed = $jsonText | Out-String | ConvertFrom-Json
$items = if ($null -eq $parsed.value) { @() } else { @($parsed.value) }

$summary = foreach ($item in $items) {
    $rawType = $item.'@odata.type'
    $cleanType = if ($rawType) { $rawType -replace '^#microsoft\.graph\.', '' } else { 'unknown' }
    [PSCustomObject]@{
        Type = $cleanType
        Name = $item.displayName
    }
}

Write-Host "`nToplam Kayit (bu sayfa): $($summary.Count)" -ForegroundColor Cyan
$summary | Group-Object Type | Select-Object Name, Count | Sort-Object Count -Descending | Format-Table -AutoSize

if ($parsed.'@odata.nextLink') {
    Write-Host "Not: Sonuclar sayfalanmis (@odata.nextLink mevcut). Tum kayitlar icin sayfalama dongusu gerekir." -ForegroundColor Yellow
}

# Ham isimler yalnizca yerel terminalde istenirse gosterilir (dosyaya/GitHub'a yazilmaz)
if ($ShowNames) {
    Write-Host "Yerel liste (paylasmadan once maskele):" -ForegroundColor DarkGray
    $summary | Sort-Object Type, Name | Format-Table -AutoSize
}
