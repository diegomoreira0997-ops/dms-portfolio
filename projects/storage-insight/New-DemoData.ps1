#requires -Version 5.1
<# Cria somente arquivos ficticios na pasta dados-demo do projeto. #>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot 'dados-demo'
$specs = @(
    @('Financeiro/orcamento.csv', 24000, 15),
    @('Financeiro/fechamento.txt', 18000, 45),
    @('Financeiro/exportacao-antiga.dat', 2100000, 420),
    @('Marketing/campanha.txt', 12000, 7),
    @('Marketing/video-demonstrativo.bin', 4200000, 90),
    @('Marketing/imagem-demonstrativa.bin', 900000, 30),
    @('Operacoes/inventario.csv', 48000, 5),
    @('Operacoes/log-aplicacao.log', 600000, 190),
    @('Operacoes/backup-demonstrativo.bin', 3100000, 400),
    @('Projetos/requisitos.txt', 16000, 10),
    @('Projetos/exportacao.json', 180000, 60),
    @('Projetos/arquivo-sem-extensao', 8000, 365),
    @('Projetos/subpasta com espacos/notas.txt', 4000, 2),
    @('Arquivo/registro-antigo.log', 1500000, 730),
    @('Arquivo/exportacao-historica.csv', 1200000, 500),
    @('Arquivo/vazio.txt', 0, 1)
)
$created = 0
foreach ($spec in $specs) {
    $path = Join-Path $root $spec[0]
    if (Test-Path -LiteralPath $path) { continue }
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
    # Texto explicito de demonstracao; .bin/.dat nao sao videos ou backups reais.
    $content = [Text.Encoding]::UTF8.GetBytes("DADO FICTICIO - STORAGE INSIGHT - sem informacao corporativa.`r`n")
    $stream = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
    try {
        $remaining = [long]$spec[1]
        while ($remaining -gt 0) {
            $length = [int][Math]::Min($remaining, $content.Length)
            $stream.Write($content, 0, $length)
            $remaining -= $length
        }
    } finally { $stream.Dispose() }
    [IO.File]::SetLastWriteTime($path, (Get-Date).AddDays(-[int]$spec[2]))
    $created++
}
Write-Host "Dados demonstrativos prontos: $created novos arquivos."
Write-Host "Pasta: $root"
