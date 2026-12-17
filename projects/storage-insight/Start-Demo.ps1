#requires -Version 5.1
[CmdletBinding()]
param([switch]$NoOpen)
$ErrorActionPreference = 'Stop'
& (Join-Path $PSScriptRoot 'New-DemoData.ps1')
& (Join-Path $PSScriptRoot 'Get-StorageReport.ps1') -Path (Join-Path $PSScriptRoot 'dados-demo') -OutputPath (Join-Path $PSScriptRoot 'relatorios') -OpenReport:(-not $NoOpen)
