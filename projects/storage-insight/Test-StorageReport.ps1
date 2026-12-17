#requires -Version 5.1
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
function Assert-True($Condition,[string]$Message) {
    if (-not $Condition) { throw "FALHOU: $Message" }
    Write-Host "OK: $Message"
}
& (Join-Path $PSScriptRoot 'New-DemoData.ps1')
$demo = Join-Path $PSScriptRoot 'dados-demo'
$run = Join-Path $PSScriptRoot ('test-output/' + [guid]::NewGuid().ToString('N'))
$before = @(Get-ChildItem -LiteralPath $demo -File -Recurse | Get-FileHash -Algorithm SHA256 | Sort-Object Path)
$report = & (Join-Path $PSScriptRoot 'Get-StorageReport.ps1') -Path $demo -OutputPath (Join-Path $run 'normal')
Assert-True ($report.FileCount -eq 16) '16 arquivos no cenario ficticio'
Assert-True ($report.TotalBytes -eq 13910000) 'soma exata de 13.910.000 bytes'
Assert-True ($report.StaleCount -eq 6) '6 arquivos sem modificacao ha 180 dias'
$csv = @(Import-Csv -LiteralPath (Join-Path $run 'normal/inventario.csv'))
Assert-True ($csv.Count -eq 16) 'CSV completo com 16 registros'
Assert-True (@($csv | Where-Object { $_.RelativePath -match 'subpasta com espacos' }).Count -eq 1) 'caminhos com espacos preservados'
$summary = Get-Content -LiteralPath (Join-Path $run 'normal/resumo.json') -Raw | ConvertFrom-Json
Assert-True (($summary.Folders | Measure-Object Bytes -Sum).Sum -eq $summary.TotalBytes) 'agregacao de pastas reconcilia com total'
Assert-True (($summary.Extensions | Measure-Object Bytes -Sum).Sum -eq $summary.TotalBytes) 'agregacao de extensoes reconcilia com total'
& (Join-Path $PSScriptRoot 'New-DemoData.ps1')
$after = @(Get-ChildItem -LiteralPath $demo -File -Recurse | Get-FileHash -Algorithm SHA256 | Sort-Object Path)
Assert-True (($before.Hash -join ',') -eq ($after.Hash -join ',')) 'analise e segunda geracao preservam os conteudos'
$empty = Join-Path $run 'pasta vazia'
[void][IO.Directory]::CreateDirectory($empty)
$emptyResult = & (Join-Path $PSScriptRoot 'Get-StorageReport.ps1') -Path $empty -OutputPath (Join-Path $run 'empty-report')
Assert-True ($emptyResult.FileCount -eq 0 -and $emptyResult.TotalBytes -eq 0) 'pasta vazia gera relatorio sem divisao por zero'
$fixture = Join-Path $run 'nomes especiais'
[void][IO.Directory]::CreateDirectory($fixture)
[IO.File]::WriteAllText((Join-Path $fixture 'pesquisa & notas.txt'),'dados ficticios')
$special = & (Join-Path $PSScriptRoot 'Get-StorageReport.ps1') -Path $fixture -OutputPath (Join-Path $run 'special-report')
$html = Get-Content -LiteralPath $special.ReportPath -Raw
Assert-True ($html.Contains('pesquisa &amp; notas.txt')) 'nomes escapados no HTML'
$rejected = $false
try { & (Join-Path $PSScriptRoot 'Get-StorageReport.ps1') -Path $fixture -OutputPath (Join-Path $fixture 'saida') | Out-Null }
catch { $rejected = $_.Exception.Message -like '*fora da pasta*' }
Assert-True $rejected 'saida dentro da origem e rejeitada'
Assert-True (-not (Test-Path -LiteralPath (Join-Path $fixture 'saida'))) 'validacao nao cria saida rejeitada'
Write-Host 'Todos os testes passaram. As pastas de teste ficam em test-output (ignorada pelo Git).'
