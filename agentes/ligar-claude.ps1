# Liga .claude\skills a .agents\skills por uma juncao (nao exige administrador).
# Rode na raiz do projeto, uma vez por clone: o Git nao guarda juncoes.

$ErrorActionPreference = 'Stop'

$origem = Join-Path $PSScriptRoot '.agents\skills'
$link = Join-Path $PSScriptRoot '.claude\skills'

New-Item -ItemType Directory -Force $origem, (Split-Path $link) | Out-Null

if (Test-Path $link) {
  if ((Get-Item $link -Force).LinkType -eq 'Junction') {
    Write-Output 'Ja ligado.'
    return
  }
  throw "$link ja existe como pasta. Mova o conteudo para $origem, apague a pasta e rode de novo."
}

New-Item -ItemType Junction -Path $link -Target $origem | Out-Null
Write-Output "Ligado: $link -> $origem"
