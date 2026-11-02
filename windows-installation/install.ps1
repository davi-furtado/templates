<#
.SYNOPSIS
  Pos-instalacao do Windows unificada: escolhe entre modo "puro" ou "pessoal".

.DESCRIPTION
  Como rodar (PowerShell como Administrador, depois do primeiro login):
    powershell -ExecutionPolicy Bypass -File .\install.ps1

  Obs: o arquivo e ASCII de proposito (sem acentos), para o PowerShell 5.1
  nao se confundir com a codificacao.
#
# Citação:[cite: 1]
#>

#Requires -RunAsAdministrator

$ErrorActionPreference = 'Continue'
$script:Failed = New-Object System.Collections.Generic.List[string]

# ---------------------------------------------------------------------------
# Menu Interativo Inicial
# ---------------------------------------------------------------------------
Clear-Host
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "        SCRIPT DE POS-INSTALACAO DO WINDOWS         " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " Escolha o perfil de instalacao:"
Write-Host "   [1] Windows Puro (So o essencial: Chrome, LibreOffice, etc.)"
Write-Host "   [2] Windows Pessoal (Completo: Dev, IA, Estudo, Apps e PWAs)"
Write-Host ""
$opcao = Read-Host "Digite o numero da opcao desejada (1 ou 2)"

if ($opcao -ne '1' -and $opcao -ne '2') {
    Write-Error "Opcao invalida. Execute o script novamente e escolha 1 ou 2."
    exit 1
}

# ---------------------------------------------------------------------------
# Captura de Nome e E-mail do Git (para o modo Pessoal)
# ---------------------------------------------------------------------------
$GitUserName  = 'Davi Reis Furtado'
$GitUserEmail = 'davifurtado.r@gmail.com'

if ($opcao -eq '2') {
    Write-Host ""
    Write-Host "--- Configuracao do Git ---" -ForegroundColor Cyan
    $inputName = Read-Host "Digite seu nome para o Git [$GitUserName]"
    if (-not [string]::IsNullOrWhiteSpace($inputName)) { $GitUserName = $inputName }

    $inputEmail = Read-Host "Digite seu e-mail para o Git [$GitUserEmail]"
    if (-not [string]::IsNullOrWhiteSpace($inputEmail)) { $GitUserEmail = $inputEmail }
}

# ---------------------------------------------------------------------------
# Funcoes auxiliares compartilhadas
# ---------------------------------------------------------------------------

function Update-SessionPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machine;$user"
}

function Install-WingetApp {
    param(
        [Parameter(Mandatory)][string]$Id,
        [string]$Source = 'winget'
    )
    Write-Host ">> $Id ($Source)" -ForegroundColor Cyan
    winget install --id $Id --exact --source $Source --silent `
        --accept-package-agreements --accept-source-agreements
    # -1978335189 / -1978335135 = ja instalado ou sem atualizacao aplicavel
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189 -and $LASTEXITCODE -ne -1978335135) {
        Write-Warning "Falhou: $Id (codigo $LASTEXITCODE)"
        $script:Failed.Add("$Id [$Source]")
    }
}

function Install-JetBrainsMono {
    Write-Host ">> JetBrains Mono (download direto)" -ForegroundColor Cyan
    $url = 'https://download.jetbrains.com/fonts/JetBrainsMono-2.304.zip'
    $zip = Join-Path $env:TEMP 'JetBrainsMono.zip'
    $tmp = Join-Path $env:TEMP 'JetBrainsMono'
    try {
        Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
        Expand-Archive -Path $zip -DestinationPath $tmp -Force

        $dest = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'
        New-Item -ItemType Directory -Path $dest -Force | Out-Null
        $reg = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\Fonts'

        $targetFolder = Join-Path $tmp 'fonts\variable'
        if (-not (Test-Path $targetFolder)) {
            $targetFolder = $tmp
        }

        Get-ChildItem -Path $targetFolder -Recurse -Filter '*.ttf' |
            ForEach-Object {
                $target = Join-Path $dest $_.Name
                Copy-Item -Path $_.FullName -Destination $target -Force
                New-ItemProperty -Path $reg -Name "$($_.BaseName) (TrueType)" `
                    -Value $target -PropertyType String -Force | Out-Null
            }
        Write-Host "JetBrains Mono instalada (usuario atual)." -ForegroundColor Green
    } catch {
        Write-Warning "Falha ao instalar JetBrains Mono: $_"
        $script:Failed.Add('JetBrains Mono (download)')
    }
}

function Set-TerminalAutocomplete {
    Write-Host ">> Autocomplete do terminal (PSReadLine)" -ForegroundColor Cyan

    try {
        Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser | Out-Null
        Install-Module -Name PSReadLine -Scope CurrentUser -Force -AllowClobber -SkipPublisherCheck
    } catch {
        Write-Warning "Nao consegui atualizar o modulo PSReadLine: $_"
    }

    $marker = '# >>> autocomplete (install script) >>>'
    $block = @'
# >>> autocomplete (install script) >>>
if ($Host.Name -eq 'ConsoleHost') {
    try {
        Import-Module PSReadLine -MinimumVersion 2.2.0 -ErrorAction Stop
        Set-PSReadLineOption -PredictionSource History
        Set-PSReadLineOption -PredictionViewStyle ListView
        Set-PSReadLineOption -EditMode Windows
        Set-PSReadLineKeyHandler -Key Tab -Function MenuComplete
    } catch { }
}
# <<< autocomplete (install script) <<<
'@

    $docs = [Environment]::GetFolderPath('MyDocuments')
    $profiles = @(
        (Join-Path $docs 'WindowsPowerShell\profile.ps1'),
        (Join-Path $docs 'PowerShell\profile.ps1')
    )
    foreach ($p in $profiles) {
        New-Item -ItemType Directory -Path (Split-Path $p) -Force | Out-Null
        $already = (Test-Path $p) -and (Select-String -Path $p -SimpleMatch $marker -Quiet)
        if (-not $already) {
            Add-Content -Path $p -Value "`r`n$block" -Encoding UTF8
        }
    }
    Write-Host "Autocomplete configurado (vale para novas janelas do terminal)." -ForegroundColor Green
}

function New-ChromeAppShortcuts {
    Write-Host ">> Atalhos de apps web do Chrome" -ForegroundColor Cyan
    $chrome = @(
        "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
        "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
        "$env:LOCALAPPDATA\Google\Chrome\Application\chrome.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1

    if (-not $chrome) {
        Write-Warning "Chrome nao encontrado; atalhos nao criados."
        $script:Failed.Add('Atalhos Chrome (Chrome nao encontrado)')
        return
    }

    $apps = @(
        @{ Name = 'YouTube';     Url = 'https://www.youtube.com' },
        @{ Name = 'Google Meet'; Url = 'https://meet.google.com' },
        @{ Name = 'Padre Paulo Ricardo'; Url = 'https://padrepauloricardo.org' },
        @{ Name = 'csTimer';     Url = 'https://cstimer.net' },
        @{ Name = 'HTTPie';      Url = 'https://httpie.io/app' },
        @{ Name = 'Schema3D';    Url = 'https://schema3d.com' },
        @{ Name = 'Gmail';       Url = 'https://mail.google.com' }
    )
    $folders = @( [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs') )
    $shell = New-Object -ComObject WScript.Shell
    foreach ($folder in $folders) {
        foreach ($app in $apps) {
            $lnk = $shell.CreateShortcut((Join-Path $folder "$($app.Name).lnk"))
            $lnk.TargetPath   = $chrome
            $lnk.Arguments    = "--app=$($app.Url)"
            $lnk.IconLocation = "$chrome,0"
            $lnk.Save()
        }
    }
    Write-Host "Atalhos criados na Area de Trabalho e no Menu Iniciar." -ForegroundColor Green
}

function Set-GitGlobalConfig {
    Write-Host ">> Configuracao global do Git" -ForegroundColor Cyan
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Write-Warning "Git nao encontrado no PATH; configuracao pulada."
        $script:Failed.Add('Configuracao do Git (git nao encontrado)')
        return
    }
    git config --global user.name  $GitUserName
    git config --global user.email $GitUserEmail
    git config --global init.defaultBranch main
    git config --global core.autocrlf input
    git config --global core.eol lf
    Write-Host "Git: $GitUserName <$GitUserEmail>, branch main, fim de linha LF." -ForegroundColor Green
}

function Install-NpmGlobals {
    Write-Host ">> Pacotes globais do npm" -ForegroundColor Cyan
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
        Write-Warning "npm nao encontrado; pacotes globais pulados."
        $script:Failed.Add('npm globais (npm nao encontrado)')
        return
    }

    $npmPackages = @(
        '@google/gemini-cli',
        '@github/copilot',
        '@anthropic-ai/claude-code'
    )

    foreach ($pkg in $npmPackages) {
        Write-Host "Instalando pacote npm: $pkg..." -ForegroundColor DarkCyan
        npm install -g $pkg
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Falhou: npm install -g $pkg"
            $script:Failed.Add("npm: $pkg")
        }
    }
}

function Install-RubyJekyll {
    Write-Host ">> Ruby: toolchain + Jekyll + Bundler" -ForegroundColor Cyan
    if (-not (Get-Command ridk -ErrorAction SilentlyContinue)) {
        Write-Warning "ridk nao encontrado (Ruby nao instalou?); Jekyll pulado."
        $script:Failed.Add('Jekyll (Ruby nao encontrado)')
        return
    }
    ridk install 3
    Update-SessionPath
    gem install jekyll bundler --no-document
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Falhou: gem install jekyll bundler"
        $script:Failed.Add('gem: jekyll bundler')
    }
}

function Install-Msys2Gcc {
    Write-Host ">> gcc via MSYS2 (UCRT64)" -ForegroundColor Cyan
    $bash = 'C:\msys64\usr\bin\bash.exe'
    if (-not (Test-Path $bash)) {
        Write-Warning "MSYS2 nao encontrado em C:\msys64; gcc pulado."
        $script:Failed.Add('gcc (MSYS2 nao encontrado)')
        return
    }
    & $bash -lc 'pacman -Syu --noconfirm'
    & $bash -lc 'pacman -S --noconfirm --needed mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-gdb mingw-w64-ucrt-x86_64-make'
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "pacman retornou erro ao instalar o gcc."
        $script:Failed.Add('gcc (pacman)')
    }

    $gccBin = 'C:\msys64\ucrt64\bin'
    $userPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (($userPath -split ';') -notcontains $gccBin) {
        [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $gccBin), 'User')
    }
    Update-SessionPath
}

# ---------------------------------------------------------------------------
# Validacao do Winget
# ---------------------------------------------------------------------------
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
    Write-Error "winget nao encontrado. Atualize o 'App Installer' pela Microsoft Store e rode de novo."
    exit 1
}

Write-Host "Atualizando fontes do winget..." -ForegroundColor Green
winget source update

# ---------------------------------------------------------------------------
# Execucao Conforme Escolha do Usuario
# ---------------------------------------------------------------------------
if ($opcao -eq '1') {
    Write-Host "`n[Modo Selecionado] Windows Puro" -ForegroundColor Yellow

    $wingetApps = @(
        'Google.Chrome',
        'TheDocumentFoundation.LibreOffice',
        'FlorianHeidenreich.Mp3tag',
        'RamenSoftware.Windhawk'
    )
    foreach ($id in $wingetApps) { Install-WingetApp -Id $id }

    Install-WingetApp -Id '9NKSQGP7F2NH' -Source 'msstore'   # WhatsApp
    Install-WingetApp -Id '9NC082S61VL1' -Source 'msstore'   # Spotify

    Install-JetBrainsMono
    Set-TerminalAutocomplete
    Update-SessionPath

} else {
    Write-Host "`n[Modo Selecionado] Windows Pessoal (Completo)" -ForegroundColor Yellow

    # --- 1) Base de desenvolvimento ---
    $devApps = @(
        'Google.Chrome',
        'Git.Git',
        'GitHub.GitHubDesktop',
        'OpenJS.NodeJS.LTS',
        'Python.Python.3',
        'astral-sh.uv',
        'Microsoft.VisualStudioCode',
        'SQLite.SQLite',
        'PostgreSQL.PostgreSQL.17',
        'Docker.DockerDesktop',
        'Microsoft.WSL',               # <-- Adicionado WSL aqui
        'Oracle.VirtualBox',           # <-- Adicionado VirtualBox aqui
        'RubyInstallerTeam.Ruby.4.0',
        'StrawberryPerl.StrawberryPerl',
        'MSYS2.MSYS2',
        'MiKTeX.MiKTeX',
        'yt-dlp.yt-dlp',
        'Microsoft.PowerShell'
    )
    foreach ($id in $devApps) { Install-WingetApp -Id $id }
    Update-SessionPath

    # --- 2) Assistentes de IA e Ferramentas Cloud (Via Winget) ---
    $aiApps = @(
        'Anthropic.Claude',
        'GitHub.Copilot',
        'GitHub.CopilotApp',
        'GitHub.cli',
        'Google.GeminiDesktop'
    )
    foreach ($id in $aiApps) { Install-WingetApp -Id $id }

    # --- 3) Produtividade, estudo e criacao ---
    $productivityApps = @(
        'Obsidian.Obsidian',
        'Notion.Notion',
        'TheDocumentFoundation.LibreOffice',
        'Xournal++.Xournal++',
        'GeoGebra.CalculatorSuite',
        'OBSProject.OBSStudio',
        'BlackmagicDesign.DaVinciResolve',
        'Canva.Canva',
        'Canva.Affinity',
        'Mp3tag.Mp3tag',
        'RamenSoftware.Windhawk',
        'Wacom.WacomTabletDriver'
    )
    foreach ($id in $productivityApps) { Install-WingetApp -Id $id }

    # --- 4) Utilitarios, nuvem e jogos ---
    $utilApps = @(
        'LocalSend.LocalSend',
        'Rufus.Rufus',
        'Ventoy.Ventoy',
        'Google.GoogleDrive',
        'Valve.Steam'
    )
    foreach ($id in $utilApps) { Install-WingetApp -Id $id }

    # --- 5) Aplicativos via Microsoft Store (msstore) ---
    $msstoreApps = @(
        '9NKSQGP7F2NH',    # WhatsApp
        '9PKTQ5699M62',    # iCloud
        '9NT1R1C2HH7J',    # ChatGPT
        '9NC082S61VL1'     # Spotify
    )
    foreach ($id in $msstoreApps) {
        Install-WingetApp -Id $id -Source 'msstore'
    }

    # --- 6) Pos-configuracao ---
    Update-SessionPath
    Set-GitGlobalConfig
    Install-NpmGlobals
    Install-RubyJekyll
    Install-Msys2Gcc
    Install-JetBrainsMono
    Set-TerminalAutocomplete
    New-ChromeAppShortcuts
}

# ---------------------------------------------------------------------------
# Resumo Final
# ---------------------------------------------------------------------------
Write-Host ""
if ($script:Failed.Count -gt 0) {
    Write-Host "Itens que falharam durante a instalacao:" -ForegroundColor Yellow
    $script:Failed | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
} else {
    Write-Host "Tudo instalado sem erros!" -ForegroundColor Green
}
Write-Host ""
Write-Host "Reinicie o PC (ou feche e abra o terminal) para finalizar as alteracoes do PATH/Apps." -ForegroundColor Green