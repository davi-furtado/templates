<#
.SYNOPSIS
  Pos-instalacao do Windows unificada: escolhe entre modo "puro" ou "pessoal".

.DESCRIPTION
  Como rodar (PowerShell como Administrador, depois do primeiro login):
    powershell -ExecutionPolicy Bypass -File .\install.ps1

  Obs: o arquivo e ASCII de proposito (sem acentos), para o PowerShell 5.1
  nao se confundir com a codificacao.
#>

#Requires -RunAsAdministrator

$ErrorActionPreference = 'Continue'
$script:Failed = New-Object System.Collections.Generic.List[string]

# ---------------------------------------------------------------------------
# Perguntas ao usuario
# ---------------------------------------------------------------------------
function Read-YesNo {
    # Pergunta S/N ate receber uma resposta valida. Enter = valor padrao.
    param(
        [Parameter(Mandatory)][string]$Question,
        [bool]$Default = $false
    )
    $hint = if ($Default) { 'S/n' } else { 's/N' }
    while ($true) {
        $ans = (Read-Host "$Question [$hint]").Trim()
        if ($ans -eq '') { return $Default }
        if ($ans -match '^(s|sim|y|yes)$') { return $true }
        if ($ans -match '^(n|nao|no)$')    { return $false }
        Write-Host "  Resposta invalida. Digite S (sim) ou N (nao)." -ForegroundColor Yellow
    }
}

Clear-Host
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "        SCRIPT DE POS-INSTALACAO DO WINDOWS         " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " Escolha o perfil de instalacao:"
Write-Host "   [1] Windows Puro    - so o essencial (Chrome, LibreOffice, WhatsApp, Spotify...)"
Write-Host "   [2] Windows Pessoal - completo (Dev, IA, estudo, utilitarios, jogos e atalhos web)"
Write-Host ""
do {
    $opcao = (Read-Host "Digite 1 ou 2").Trim()
    if ($opcao -ne '1' -and $opcao -ne '2') {
        Write-Host "  Opcao invalida. Digite apenas 1 ou 2." -ForegroundColor Yellow
    }
} while ($opcao -ne '1' -and $opcao -ne '2')

Write-Host ""
Write-Host "--- Modo de instalacao ---" -ForegroundColor Cyan
Write-Host "  Silencioso: instala tudo sem janelas, sem precisar de cliques."
Write-Host "  Nao silencioso: abre o instalador de cada programa para voce acompanhar."
$script:Silent = Read-YesNo -Question "Deseja instalar os programas silenciosamente?" -Default $true

# ---------------------------------------------------------------------------
# Git e GitHub (somente no modo Pessoal)
# ---------------------------------------------------------------------------
$GitUserName  = 'Davi Reis Furtado'
$GitUserEmail = 'davifurtado.r@gmail.com'
$script:GenerateSshKey = $false
$script:GhUseSsh       = $false

if ($opcao -eq '2') {
    Write-Host ""
    Write-Host "--- Configuracao do Git (pressione Enter para manter o valor entre colchetes) ---" -ForegroundColor Cyan
    $inputName = Read-Host "Nome para os commits do Git [$GitUserName]"
    if (-not [string]::IsNullOrWhiteSpace($inputName)) { $GitUserName = $inputName.Trim() }

    do {
        $inputEmail = (Read-Host "E-mail para os commits do Git [$GitUserEmail]").Trim()
        if ($inputEmail -eq '') { break }
        if ($inputEmail -match '^[^@\s]+@[^@\s]+\.[^@\s]+$') { $GitUserEmail = $inputEmail; break }
        Write-Host "  E-mail invalido. Exemplo: nome@dominio.com" -ForegroundColor Yellow
    } while ($true)

    Write-Host ""
    Write-Host "--- GitHub e SSH ---" -ForegroundColor Cyan
    Write-Host "  A chave SSH permite usar o GitHub sem digitar senha a cada push."
    Write-Host "  Se voce aceitar: o script cria a chave, entra no GitHub pelo navegador (gh),"
    Write-Host "  cadastra a chave e testa a conexao. Voce define a senha da chave na hora."
    $script:GenerateSshKey = Read-YesNo -Question "Gerar chave SSH e cadastrar no GitHub?" -Default $false
    Write-Host ""
    Write-Host "  O gh (GitHub CLI) clona e envia repositorios por HTTPS ou SSH."
    $script:GhUseSsh = Read-YesNo -Question "Usar SSH como protocolo padrao no gh?" -Default $false
}

# ---------------------------------------------------------------------------
# Funcoes auxiliares compartilhadas
# ---------------------------------------------------------------------------

function Update-SessionPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machine;$user"
}

# Instaladores diretos (usados quando o winget nao instala o app).
# Chave = Id do winget. Campos:
#   Url      = link fixo do instalador; OU
#   Repo+Match = repositorio GitHub (ultima release) + regex do nome do arquivo
#   Args     = argumentos de instalacao silenciosa (.exe), usados so se o usuario escolher modo silencioso
$script:DirectInstallers = @{
    'Valve.Steam'                  = @{ Url = 'https://cdn.fastly.steamstatic.com/client/installer/SteamSetup.exe'; Args = '/S' }
    'Google.Chrome'                = @{ Url = 'https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi' }
    'Microsoft.VisualStudioCode'   = @{ Url = 'https://code.visualstudio.com/sha/download?build=stable&os=win32-x64'; Args = '/VERYSILENT /NORESTART /MERGETASKS=!runcode'; FileName = 'VSCodeSetup.exe' }
    'RamenSoftware.Windhawk'       = @{ Repo = 'ramensoftware/windhawk'; Match = '^windhawk_setup\.exe$'; Args = '/S' }
    'Git.Git'                      = @{ Repo = 'git-for-windows/git'; Match = '^Git-.*-64-bit\.exe$'; Args = '/VERYSILENT /NORESTART' }
    'GitHub.cli'                   = @{ Repo = 'cli/cli'; Match = '_windows_amd64\.msi$' }
    'Obsidian.Obsidian'            = @{ Repo = 'obsidianmd/obsidian-releases'; Match = '^Obsidian-[\d\.]+\.exe$'; Args = '/S' }
    'LocalSend.LocalSend'          = @{ Repo = 'localsend/localsend'; Match = 'windows-x86-64\.exe$'; Args = '/VERYSILENT /NORESTART' }
    'Docker.DockerDesktop'         = @{ Url = 'https://desktop.docker.com/win/main/amd64/Docker%20Desktop%20Installer.exe'; Args = 'install --quiet --accept-license'; FileName = 'DockerDesktopInstaller.exe' }
    'Google.GoogleDrive'           = @{ Url = 'https://dl.google.com/drive-file-stream/GoogleDriveSetup.exe'; Args = '--silent --desktop_shortcut' }
    'AnyDeskSoftwareGmbH.AnyDesk'  = @{ Url = 'https://download.anydesk.com/AnyDesk.exe'; Args = '--install "C:\Program Files (x86)\AnyDesk" --silent --create-shortcuts --create-desktop-icon' }
}

function Install-DirectDownload {
    # Baixa e instala o app direto do site oficial (mesmo esquema da JetBrains Mono).
    param([Parameter(Mandatory)][string]$Id)

    $spec = $script:DirectInstallers[$Id]
    if (-not $spec) { return $false }

    Write-Host ">> $Id (download direto)" -ForegroundColor Cyan
    $tmp = Join-Path $env:TEMP "direct-install-$($Id -replace '[^\w\.-]', '_')"
    try {
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
        New-Item -ItemType Directory -Path $tmp -Force | Out-Null
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

        $url = $spec.Url
        if ($spec.Repo) {
            $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$($spec.Repo)/releases/latest" `
                -Headers @{ 'User-Agent' = 'install-ps1' } -UseBasicParsing
            $asset = $rel.assets | Where-Object { $_.name -match $spec.Match } | Select-Object -First 1
            if (-not $asset) { throw "Nenhum arquivo da release combina com '$($spec.Match)'" }
            $url  = $asset.browser_download_url
            $name = $asset.name
        } elseif ($spec.FileName) {
            $name = $spec.FileName
        } else {
            $name = [IO.Path]::GetFileName(([Uri]$url).AbsolutePath)
        }

        $file = Join-Path $tmp $name
        Invoke-WebRequest -Uri $url -OutFile $file -UseBasicParsing

        if ($file -like '*.msi') {
            $msiMode = if ($script:Silent) { '/qn /norestart' } else { '' }
            $p = Start-Process msiexec.exe -ArgumentList "/i `"$file`" $msiMode" -Wait -PassThru
        } elseif ($script:Silent -and $spec.Args) {
            $p = Start-Process $file -ArgumentList $spec.Args -Wait -PassThru
        } else {
            $p = Start-Process $file -Wait -PassThru
        }
        # 0 = ok ; 3010 = ok, requer reinicio
        if ($p.ExitCode -ne 0 -and $p.ExitCode -ne 3010) { throw "instalador retornou codigo $($p.ExitCode)" }

        Write-Host "$Id instalado via download direto." -ForegroundColor Green
        return $true
    } catch {
        Write-Warning "Falha no download direto de ${Id}: $_"
        return $false
    } finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Install-WingetApp {
    param(
        [Parameter(Mandatory)][string]$Id,
        [string]$Source = 'winget'
    )
    Write-Host ">> $Id ($Source)" -ForegroundColor Cyan
    $mode = if ($script:Silent) { '--silent' } else { '--interactive' }
    winget install --id $Id --exact --source $Source $mode `
        --accept-package-agreements --accept-source-agreements
    # -1978335189 / -1978335135 = ja instalado ou sem atualizacao aplicavel
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189 -and $LASTEXITCODE -ne -1978335135) {
        Write-Warning "Falhou no winget: $Id (codigo $LASTEXITCODE)"
        # Plano B: baixar e instalar direto do site oficial
        if ($Source -eq 'winget' -and (Install-DirectDownload -Id $Id)) { return }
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
        @{ Name = 'GitHub'; Url = 'https://github.com' },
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

function Set-GitHubSsh {
    # Gera a chave SSH (comentario = usuario@NOME-DO-COMPUTADOR), registra no GitHub
    # via gh e valida a conexao. Depois, se pedido, deixa o gh usando ssh por padrao.
    Write-Host ">> GitHub: chave SSH" -ForegroundColor Cyan

    if ($script:GenerateSshKey) {
        if (-not (Get-Command ssh-keygen -ErrorAction SilentlyContinue)) {
            Write-Warning "ssh-keygen nao encontrado; chave SSH pulada."
            $script:Failed.Add('Chave SSH (ssh-keygen nao encontrado)')
        } else {
            $sshDir = Join-Path $env:USERPROFILE '.ssh'
            $key    = Join-Path $sshDir 'id_ed25519'
            New-Item -ItemType Directory -Path $sshDir -Force | Out-Null

            if (Test-Path $key) {
                Write-Host "Ja existe $key; mantendo a chave atual." -ForegroundColor Yellow
            } else {
                $comment = "$env:USERNAME@$env:COMPUTERNAME"
                Write-Host "Criando a chave SSH ($comment)." -ForegroundColor Cyan
                Write-Host "O ssh-keygen vai pedir uma SENHA (frase secreta) para proteger a chave:" -ForegroundColor Cyan
                Write-Host "  - O que voce digitar nao aparece na tela (e normal) e o script nao guarda a senha." -ForegroundColor Cyan
                Write-Host "  - Enter em branco = chave SEM senha (qualquer pessoa com acesso ao arquivo a usa)." -ForegroundColor Yellow
                ssh-keygen -t ed25519 -C $comment -f $key
                if ($LASTEXITCODE -ne 0 -or -not (Test-Path $key)) {
                    Write-Warning "Falha ao gerar a chave SSH."
                    $script:Failed.Add('Chave SSH (ssh-keygen)')
                }
            }

            if (Test-Path $key) {
                # ssh-agent (servico do Windows) para nao pedir a senha toda hora
                try {
                    Set-Service -Name ssh-agent -StartupType Automatic -ErrorAction Stop
                    Start-Service -Name ssh-agent -ErrorAction Stop
                    Write-Host "Adicionando a chave ao ssh-agent (se tiver senha, digite-a para nao precisar repetir)..." -ForegroundColor Cyan
                    ssh-add $key
                } catch {
                    Write-Warning "Nao consegui iniciar o ssh-agent: $_"
                }

                # Registrar e validar no GitHub
                if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
                    Write-Warning "gh nao encontrado; chave nao enviada ao GitHub."
                    $script:Failed.Add('Chave SSH (gh nao encontrado)')
                } else {
                    gh auth status *> $null
                    if ($LASTEXITCODE -ne 0) {
                        Write-Host "Voce ainda nao esta logado no GitHub. Siga as instrucoes: copie o codigo mostrado e autorize no navegador." -ForegroundColor Cyan
                        gh auth login --hostname github.com --git-protocol ssh --web --scopes admin:public_key
                    } else {
                        gh auth refresh --hostname github.com --scopes admin:public_key
                    }

                    gh ssh-key add "$key.pub" --title $env:COMPUTERNAME
                    if ($LASTEXITCODE -ne 0) {
                        Write-Warning "Nao consegui enviar a chave ao GitHub (ou ela ja esta cadastrada)."
                    }

                    # Validacao: o GitHub responde "successfully authenticated" (codigo de saida 1 e normal)
                    $out = ssh -T git@github.com -o StrictHostKeyChecking=accept-new 2>&1 | Out-String
                    if ($out -match 'successfully authenticated') {
                        $script:SshValidated = $true
                        Write-Host "Chave SSH validada no GitHub: $($out.Trim())" -ForegroundColor Green
                    } else {
                        Write-Warning "Chave SSH NAO validada no GitHub: $($out.Trim())"
                        $script:Failed.Add('Chave SSH (validacao no GitHub)')
                    }
                }
            }
        }
    }

    if ($script:GhUseSsh) {
        if (Get-Command gh -ErrorAction SilentlyContinue) {
            gh config set git_protocol ssh --host github.com
            Write-Host "gh configurado para usar ssh por padrao." -ForegroundColor Green
        } else {
            Write-Warning "gh nao encontrado; protocolo padrao nao alterado."
            $script:Failed.Add('gh config git_protocol (gh nao encontrado)')
        }
    }
}

function Install-NpmGlobals {
    Write-Host ">> Pacotes globais do npm" -ForegroundColor Cyan
    if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
        Write-Warning "npm nao encontrado; pacotes globais pulados."
        $script:Failed.Add('npm globais (npm nao encontrado)')
        return
    }

    $npmPackages = @(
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
    Install-WingetApp -Id '9NCBCSZSJRSB' -Source 'msstore'   # Spotify

    Install-JetBrainsMono
    Set-TerminalAutocomplete
    Update-SessionPath

} else {
    Write-Host "`n[Modo Selecionado] Windows Pessoal (Completo)" -ForegroundColor Yellow

    # --- 1) Base de desenvolvimento ---
    $devApps = @(
        'Google.Chrome',
        'Git.Git',
        'GitHub.cli',
        'OpenJS.NodeJS.LTS',
        'Python.PythonInstallManager',
        'astral-sh.uv',
        'Microsoft.VisualStudioCode',
        'SQLite.SQLite',
        'PostgreSQL.PostgreSQL.17',
        'Docker.DockerDesktop',
        'Microsoft.WSL',
        'RubyInstallerTeam.Ruby.4.0',
        'StrawberryPerl.StrawberryPerl',
        'MSYS2.MSYS2',
        'MiKTeX.MiKTeX',
        'yt-dlp.yt-dlp',
        'Microsoft.PowerShell'
    )
    foreach ($id in $devApps) { Install-WingetApp -Id $id }
    Update-SessionPath

    # --- 2) Assistentes de IA (via Winget) ---
    $aiApps = @(
        'Anthropic.Claude',
        'OpenAI.Codex',
        'GitHub.Copilot',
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
        'BlackmagicDesign.DaVinciResolve', # nao publicado no winget nesta maquina; falha sera informada
        'Canva.Canva',
        'Canva.Affinity', # Affinity
        'FlorianHeidenreich.Mp3tag',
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
        'AnyDeskSoftwareGmbH.AnyDesk',
        'Valve.Steam'
    )
    foreach ($id in $utilApps) { Install-WingetApp -Id $id }

    # --- 5) Aplicativos via Microsoft Store (msstore) ---
    $msstoreApps = @(
        '9NKSQGP7F2NH',    # WhatsApp
        '9PKTQ5699M62',    # iCloud
        '9PLM9XGG6VKS',    # ChatGPT
        '9NCBCSZSJRSB'     # Spotify
    )
    foreach ($id in $msstoreApps) {
        Install-WingetApp -Id $id -Source 'msstore'
    }

    # --- 6) Pos-configuracao ---
    Update-SessionPath
    Set-GitGlobalConfig
    Set-GitHubSsh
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

# ---------------------------------------------------------------------------
# Lembrete: tarefas manuais
# ---------------------------------------------------------------------------
Write-Host ""
Write-Host "=== LEMBRETE: TAREFAS MANUAIS ===" -ForegroundColor Magenta
Write-Host "1) Ative o Windows, caso nao tenha sido ativado automaticamente (Configuracoes > Sistema > Ativacao)." -ForegroundColor Yellow
Write-Host "2) Configure o Windhawk com os mods e opcoes de windows-installation\windhawk-config.txt." -ForegroundColor Yellow
Write-Host "3) Instale o DaVinci Resolve: https://www.blackmagicdesign.com/products/davinciresolve" -ForegroundColor Yellow
Write-Host "4) Instale o Wireless Device Battery Monitor: https://github.com/krisgfx9/Wireless-Device-Battery-Monitor" -ForegroundColor Yellow
# ---------------------------------------------------------------------------
# Lembrete: chave SSH (copia a chave publica para o clipboard)
# ---------------------------------------------------------------------------
$sshPub = Join-Path $env:USERPROFILE '.ssh\id_ed25519.pub'
if ($opcao -eq '2' -and $script:GenerateSshKey -and (Test-Path $sshPub)) {
    Get-Content $sshPub -Raw | Set-Clipboard
    Write-Host ""
    Write-Host "=== CHAVE SSH ===" -ForegroundColor Magenta
    Write-Host "Sua chave publica ja esta no clipboard (Ctrl+V)." -ForegroundColor Green
    if ($script:SshValidated) {
        Write-Host "A chave ja foi cadastrada e validada no GitHub." -ForegroundColor Green
    } else {
        Write-Host "5) LEMBRE-SE de criar a chave no GitHub: https://github.com/settings/ssh/new" -ForegroundColor Yellow
        Write-Host "   (titulo sugerido: $env:COMPUTERNAME ; tipo: Authentication Key)" -ForegroundColor Yellow
        Write-Host "6) Depois valide a chave com o comando abaixo (a resposta deve conter 'successfully authenticated'):" -ForegroundColor Yellow
        Write-Host "   ssh -T git@github.com" -ForegroundColor Cyan
    }
}
