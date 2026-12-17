#requires -Version 5.1
<#
.SYNOPSIS
Inventaria uma pasta local e gera HTML, CSV e JSON, sem alterar os arquivos analisados.
.EXAMPLE
.\Get-StorageReport.ps1 -Path .\dados-demo -OutputPath .\relatorios
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$Path,
    [string]$OutputPath = (Join-Path $PSScriptRoot 'relatorios'),
    [ValidateRange(1,36500)][int]$StaleDays = 180,
    [ValidateRange(1,1000)][int]$Top = 10,
    [switch]$OpenReport
)
$ErrorActionPreference = 'Stop'
$source = Get-Item -LiteralPath $Path -Force
if (-not $source.PSIsContainer) { throw 'Path deve apontar para uma pasta.' }
if ($source.LinkType -in @('SymbolicLink','Junction')) { throw 'Selecione uma pasta real, nao um link ou junction.' }
$root = $source.FullName.TrimEnd([char[]]'\/')
$output = [IO.Path]::GetFullPath($OutputPath)
$separator = [IO.Path]::DirectorySeparatorChar
$rootPrefix = $root + $separator
$comparison = [StringComparison]::OrdinalIgnoreCase
if ($output.Equals($root,$comparison) -or $output.StartsWith($rootPrefix,$comparison)) {
    throw 'OutputPath deve ficar fora da pasta analisada para evitar incluir relatorios no inventario.'
}
$now = Get-Date
$files = New-Object 'System.Collections.Generic.List[object]'
$issues = New-Object 'System.Collections.Generic.List[object]'
$pending = New-Object 'System.Collections.Generic.Stack[string]'
$pending.Push($source.FullName)
$directoryCount = 0
$skippedLinks = 0
while ($pending.Count -gt 0) {
    $directory = $pending.Pop()
    try { $children = @(Get-ChildItem -LiteralPath $directory -Force -ErrorAction Stop) }
    catch {
        $relativeDirectory = if ($directory.Length -gt $rootPrefix.Length) { $directory.Substring($rootPrefix.Length) } else { '.' }
        $issues.Add([pscustomobject]@{ Path=$relativeDirectory; Reason='Nao foi possivel listar esta pasta.' })
        continue
    }
    $directoryCount++
    foreach ($item in $children) {
        # ReparsePoint tambem identifica arquivos OneDrive. LinkType distingue links reais.
        # Apenas metadados sao lidos: arquivos de nuvem nao sao abertos pelo inventario.
        if ($item.LinkType -in @('SymbolicLink','Junction')) { $skippedLinks++; continue }
        if ($item.PSIsContainer) { $pending.Push($item.FullName); continue }
        $relative = $item.FullName.Substring($rootPrefix.Length)
        $extension = if ($item.Extension) { $item.Extension.ToLowerInvariant() } else { '(sem extensao)' }
        $parts = $relative -split '[/\\]'
        $folder = if ($parts.Length -gt 1) { $parts[0] } else { '(raiz)' }
        $age = [Math]::Max(0,[Math]::Floor(($now - $item.LastWriteTime).TotalDays))
        $files.Add([pscustomobject]@{
            RelativePath=$relative; Folder=$folder; Extension=$extension
            Bytes=[long]$item.Length; ModifiedUtc=$item.LastWriteTimeUtc.ToString('o')
            AgeDays=[int]$age; Stale=($age -ge $StaleDays)
        })
    }
}
$total = [long]0
$staleBytes = [long]0
$staleCount = 0
foreach ($file in $files) { $total += $file.Bytes; if ($file.Stale) { $staleBytes += $file.Bytes; $staleCount++ } }
function Group-Storage([string]$Property) {
    @($files | Group-Object -Property $Property | ForEach-Object {
        [long]$size = 0
        foreach ($entry in $_.Group) { $size += $entry.Bytes }
        [pscustomobject]@{ Name=$_.Name; Count=$_.Count; Bytes=$size }
    } | Sort-Object @{Expression='Bytes';Descending=$true},Name)
}
$folders = @(Group-Storage 'Folder')
$extensions = @(Group-Storage 'Extension')
$largest = @($files | Sort-Object @{Expression='Bytes';Descending=$true},RelativePath | Select-Object -First $Top)
$summary = [ordered]@{
    SchemaVersion=1; SourceLabel=$source.Name; GeneratedUtc=$now.ToUniversalTime().ToString('o')
    FileCount=$files.Count; DirectoryCount=$directoryCount; TotalBytes=$total
    StaleDays=$StaleDays; StaleFileCount=$staleCount; StaleBytes=$staleBytes
    SkippedLinks=$skippedLinks; UnreadableDirectories=$issues.Count
    Folders=$folders; Extensions=$extensions; LargestFiles=$largest
}
[void][IO.Directory]::CreateDirectory($output)
$utf8 = New-Object Text.UTF8Encoding($true)
$csvPath = Join-Path $output 'inventario.csv'
if ($files.Count -gt 0) {
    $files | Sort-Object RelativePath | Export-Csv -LiteralPath $csvPath -NoTypeInformation -Encoding UTF8
} else { [IO.File]::WriteAllText($csvPath,'"RelativePath","Folder","Extension","Bytes","ModifiedUtc","AgeDays","Stale"' + "`r`n",$utf8) }
[IO.File]::WriteAllText((Join-Path $output 'resumo.json'),($summary | ConvertTo-Json -Depth 8),$utf8)
if ($issues.Count -gt 0) { $issues | Export-Csv -LiteralPath (Join-Path $output 'avisos.csv') -NoTypeInformation -Encoding UTF8 }
else { [IO.File]::WriteAllText((Join-Path $output 'avisos.csv'),'"Path","Reason"' + "`r`n",$utf8) }
function Encode-Html($Value) { [Net.WebUtility]::HtmlEncode([string]$Value) }
function Format-Size([long]$Bytes) {
    if ($Bytes -ge 1GB) { return ('{0:N2} GiB' -f ($Bytes / 1GB)) }
    if ($Bytes -ge 1MB) { return ('{0:N2} MiB' -f ($Bytes / 1MB)) }
    if ($Bytes -ge 1KB) { return ('{0:N2} KiB' -f ($Bytes / 1KB)) }
    return "$Bytes B"
}
function Render-Groups($Rows) {
    $result = foreach ($row in $Rows) {
        $percent = if ($total -gt 0) { [Math]::Round(100*$row.Bytes/$total,1) } else { 0 }
        $width = $percent.ToString([Globalization.CultureInfo]::InvariantCulture)
        '<tr><th scope="row">{0}</th><td>{1}</td><td>{2}</td><td><span class="bar" style="--value:{3}%"></span>{4}%</td></tr>' -f (Encode-Html $row.Name),$row.Count,(Format-Size $row.Bytes),$width,$percent
    }
    if (-not $result) { return '<tr><td colspan="4">Nenhum arquivo encontrado.</td></tr>' }
    return $result -join "`n"
}
$folderRows = Render-Groups $folders
$extensionRows = Render-Groups $extensions
$fileRows = @($largest | ForEach-Object {
    '<tr><th scope="row">{0}</th><td>{1}</td><td>{2}</td></tr>' -f (Encode-Html $_.RelativePath),(Format-Size $_.Bytes),$_.AgeDays
}) -join "`n"
if (-not $fileRows) { $fileRows = '<tr><td colspan="3">Nenhum arquivo encontrado.</td></tr>' }
$label = Encode-Html $source.Name
$html = @"
<!doctype html><html lang="pt-BR"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Storage Insight | $label</title>
<style>
:root{color-scheme:dark;font-family:Segoe UI,Arial,sans-serif;background:#07111f;color:#eef5ff}*{box-sizing:border-box}body{margin:0}main{max-width:1160px;margin:auto;padding:48px 24px}a{color:#59d9ef}header{border-bottom:1px solid #29405d;padding-bottom:30px}.eyebrow{color:#59d9ef;letter-spacing:.12em;font-size:14px}h1{font-size:clamp(32px,5vw,56px);margin:14px 0}h2{font-size:24px}p{color:#b8c9de;line-height:1.7}.metrics{display:grid;grid-template-columns:repeat(4,1fr);gap:16px;margin:30px 0}.metric,section{background:#0e1d31;border:1px solid #29405d;border-radius:16px;padding:24px}.metric strong{display:block;font-size:28px;color:#69e5ed;margin:12px 0}.metric span{color:#b8c9de;font-size:14px}section{margin:20px 0}.scroll{overflow-x:auto}table{border-collapse:collapse;width:100%;text-align:left;font-size:16px}th,td{padding:14px 12px;border-bottom:1px solid #29405d;overflow-wrap:anywhere}thead th{color:#b8c9de;font-size:14px}tbody th{font-weight:400;max-width:450px}.bar{display:block;height:6px;width:var(--value);min-width:0;background:linear-gradient(90deg,#33d9ef,#a47afa);border-radius:4px;margin-bottom:6px}footer{color:#b8c9de;font-size:14px;margin-top:28px}.notice{border-left:3px solid #a47afa;padding:8px 18px}@media(max-width:700px){.metrics{grid-template-columns:repeat(2,1fr)}main{padding:24px 16px}section{padding:18px}th,td{padding:12px 8px}}@media print{:root{color-scheme:light;background:white;color:#102030}section,.metric{background:white;break-inside:avoid}p,footer,.metric span{color:#345}a{color:#123}}
</style></head><body><main><header><div class="eyebrow">POWERSHELL / AUTOMACAO / DADOS</div><h1>Storage Insight</h1><p>Diagnostico de armazenamento local · Pasta: <strong>$label</strong><br>Gerado em $($now.ToString('dd/MM/yyyy HH:mm')) (horario do computador).</p></header>
<div class="metrics"><div class="metric">Volume logico<strong>$(Format-Size $total)</strong><span>Soma dos tamanhos dos arquivos</span></div><div class="metric">Inventario<strong>$($files.Count)</strong><span>arquivos em $directoryCount pastas lidas</span></div><div class="metric">Sem alteracao recente<strong>$staleCount</strong><span>arquivos ha pelo menos $StaleDays dias</span></div><div class="metric">Volume sem alteracao recente<strong>$(Format-Size $staleBytes)</strong><span>Para revisao, sem exclusao automatica</span></div></div>
<p class="notice">Analise somente de leitura. Idade considera a ultima modificacao, nao o ultimo acesso. Arquivo antigo nao significa arquivo dispensavel. Volume logico nao equivale ao espaco fisico em disco.</p>
<section><h2>Consumo por pasta</h2><p>Agrupamento pelo primeiro nivel abaixo da pasta analisada.</p><div class="scroll"><table><thead><tr><th>Pasta</th><th>Arquivos</th><th>Volume</th><th>Participacao</th></tr></thead><tbody>$folderRows</tbody></table></div></section>
<section><h2>Tipos de arquivo</h2><div class="scroll"><table><thead><tr><th>Extensao</th><th>Arquivos</th><th>Volume</th><th>Participacao</th></tr></thead><tbody>$extensionRows</tbody></table></div></section>
<section><h2>Maiores arquivos · ate $Top itens</h2><div class="scroll"><table><thead><tr><th>Caminho relativo</th><th>Volume</th><th>Dias sem alteracao</th></tr></thead><tbody>$fileRows</tbody></table></div></section>
<section><h2>Cobertura da analise</h2><p>Links simbolicos e junctions ignorados: $skippedLinks. Pastas que nao puderam ser lidas: $($issues.Count). Itens inacessiveis nao entram nos totais. Arquivos podem mudar durante a leitura; este relatorio nao e um snapshot transacional. Em pastas de nuvem, o tamanho logico nao indica se o conteudo esta disponivel localmente.</p><p><a href="inventario.csv" download>Baixar inventario CSV</a> · <a href="resumo.json" download>Baixar resumo JSON</a></p></section>
<footer>Projeto pessoal demonstrativo de Diego Silva, desenvolvido com apoio de IA. A execucao local nao usa APIs, credenciais ou servicos externos. Para compartilhar uma analise de arquivos reais, revise antes os nomes e caminhos presentes nos relatorios.</footer></main></body></html>
"@
$htmlPath = Join-Path $output 'relatorio.html'
[IO.File]::WriteAllText($htmlPath,$html,$utf8)
Write-Host "Relatorio: $htmlPath"
Write-Host "Arquivos: $($files.Count) | Bytes: $total | Pastas inacessiveis: $($issues.Count)"
if ($OpenReport) { Invoke-Item -LiteralPath $htmlPath }
[pscustomobject]@{ ReportPath=$htmlPath; FileCount=$files.Count; TotalBytes=$total; StaleCount=$staleCount; SkippedLinks=$skippedLinks }
