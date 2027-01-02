<#
.SYNOPSIS
  Pos-instalacao do Windows: abre direto a janela de selecao, onde voce marca o que instalar.

.DESCRIPTION
  Como rodar (PowerShell como Administrador, depois do primeiro login):
    powershell -ExecutionPolicy Bypass -File .\install.ps1

  O que ja estiver instalado aparece numa segunda janela, antes de qualquer
  instalacao, e voce escolhe item por item: manter, instalar de novo ou substituir.

  Obs: o arquivo e ASCII de proposito (sem acentos), para o PowerShell 5.1
  nao se confundir com a codificacao.
#>

#Requires -RunAsAdministrator

$ErrorActionPreference = 'Continue'
$script:Failed = New-Object System.Collections.Generic.List[string]
$script:NotInstalled = New-Object System.Collections.Generic.List[object]   # vai para a pasta Downloads

# ---------------------------------------------------------------------------
# Catalogo: tudo o que o script sabe instalar/configurar
#   G = grupo (como aparece na janela)   T = winget | msstore | task
#   Id = id do pacote (ou nome da tarefa)   N = nome exibido
#   D = $true se o item ja vem marcado na janela de selecao
# ---------------------------------------------------------------------------
$script:Catalog = @(
    @{ G='Essenciais'; T='winget';  Id='Google.Chrome';                      N='Google Chrome';                         D=$true }
    @{ G='Essenciais'; T='winget';  Id='TheDocumentFoundation.LibreOffice';  N='LibreOffice';                           D=$true }
    @{ G='Essenciais'; T='winget';  Id='FlorianHeidenreich.Mp3tag';          N='Mp3tag';                                D=$true }
    @{ G='Essenciais'; T='winget';  Id='RamenSoftware.Windhawk';             N='Windhawk';                              D=$true }
    @{ G='Essenciais'; T='msstore'; Id='9NKSQGP7F2NH';                       N='WhatsApp (Microsoft Store)';            D=$true }
    @{ G='Essenciais'; T='msstore'; Id='9NCBCSZSJRSB';                       N='Spotify (Microsoft Store)';             D=$true }

    @{ G='Desenvolvimento'; T='winget'; Id='Git.Git';                        N='Git';                                   D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='GitHub.cli';                     N='GitHub CLI (gh)';                       D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='OpenJS.NodeJS.LTS';              N='Node.js LTS';                           D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='Python.PythonInstallManager';    N='Python (Install Manager)';              D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='astral-sh.uv';                   N='uv (Python)';                           D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='Microsoft.VisualStudioCode';     N='Visual Studio Code';                    D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='SQLite.SQLite';                  N='SQLite';                                D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='PostgreSQL.PostgreSQL.17';       N='PostgreSQL 17';                         D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='Docker.DockerDesktop';           N='Docker Desktop';                        D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='Microsoft.WSL';                  N='WSL';                                   D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='Rustlang.Rustup';                N='Rust (rustup)';                         D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='RubyInstallerTeam.Ruby.4.0';     N='Ruby 4.0';                              D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='StrawberryPerl.StrawberryPerl';  N='Strawberry Perl';                       D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='MSYS2.MSYS2';                    N='MSYS2';                                 D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='MiKTeX.MiKTeX';                  N='MiKTeX (LaTeX)';                        D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='yt-dlp.yt-dlp';                  N='yt-dlp';                                D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='Microsoft.PowerShell';           N='PowerShell 7';                          D=$true }

    @{ G='Inteligencia artificial'; T='winget';  Id='Anthropic.Claude';      N='Claude (desktop)';                      D=$true }
    @{ G='Inteligencia artificial'; T='winget';  Id='OpenAI.Codex';          N='Codex';                                 D=$true }
    @{ G='Inteligencia artificial'; T='msstore'; Id='9PLM9XGG6VKS';          N='ChatGPT (Microsoft Store)';             D=$true }
    @{ G='Inteligencia artificial'; T='task';    Id='headroom';              N='Headroom (precisa do uv; MCP no Claude Code)'; D=$true }

    @{ G='Produtividade e criacao'; T='winget';  Id='Obsidian.Obsidian';             N='Obsidian';                      D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='Xournal++.Xournal++';           N='Xournal++';                     D=$true }
    @{ G='Produtividade e criacao'; T='msstore'; Id='9NR60GQ66FCD';                  N='PDF4QT (Microsoft Store)';      D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='GeoGebra.CalculatorSuite';      N='GeoGebra';                      D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='OBSProject.OBSStudio';          N='OBS Studio';                    D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='BlackmagicDesign.DaVinciResolve'; N='DaVinci Resolve (pode nao existir no winget)'; D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='Canva.Canva';                   N='Canva';                         D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='Canva.Affinity';                N='Affinity';                      D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='Audacity.Audacity';             N='Audacity (edicao de audio)';    D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='BlenderFoundation.Blender';     N='Blender (modelagem e edicao 3D)'; D=$true }
    @{ G='Produtividade e criacao'; T='winget';  Id='Wacom.WacomTabletDriver';       N='Driver Wacom';                  D=$true }
    @{ G='Produtividade e criacao'; T='msstore'; Id='9PKTQ5699M62';                  N='iCloud (Microsoft Store)';      D=$true }

    @{ G='Utilitarios, nuvem e jogos'; T='winget'; Id='LocalSend.LocalSend';              N='LocalSend';                D=$true }
    @{ G='Utilitarios, nuvem e jogos'; T='winget'; Id='Rufus.Rufus';                      N='Rufus';                    D=$true }
    @{ G='Utilitarios, nuvem e jogos'; T='winget'; Id='Ventoy.Ventoy';                    N='Ventoy';                   D=$true }
    @{ G='Utilitarios, nuvem e jogos'; T='winget'; Id='Google.GoogleDrive';               N='Google Drive';             D=$true }
    @{ G='Utilitarios, nuvem e jogos'; T='winget'; Id='AnyDeskSoftwareGmbH.AnyDesk';      N='AnyDesk';                  D=$true }
    @{ G='Utilitarios, nuvem e jogos'; T='winget'; Id='Valve.Steam';                      N='Steam';                    D=$true }
    @{ G='Utilitarios, nuvem e jogos'; T='task';   Id='qcyx';                             N='QCYx (controle dos fones QCY)'; D=$true }

    @{ G='Configuracao do sistema'; T='task'; Id='jetbrains';  N='Fonte JetBrains Mono';                                     D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='autocomplete'; N='Autocomplete do terminal (PSReadLine)';                  D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='git';        N='Configuracao global do Git (nome, e-mail, branch main, LF)'; D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='ssh';        N='Gerar chave SSH e cadastrar no GitHub (precisa do Git e do gh)'; D=$false }
    @{ G='Configuracao do sistema'; T='task'; Id='ghssh';      N='Usar SSH como protocolo padrao no gh (precisa do gh)'; D=$false }
    @{ G='Configuracao do sistema'; T='task'; Id='npm';        N='Pacotes npm globais: Claude Code (precisa do Node.js)'; D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='jekyll';     N='Jekyll e Bundler (precisa do Ruby)';                       D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='gcc';        N='gcc, gdb e make via MSYS2 (precisa do MSYS2)';             D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='shortcuts';  N='Atalhos de apps web do Chrome (precisa do Chrome)';        D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='projetos';   N='Pasta Projetos na pasta do seu usuario';                   D=$true }
    @{ G='Configuracao do sistema'; T='task'; Id='desktop';    N='Escolher atalhos para a Area de Trabalho (abre uma janela no fim)'; D=$false }
)
foreach ($c in $script:Catalog) { $c.Key = "$($c.T):$($c.Id)" }

# Atalhos de apps web criados pela tarefa "shortcuts"
$script:ChromeApps = @(
    @{ Name = 'YouTube';     Url = 'https://www.youtube.com' },
    @{ Name = 'Google Meet'; Url = 'https://meet.google.com' },
    @{ Name = 'Padre Paulo Ricardo'; Url = 'https://padrepauloricardo.org' },
    @{ Name = 'GitHub'; Url = 'https://github.com' },
    @{ Name = 'csTimer';     Url = 'https://cstimer.net' },
    @{ Name = 'HTTPie';      Url = 'https://httpie.io/app' },
    @{ Name = 'Schema3D';    Url = 'https://schema3d.com' },
    @{ Name = 'Gmail';       Url = 'https://mail.google.com' }
)

# Comeco do trecho que a tarefa "autocomplete" poe no perfil do PowerShell
$script:ProfileMarker = '# >>> autocomplete (install script) >>>'

function Get-ProfilePaths {
    $docs = [Environment]::GetFolderPath('MyDocuments')
    return @(
        (Join-Path $docs 'WindowsPowerShell\profile.ps1'),
        (Join-Path $docs 'PowerShell\profile.ps1')
    )
}

function Get-DefaultKeys {
    # Chaves do catalogo que ja vem marcadas na janela de selecao (D=$true).
    return @($script:Catalog | Where-Object { $_.D } | ForEach-Object { $_.Key })
}

# ---------------------------------------------------------------------------
# Janela de selecao
# ---------------------------------------------------------------------------
$script:SelBusy = $false

function Set-TreeChecks {
    param($Tree, [string[]]$Keys)
    $script:SelBusy = $true
    try {
        foreach ($g in $Tree.Nodes) {
            foreach ($n in $g.Nodes) { $n.Checked = ($Keys -contains [string]$n.Tag) }
            $g.Checked = ($g.Nodes.Count -gt 0 -and @($g.Nodes | Where-Object { -not $_.Checked }).Count -eq 0)
        }
    } finally { $script:SelBusy = $false }
}

function Get-TreeCheckedKeys {
    param($Tree)
    $keys = New-Object System.Collections.Generic.List[string]
    foreach ($g in $Tree.Nodes) { foreach ($n in $g.Nodes) { if ($n.Checked) { $keys.Add([string]$n.Tag) } } }
    return ,$keys.ToArray()
}

function Initialize-DarkNative {
    if (-not ('DarkNative' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class DarkNative {
    [DllImport("dwmapi.dll")]
    public static extern int DwmSetWindowAttribute(IntPtr hwnd, int attr, ref int value, int size);
    [DllImport("uxtheme.dll", CharSet = CharSet.Unicode)]
    public static extern int SetWindowTheme(IntPtr hwnd, string subApp, string subIdList);
}
'@
    }
}

function Set-DarkTheme {
    # Pinta o controle e todos os filhos com o tema escuro.
    param($Control)
    $bg    = [System.Drawing.Color]::FromArgb(30, 30, 30)
    $inputBg = [System.Drawing.Color]::FromArgb(51, 51, 55)
    $text  = [System.Drawing.Color]::FromArgb(230, 230, 230)
    $edge  = [System.Drawing.Color]::FromArgb(90, 90, 95)
    $btn   = [System.Drawing.Color]::FromArgb(62, 62, 66)
    $Control.ForeColor = $text
    if ($Control -is [System.Windows.Forms.TextBox]) {
        $Control.BackColor = $inputBg
        $Control.BorderStyle = 'FixedSingle'
    } elseif ($Control -is [System.Windows.Forms.Button]) {
        $Control.FlatStyle = 'Flat'
        $Control.BackColor = $btn
        $Control.FlatAppearance.BorderColor = $edge
        $Control.FlatAppearance.MouseOverBackColor = [System.Drawing.Color]::FromArgb(80, 80, 86)
    } elseif ($Control -is [System.Windows.Forms.TreeView]) {
        $Control.BackColor = $bg
        $Control.LineColor = $edge
        $Control.BorderStyle = 'None'
    } else {
        $Control.BackColor = $bg
    }
    foreach ($child in $Control.Controls) { Set-DarkTheme -Control $child }
}

function Enable-DarkWindow {
    # Barra de titulo escura (Windows 10 1903+/11) e barras de rolagem/caixas escuras na lista.
    param($Form, $Tree)
    Initialize-DarkNative
    $h = $Form.Handle
    $one = 1
    if ([DarkNative]::DwmSetWindowAttribute($h, 20, [ref]$one, 4) -ne 0) {
        [void][DarkNative]::DwmSetWindowAttribute($h, 19, [ref]$one, 4)
    }
    [void][DarkNative]::SetWindowTheme($Tree.Handle, 'DarkMode_Explorer', $null)
}

function Update-WizardState {
    # Habilita/desabilita os campos conforme os itens marcados.
    $w = $script:Wiz
    $keys   = Get-TreeCheckedKeys -Tree $w.Tree
    $gitOn  = $keys -contains 'task:git'
    $sshOn  = $keys -contains 'task:ssh'
    $w.TbName.Enabled    = $gitOn
    $w.TbEmail.Enabled   = $gitOn
    $w.ChkNoPass.Enabled = $sshOn
    $w.TbPass.Enabled    = ($sshOn -and -not $w.ChkNoPass.Checked)
    $w.TbPass2.Enabled   = $w.TbPass.Enabled
}

function Get-WizardError {
    # Retorna a mensagem do primeiro problema no formulario, ou $null se estiver tudo certo.
    $w = $script:Wiz
    $keys = Get-TreeCheckedKeys -Tree $w.Tree
    if ($keys.Count -eq 0) { return 'Marque pelo menos um item para instalar.' }
    if ($keys -contains 'task:git') {
        if ([string]::IsNullOrWhiteSpace($w.TbName.Text)) { return 'Informe o nome para os commits do Git.' }
        if ($w.TbEmail.Text.Trim() -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { return 'E-mail do Git invalido. Exemplo: nome@dominio.com' }
    }
    if (($keys -contains 'task:ssh') -and -not $w.ChkNoPass.Checked) {
        if ($w.TbPass.Text.Length -lt 5) { return 'A senha da chave SSH precisa ter pelo menos 5 caracteres (ou marque "Chave sem senha").' }
        if ($w.TbPass.Text -ne $w.TbPass2.Text) { return 'As senhas da chave SSH nao conferem.' }
    }
    return $null
}

function New-SetupWizard {
    Add-Type -AssemblyName System.Windows.Forms
    Add-Type -AssemblyName System.Drawing
    [System.Windows.Forms.Application]::EnableVisualStyles()
    $W = @{}
    $script:Wiz = $W

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Pos-instalacao do Windows'
    $form.StartPosition = 'CenterScreen'
    $form.ClientSize = New-Object System.Drawing.Size(700, 890)
    $form.MinimumSize = New-Object System.Drawing.Size(640, 720)
    $form.Font = New-Object System.Drawing.Font('Segoe UI', 10)
    $W.Form = $form

    # ----- Topo: explicacao -----
    $top = New-Object System.Windows.Forms.Panel
    $top.Dock = 'Top'
    $top.Height = 100
    $intro = New-Object System.Windows.Forms.Label
    $intro.Text = "Preencha tudo aqui. Depois de clicar em Instalar, o script so pergunta o que fazer com o que ja estiver instalado e roda sozinho. A unica etapa manual e autorizar o login do GitHub no navegador (se voce marcar a chave SSH)."
    $intro.SetBounds(10, 8, 680, 62)
    $hint = New-Object System.Windows.Forms.Label
    $hint.Text = "Marque ou desmarque item por item abaixo. Clicar na caixa de um grupo marca tudo dentro dele."
    $hint.SetBounds(10, 74, 680, 22)
    foreach ($c in @($intro, $hint)) { $top.Controls.Add($c) }

    # ----- Lista de itens -----
    $tree = New-Object System.Windows.Forms.TreeView
    $tree.CheckBoxes = $true
    $tree.Dock = 'Fill'
    $tree.ItemHeight = 24
    $W.Tree = $tree
    foreach ($gName in @($script:Catalog | ForEach-Object { $_.G } | Select-Object -Unique)) {
        $gNode = New-Object System.Windows.Forms.TreeNode($gName)
        foreach ($c in ($script:Catalog | Where-Object { $_.G -eq $gName })) {
            $n = New-Object System.Windows.Forms.TreeNode($c.N)
            $n.Tag = $c.Key
            [void]$gNode.Nodes.Add($n)
        }
        [void]$tree.Nodes.Add($gNode)
    }
    $tree.add_AfterCheck({
        param($sender, $e)
        if ($script:SelBusy) { return }
        $script:SelBusy = $true
        try {
            $node = $e.Node
            if ($node.Nodes.Count -gt 0) {
                foreach ($child in $node.Nodes) { $child.Checked = $node.Checked }
            } elseif ($node.Parent) {
                $node.Parent.Checked = (@($node.Parent.Nodes | Where-Object { -not $_.Checked }).Count -eq 0)
            }
        } finally { $script:SelBusy = $false }
        Update-WizardState
    })

    # ----- Opcoes (modo, Git, senha SSH, mensagem de erro) -----
    $opts = New-Object System.Windows.Forms.Panel
    $opts.Dock = 'Bottom'
    $opts.Height = 250
    $chkSilent = New-Object System.Windows.Forms.CheckBox
    $chkSilent.Text = 'Instalar tudo silenciosamente (recomendado: o script roda sem pedir cliques)'
    $chkSilent.Checked = $true
    $chkSilent.SetBounds(10, 8, 680, 24)

    $gbGit = New-Object System.Windows.Forms.GroupBox
    $gbGit.Text = 'Git (usado nos commits)'
    $gbGit.SetBounds(10, 38, 680, 74)
    $l1 = New-Object System.Windows.Forms.Label; $l1.Text = 'Nome:';   $l1.SetBounds(12, 28, 60, 24)
    $tbName = New-Object System.Windows.Forms.TextBox; $tbName.SetBounds(72, 25, 250, 26)
    $l2 = New-Object System.Windows.Forms.Label; $l2.Text = 'E-mail:'; $l2.SetBounds(336, 28, 62, 24)
    $tbEmail = New-Object System.Windows.Forms.TextBox; $tbEmail.SetBounds(400, 25, 266, 26)
    foreach ($c in @($l1, $tbName, $l2, $tbEmail)) { $gbGit.Controls.Add($c) }

    $gbSsh = New-Object System.Windows.Forms.GroupBox
    $gbSsh.Text = 'Senha da chave SSH (so se a chave SSH estiver marcada)'
    $gbSsh.SetBounds(10, 118, 680, 94)
    $chkNoPass = New-Object System.Windows.Forms.CheckBox
    $chkNoPass.Text = 'Chave sem senha (menos segura: quem tiver o arquivo da chave consegue usa-la)'
    $chkNoPass.SetBounds(12, 24, 650, 24)
    $l3 = New-Object System.Windows.Forms.Label; $l3.Text = 'Senha:';    $l3.SetBounds(12, 58, 60, 24)
    $tbPass = New-Object System.Windows.Forms.TextBox; $tbPass.UseSystemPasswordChar = $true; $tbPass.SetBounds(72, 55, 250, 26)
    $l4 = New-Object System.Windows.Forms.Label; $l4.Text = 'Repita:';    $l4.SetBounds(336, 58, 62, 24)
    $tbPass2 = New-Object System.Windows.Forms.TextBox; $tbPass2.UseSystemPasswordChar = $true; $tbPass2.SetBounds(400, 55, 266, 26)
    foreach ($c in @($chkNoPass, $l3, $tbPass, $l4, $tbPass2)) { $gbSsh.Controls.Add($c) }
    $chkNoPass.add_CheckedChanged({ Update-WizardState })

    $lblErr = New-Object System.Windows.Forms.Label
    $lblErr.SetBounds(10, 218, 680, 26)
    $lblErr.Text = ''

    foreach ($c in @($chkSilent, $gbGit, $gbSsh, $lblErr)) { $opts.Controls.Add($c) }
    $W.ChkSilent = $chkSilent; $W.TbName = $tbName; $W.TbEmail = $tbEmail
    $W.ChkNoPass = $chkNoPass; $W.TbPass = $tbPass; $W.TbPass2 = $tbPass2; $W.LblErr = $lblErr

    # ----- Botoes -----
    $panel = New-Object System.Windows.Forms.FlowLayoutPanel
    $panel.Dock = 'Bottom'
    $panel.Height = 56
    $panel.Padding = New-Object System.Windows.Forms.Padding(6)
    function New-FormButton([string]$Text, [int]$Width) {
        $b = New-Object System.Windows.Forms.Button
        $b.Text = $Text
        $b.Size = New-Object System.Drawing.Size($Width, 36)
        return $b
    }
    $bOk   = New-FormButton 'Instalar' 130
    $bCanc = New-FormButton 'Cancelar' 110
    $bTudo = New-FormButton 'Marcar tudo' 130
    $bNada = New-FormButton 'Limpar' 100
    $form.AcceptButton = $bOk
    $form.CancelButton = $bCanc
    $bCanc.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    foreach ($b in @($bOk, $bCanc, $bTudo, $bNada)) { $panel.Controls.Add($b) }
    $W.BtnOk = $bOk; $W.BtnAll = $bTudo; $W.BtnNone = $bNada

    $bOk.add_Click({
        $err = Get-WizardError
        if ($err) {
            $script:Wiz.LblErr.Text = $err
            return
        }
        $script:Wiz.LblErr.Text = ''
        $script:Wiz.Form.DialogResult = [System.Windows.Forms.DialogResult]::OK
    })
    $bTudo.add_Click({
        Set-TreeChecks -Tree $script:Wiz.Tree -Keys @($script:Catalog | ForEach-Object { $_.Key })
        Update-WizardState
    })
    $bNada.add_Click({
        Set-TreeChecks -Tree $script:Wiz.Tree -Keys @()
        Update-WizardState
    })

    # ordem importa: o ultimo adicionado fica mais externo
    $form.Controls.Add($tree)
    $form.Controls.Add($opts)
    $form.Controls.Add($panel)
    $form.Controls.Add($top)

    # tema escuro (depois de montar todos os controles)
    Set-DarkTheme -Control $form
    $bOk.BackColor = [System.Drawing.Color]::FromArgb(0, 102, 184)
    $lblErr.ForeColor = [System.Drawing.Color]::FromArgb(255, 140, 110)

    Set-TreeChecks -Tree $tree -Keys (Get-DefaultKeys)
    $tree.ExpandAll()
    $tree.Nodes[0].EnsureVisible()
    Update-WizardState
    Enable-DarkWindow -Form $form -Tree $tree
    return $form
}

function Show-SetupWizard {
    # Mostra a janela unica de configuracao. Retorna um hashtable com as escolhas,
    # ou $null se o usuario cancelar.
    $form = New-SetupWizard
    $result = $form.ShowDialog()
    $cfg = $null
    if ($result -eq [System.Windows.Forms.DialogResult]::OK) {
        $w = $script:Wiz
        $keys = Get-TreeCheckedKeys -Tree $w.Tree
        $sshOn = $keys -contains 'task:ssh'
        $cfg = @{
            Keys       = $keys
            Silent     = [bool]$w.ChkSilent.Checked
            GitName    = $w.TbName.Text.Trim()
            GitEmail   = $w.TbEmail.Text.Trim()
            NoPass     = ($sshOn -and [bool]$w.ChkNoPass.Checked)
            Passphrase = $(if ($sshOn -and -not $w.ChkNoPass.Checked) { $w.TbPass.Text } else { $null })
        }
    }
    $form.Dispose()
    return $cfg
}

# ---------------------------------------------------------------------------
# Perguntas no console (usadas so se a janela nao puder abrir)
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

function Get-ConsoleSetup {
    Write-Host "Sem a janela, vou instalar a selecao padrao (todos os itens que vem marcados nela)."

    $keys = New-Object System.Collections.Generic.List[string]
    foreach ($k in (Get-DefaultKeys)) { $keys.Add($k) }

    Write-Host ""
    Write-Host "--- Modo de instalacao ---" -ForegroundColor Cyan
    Write-Host "  Silencioso: instala tudo sem janelas, sem precisar de cliques."
    Write-Host "  Nao silencioso: abre o instalador de cada programa para voce acompanhar."
    $silent = Read-YesNo -Question "Deseja instalar os programas silenciosamente?" -Default $true

    $name = ''; $email = ''
    if ($keys -contains 'task:git') {
        Write-Host ""
        Write-Host "--- Configuracao do Git ---" -ForegroundColor Cyan
        do {
            $name = (Read-Host "Nome para os commits do Git").Trim()
        } while ($name -eq '')
        do {
            $inEmail = (Read-Host "E-mail para os commits do Git").Trim()
            if ($inEmail -match '^[^@\s]+@[^@\s]+\.[^@\s]+$') { $email = $inEmail; break }
            Write-Host "  E-mail invalido. Exemplo: nome@dominio.com" -ForegroundColor Yellow
        } while ($true)

        Write-Host ""
        Write-Host "--- GitHub e SSH ---" -ForegroundColor Cyan
        Write-Host "  A chave SSH permite usar o GitHub sem digitar senha a cada push. (precisa do Git e do gh)"
        Write-Host "  Se voce aceitar: o script cria a chave, entra no GitHub pelo navegador (gh),"
        Write-Host "  cadastra a chave e testa a conexao. Voce define a senha da chave na hora."
        if (Read-YesNo -Question "Gerar chave SSH e cadastrar no GitHub?" -Default $false) { $keys.Add('task:ssh') }
        Write-Host ""
        Write-Host "  O gh (GitHub CLI) clona e envia repositorios por HTTPS ou SSH."
        if (Read-YesNo -Question "Usar SSH como protocolo padrao no gh?" -Default $false) { $keys.Add('task:ghssh') }
    }
    return @{ Keys = $keys.ToArray(); Silent = $silent; GitName = $name; GitEmail = $email; NoPass = $false; Passphrase = $null }
}

# ---------------------------------------------------------------------------
# Escolhas do usuario (janela; se nao abrir, perguntas no console)
# ---------------------------------------------------------------------------
$cfg = $null
$wizardOk = $true
try {
    Write-Host "Abrindo a janela de configuracao..." -ForegroundColor Cyan
    $cfg = Show-SetupWizard
} catch {
    $wizardOk = $false
    Write-Warning "Nao consegui abrir a janela ($_). Usando perguntas no console."
}
if ($wizardOk -and $null -eq $cfg) {
    Write-Host "Cancelado. Nada foi instalado." -ForegroundColor Yellow
    exit 0
}
if (-not $wizardOk) {
    Clear-Host
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host "        SCRIPT DE POS-INSTALACAO DO WINDOWS         " -ForegroundColor Cyan
    Write-Host "====================================================" -ForegroundColor Cyan
    $cfg = Get-ConsoleSetup
}

$sel = New-Object 'System.Collections.Generic.HashSet[string]'
foreach ($k in $cfg.Keys) { [void]$sel.Add($k) }
$script:Silent         = [bool]$cfg.Silent
$GitUserName           = $cfg.GitName
$GitUserEmail          = $cfg.GitEmail
$script:SshNoPass      = [bool]$cfg.NoPass
$script:SshPassphrase  = $cfg.Passphrase
$script:GenerateSshKey = $sel.Contains('task:ssh')
$script:GhUseSsh       = $sel.Contains('task:ghssh')

if ($sel.Count -eq 0) {
    Write-Host "Nenhum item selecionado. Nada a fazer." -ForegroundColor Yellow
    exit 0
}

# ---------------------------------------------------------------------------
# O que ja esta instalado
# ---------------------------------------------------------------------------

function Update-SessionPath {
    $machine = [Environment]::GetEnvironmentVariable('Path', 'Machine')
    $user    = [Environment]::GetEnvironmentVariable('Path', 'User')
    $env:Path = "$machine;$user"
}

# Textos das opcoes, na ordem em que aparecem.
$script:ModeLabels = [ordered]@{ keep = 'Manter'; again = 'Instalar de novo'; replace = 'Substituir' }

# Tarefas que nao aceitam as tres opcoes. As demais, e todos os programas, aceitam.
$script:TaskModes = @{
    'task:qcyx'         = @('keep', 'replace')
    'task:jetbrains'    = @('keep', 'again')
    'task:autocomplete' = @('keep', 'replace')
    'task:git'          = @('keep', 'replace')
    'task:ssh'          = @('keep', 'replace')
    'task:jekyll'       = @('keep', 'again')
    'task:gcc'          = @('keep', 'again')
    'task:shortcuts'    = @('keep', 'replace')
}

# Programas que guardam dados e podem perde-los ao serem desinstalados.
$script:DataWarnings = @{
    'winget:PostgreSQL.PostgreSQL.17' = 'pode apagar os bancos'
    'winget:Docker.DockerDesktop'     = 'pode apagar imagens e containers'
    'winget:Microsoft.WSL'            = 'pode afetar as distros Linux'
    'winget:MSYS2.MSYS2'              = 'apaga os pacotes do MSYS2'
}

function Get-WingetInstalled {
    # Lista, de uma vez, os ids que o winget reconhece neste PC. $null = nao deu para listar.
    $file = Join-Path $env:TEMP ('winget-' + [guid]::NewGuid().ToString('N') + '.json')
    try {
        winget export --output $file --accept-source-agreements *> $null
        if (-not (Test-Path $file)) { return $null }
        $data = Get-Content $file -Raw | ConvertFrom-Json
        $ids = @($data.Sources | ForEach-Object { $_.Packages } | ForEach-Object { $_.PackageIdentifier } | Where-Object { $_ })
        return ,$ids
    } catch {
        return $null
    } finally {
        Remove-Item $file -Force -ErrorAction SilentlyContinue
    }
}

function Test-WingetInstalled {
    param([Parameter(Mandatory)][string]$Id, [Parameter(Mandatory)][string]$Source)
    winget list --id $Id --exact --source $Source --accept-source-agreements *> $null
    return ($LASTEXITCODE -eq 0)
}

function Test-TaskInstalled {
    # $true se a tarefa ja foi feita neste PC.
    param([Parameter(Mandatory)][string]$Id)
    switch ($Id) {
        'headroom' {
            return [bool]((Get-Command headroom -ErrorAction SilentlyContinue) -or
                (Test-Path (Join-Path $env:USERPROFILE '.local\bin\headroom.exe')))
        }
        'qcyx' { return (Test-Path (Join-Path $env:ProgramFiles 'qcyx\bin\qcyx.exe')) }
        'jetbrains' {
            foreach ($dir in @((Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'), (Join-Path $env:windir 'Fonts'))) {
                if (Get-ChildItem -Path $dir -Filter 'JetBrainsMono*.ttf' -ErrorAction SilentlyContinue) { return $true }
            }
            return $false
        }
        'autocomplete' {
            foreach ($p in (Get-ProfilePaths)) {
                if ((Test-Path $p) -and (Select-String -Path $p -SimpleMatch $script:ProfileMarker -Quiet)) { return $true }
            }
            return $false
        }
        'git' {
            if (-not (Get-Command git -ErrorAction SilentlyContinue)) { return $false }
            return [bool](git config --global user.email)
        }
        'ssh' { return (Test-Path (Join-Path $env:USERPROFILE '.ssh\id_ed25519')) }
        'npm' {
            if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { return $false }
            npm ls -g '@anthropic-ai/claude-code' *> $null
            return ($LASTEXITCODE -eq 0)
        }
        'jekyll' {
            if (-not (Get-Command gem -ErrorAction SilentlyContinue)) { return $false }
            gem list -i '^jekyll$' *> $null
            return ($LASTEXITCODE -eq 0)
        }
        'gcc' { return (Test-Path 'C:\msys64\ucrt64\bin\gcc.exe') }
        'shortcuts' {
            $desktop = [Environment]::GetFolderPath('Desktop')
            return [bool]($script:ChromeApps | Where-Object { Test-Path (Join-Path $desktop "$($_.Name).lnk") })
        }
    }
    return $false
}

function Get-InstalledItems {
    # Itens do catalogo, entre os escolhidos, que ja existem neste PC.
    param([Parameter(Mandatory)]$Selected)
    $known = Get-WingetInstalled
    $found = New-Object System.Collections.Generic.List[object]
    foreach ($item in ($script:Catalog | Where-Object { $Selected.Contains($_.Key) })) {
        if ($item.T -eq 'task') {
            $has = Test-TaskInstalled -Id $item.Id
        } else {
            $has = $known -contains $item.Id
            # a lista pode falhar ou deixar de fora apps da Store: confere um por um
            if (-not $has -and ($null -eq $known -or $item.T -eq 'msstore')) {
                $has = Test-WingetInstalled -Id $item.Id -Source $item.T
            }
        }
        if ($has) { $found.Add($item) }
    }
    return ,$found.ToArray()
}

function Get-ItemModes {
    param([Parameter(Mandatory)][string]$Key)
    if ($script:TaskModes.ContainsKey($Key)) { return $script:TaskModes[$Key] }
    return @($script:ModeLabels.Keys)
}

function Set-AllModes {
    # Marca a mesma opcao em todos os itens que a aceitam.
    param([Parameter(Mandatory)][string]$Mode)
    foreach ($row in $script:Dup.Rows) {
        if ($row.Radios.ContainsKey($Mode)) { $row.Radios[$Mode].Checked = $true }
    }
}

function New-DuplicatesForm {
    param([Parameter(Mandatory)][object[]]$Items)
    $script:Dup = @{ Rows = New-Object System.Collections.Generic.List[object] }

    $form = New-Object System.Windows.Forms.Form
    $form.Text = 'Ja instalados'
    $form.StartPosition = 'CenterScreen'
    $form.ClientSize = New-Object System.Drawing.Size(820, 640)
    $form.MinimumSize = New-Object System.Drawing.Size(840, 400)
    $form.Font = New-Object System.Drawing.Font('Segoe UI', 10)

    $top = New-Object System.Windows.Forms.Label
    $top.Dock = 'Top'
    $top.Height = 104
    $top.Padding = New-Object System.Windows.Forms.Padding(10, 8, 10, 0)
    $top.Text = "$($Items.Count) item(ns) que voce marcou ja estao neste PC. O que fazer com cada um?`r`n" +
        "Manter: nao mexe.   Instalar de novo: instala por cima.`r`n" +
        "Substituir: remove o atual e instala do zero; as configuracoes do programa podem ser perdidas.`r`n" +
        "A chave SSH antiga nunca e apagada: ela e guardada com outro nome."

    $list = New-Object System.Windows.Forms.Panel
    $list.Dock = 'Fill'
    $list.AutoScroll = $true
    $y = 4
    foreach ($item in $Items) {
        # cada linha e um painel, para os botoes de uma nao desmarcarem os da outra
        $row = New-Object System.Windows.Forms.Panel
        $row.SetBounds(0, $y, 796, 30)
        $name = New-Object System.Windows.Forms.Label
        $name.Text = $item.N
        if ($script:DataWarnings.ContainsKey($item.Key)) { $name.Text += " (substituir $($script:DataWarnings[$item.Key]))" }
        $name.AutoEllipsis = $true
        $name.SetBounds(10, 4, 420, 24)
        $row.Controls.Add($name)

        $radios = @{}
        $x = @{ keep = 440; again = 530; replace = 680 }
        foreach ($mode in (Get-ItemModes -Key $item.Key)) {
            $radio = New-Object System.Windows.Forms.RadioButton
            $radio.Text = $script:ModeLabels[$mode]
            $radio.SetBounds($x[$mode], 3, $(if ($mode -eq 'again') { 146 } elseif ($mode -eq 'keep') { 86 } else { 106 }), 24)
            $radio.Checked = ($mode -eq 'keep')
            $radio.AccessibleName = "$($item.N): $($script:ModeLabels[$mode])"
            $radios[$mode] = $radio
            $row.Controls.Add($radio)
        }
        $script:Dup.Rows.Add(@{ Key = $item.Key; Radios = $radios })
        $list.Controls.Add($row)
        $y += 30
    }

    $panel = New-Object System.Windows.Forms.FlowLayoutPanel
    $panel.Dock = 'Bottom'
    $panel.Height = 56
    $panel.Padding = New-Object System.Windows.Forms.Padding(6)
    $buttons = @{}
    foreach ($b in @(@('ok', 'Continuar', 130), @('cancel', 'Cancelar', 110), @('keep', 'Manter todos', 140), @('again', 'Instalar todos de novo', 200))) {
        $button = New-Object System.Windows.Forms.Button
        $button.Text = $b[1]
        $button.Size = New-Object System.Drawing.Size($b[2], 36)
        $buttons[$b[0]] = $button
        $panel.Controls.Add($button)
    }
    $buttons.ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
    $buttons.cancel.DialogResult = [System.Windows.Forms.DialogResult]::Cancel
    $buttons.keep.add_Click({ Set-AllModes -Mode 'keep' })
    $buttons.again.add_Click({ Set-AllModes -Mode 'again' })
    $form.AcceptButton = $buttons.ok
    $form.CancelButton = $buttons.cancel

    # ordem importa: o ultimo adicionado fica mais externo
    $form.Controls.Add($list)
    $form.Controls.Add($panel)
    $form.Controls.Add($top)
    Set-DarkTheme -Control $form
    $buttons.ok.BackColor = [System.Drawing.Color]::FromArgb(0, 102, 184)
    Enable-DarkWindow -Form $form -Tree $list
    return $form
}

function Show-DuplicatesForm {
    # Retorna um hashtable chave -> opcao, ou $null se o usuario cancelar.
    param([Parameter(Mandatory)][object[]]$Items)
    $form = New-DuplicatesForm -Items $Items
    $result = $form.ShowDialog()
    $modes = $null
    if ($result -eq [System.Windows.Forms.DialogResult]::OK) {
        $modes = @{}
        foreach ($row in $script:Dup.Rows) {
            $modes[$row.Key] = @($row.Radios.Keys | Where-Object { $row.Radios[$_].Checked })[0]
        }
    }
    $form.Dispose()
    return $modes
}

function Read-DuplicateModes {
    # A mesma pergunta no console, se a janela nao puder abrir. Enter = manter.
    param([Parameter(Mandatory)][object[]]$Items)
    $letters = @{ M = 'keep'; I = 'again'; S = 'replace' }
    $modes = @{}
    Write-Host ""
    Write-Host "--- Ja instalados neste PC ---" -ForegroundColor Cyan
    Write-Host "  M = manter, I = instalar de novo, S = substituir (remove e instala do zero; pode perder configuracoes)"
    foreach ($item in $Items) {
        $valid = Get-ItemModes -Key $item.Key
        $options = @('M', 'I', 'S' | Where-Object { $valid -contains $letters[$_] })
        $warn = if ($script:DataWarnings.ContainsKey($item.Key)) { " (substituir $($script:DataWarnings[$item.Key]))" } else { '' }
        do {
            $ans = ([string](Read-Host "$($item.N)$warn [$($options -join '/'), Enter = M]")).Trim().ToUpper()
            if ($ans -eq '') { $ans = 'M' }
        } while ($options -notcontains $ans)
        $modes[$item.Key] = $letters[$ans]
    }
    return $modes
}

function Get-Mode {
    # Opcao escolhida para um item: new (nao estava instalado), keep, again ou replace.
    param([Parameter(Mandatory)][string]$Key)
    if ($script:Modes.ContainsKey($Key)) { return $script:Modes[$Key] }
    return 'new'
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

Write-Host "Procurando o que ja esta instalado..." -ForegroundColor Cyan
$script:Modes = @{}
$installed = Get-InstalledItems -Selected $sel
if ($installed.Count -gt 0) {
    $choices = $null
    $asked = $false
    if ($wizardOk) {
        try {
            $choices = Show-DuplicatesForm -Items $installed
            $asked = $true
        } catch {
            Write-Warning "Nao consegui abrir a janela ($_). Usando perguntas no console."
        }
    }
    if (-not $asked) { $choices = Read-DuplicateModes -Items $installed }
    if ($null -eq $choices) {
        Write-Host "Cancelado. Nada foi instalado." -ForegroundColor Yellow
        exit 0
    }
    $script:Modes = $choices
    foreach ($key in @($choices.Keys)) {
        # manter a chave SSH ainda exige cadastra-la no GitHub, entao a tarefa continua
        if ($choices[$key] -eq 'keep' -and $key -ne 'task:ssh') { [void]$sel.Remove($key) }
    }
    if ($sel.Count -eq 0) {
        Write-Host "Tudo o que voce marcou ja esta instalado e foi mantido. Nada a fazer." -ForegroundColor Green
        exit 0
    }
} else {
    Write-Host "Nenhum dos itens marcados esta instalado." -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# Funcoes auxiliares compartilhadas
# ---------------------------------------------------------------------------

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
    'qcyx'                         = @{ Repo = 'allansomensi/qcyx'; Match = 'x86_64-pc-windows-msvc\.msi$' }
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
    $choice = Get-Mode "${Source}:$Id"
    $mode = if ($script:Silent) { '--silent' } else { '--interactive' }
    if ($choice -eq 'replace') {
        Write-Host "Removendo a versao atual..." -ForegroundColor DarkCyan
        winget uninstall --id $Id --exact --source $Source $mode --accept-source-agreements
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Nao consegui remover $Id (codigo $LASTEXITCODE); a versao atual foi mantida."
            $script:Failed.Add("$Id [substituir: nao desinstalou]")
            return
        }
    }
    # --force: sem ele, o winget nao reinstala o que ja existe
    $force = @(if ($choice -eq 'again') { '--force' })
    winget install --id $Id --exact --source $Source $mode `
        --accept-package-agreements --accept-source-agreements @force
    # -1978335189 / -1978335135 = ja instalado ou sem atualizacao aplicavel
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189 -and $LASTEXITCODE -ne -1978335135) {
        Write-Warning "Falhou no winget: $Id (codigo $LASTEXITCODE)"
        # Plano B: baixar e instalar direto do site oficial
        if ($Source -eq 'winget' -and (Install-DirectDownload -Id $Id)) { return }
        $script:Failed.Add("$Id [$Source]")
        $script:NotInstalled.Add(@{ Id = $Id; Source = $Source })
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

    foreach ($p in (Get-ProfilePaths)) {
        New-Item -ItemType Directory -Path (Split-Path $p) -Force | Out-Null
        if ((Get-Mode 'task:autocomplete') -eq 'replace' -and (Test-Path $p)) {
            # tira so o trecho deste script; o resto do perfil fica como esta
            $old = [IO.File]::ReadAllText($p)
            $clean = [regex]::Replace($old, '(?s)\r?\n?# >>> autocomplete \(install script\) >>>.*?# <<< autocomplete \(install script\) <<<\r?\n?', '')
            if ($clean -ne $old) { [IO.File]::WriteAllText($p, $clean, (New-Object System.Text.UTF8Encoding($true))) }
        }
        $already = (Test-Path $p) -and (Select-String -Path $p -SimpleMatch $script:ProfileMarker -Quiet)
        if (-not $already) {
            Add-Content -Path $p -Value "`r`n$block" -Encoding UTF8
        }
    }
    Write-Host "Autocomplete configurado (vale para novas janelas do terminal)." -ForegroundColor Green
}

function Save-SiteIcon {
    # Baixa o favicon do site e grava como .ico. Devolve o caminho, ou $null se nao der.
    param([Parameter(Mandatory)][string]$Url, [Parameter(Mandatory)][string]$Path)

    $ProgressPreference = 'SilentlyContinue'   # sem a barra, o download e bem mais rapido no 5.1
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    $web = @{ UseBasicParsing = $true; TimeoutSec = 15; UserAgent = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) install-ps1' }

    # icones declarados na pagina, do maior para o menor; /favicon.ico fica por ultimo
    $found = @()
    $base = [Uri]$Url
    try {
        $page = Invoke-WebRequest -Uri $Url @web
        $final = $page.BaseResponse.ResponseUri                                   # PowerShell 5.1
        if (-not $final) { $final = $page.BaseResponse.RequestMessage.RequestUri }  # PowerShell 7
        if ($final) { $base = $final }
        foreach ($tag in [regex]::Matches($page.Content, '(?is)<link\b[^>]*>')) {
            $a = @{}
            foreach ($m in [regex]::Matches($tag.Value, '(?is)([\w-]+)\s*=\s*(?:"([^"]*)"|''([^'']*)''|([^\s>]+))')) {
                $a[$m.Groups[1].Value] = $m.Groups[2].Value + $m.Groups[3].Value + $m.Groups[4].Value
            }
            if ($a['rel'] -notmatch '(^|\s)(icon|apple-touch-icon)(\s|$)' -or -not $a['href']) { continue }
            $size = 0
            if ($a['sizes'] -match '(\d+)x\d+') { $size = [int]$Matches[1] }
            elseif ($a['rel'] -match 'apple') { $size = 180 }
            $found += [pscustomobject]@{ Size = $size; Href = [System.Net.WebUtility]::HtmlDecode($a['href']) }
        }
    } catch {
        Write-Verbose "Pagina $Url nao abriu: $_"
    }

    $links = @($found | Sort-Object Size -Descending | ForEach-Object { $_.Href }) + '/favicon.ico'
    $uris = @($links | ForEach-Object { try { [Uri]::new($base, $_).AbsoluteUri } catch { } }) +
        [Uri]::new([Uri]$Url, '/favicon.ico').AbsoluteUri   # se o site redirecionou para outro endereco

    # baixa todos e fica com o maior de verdade (o tamanho declarado na pagina nem sempre confere)
    $tmp = "$Path.download"
    $best = $null
    $bestSize = 0
    foreach ($uri in ($uris | Select-Object -Unique)) {
        try {
            Invoke-WebRequest -Uri $uri -OutFile $tmp @web
            $ico = ConvertTo-Ico -Bytes ([IO.File]::ReadAllBytes($tmp))
            if (-not $ico) { continue }
            $size = 0
            for ($i = 0; $i -lt $ico[4]; $i++) {
                $w = [int]$ico[6 + 16 * $i]
                if ($w -eq 0) { $w = 256 }
                if ($w -gt $size) { $size = $w }
            }
            if ($size -gt $bestSize) { $best = $ico; $bestSize = $size }
            if ($bestSize -ge 256) { break }
        } catch {
            Write-Verbose "Icone $uri falhou: $_"
        }
    }
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
    if (-not $best) { return $null }
    [IO.File]::WriteAllBytes($Path, $best)
    return $Path
}

function Resize-Png {
    # Reduz um PNG para 256x256, o maximo que um .ico aceita.
    param([byte[]]$Bytes)

    Add-Type -AssemblyName System.Drawing
    $source = [System.Drawing.Image]::FromStream((New-Object System.IO.MemoryStream(, $Bytes)))
    $small = New-Object System.Drawing.Bitmap($source, 256, 256)
    $png = New-Object System.IO.MemoryStream
    $small.Save($png, [System.Drawing.Imaging.ImageFormat]::Png)
    $small.Dispose(); $source.Dispose()
    return ,$png.ToArray()
}

function ConvertTo-Ico {
    # Aceita .ico pronto ou PNG (que vai para dentro de um .ico, reduzido se passar de 256 px).
    # Outro formato (SVG, HTML de erro): $null.
    param([byte[]]$Bytes)

    if ($Bytes.Length -lt 24) { return $null }
    if ($Bytes[0] -eq 0 -and $Bytes[1] -eq 0 -and $Bytes[2] -eq 1 -and $Bytes[3] -eq 0) { return ,$Bytes }
    if ([BitConverter]::ToString($Bytes, 0, 4) -ne '89-50-4E-47') { return $null }

    $w = $Bytes[16] * 16777216 + $Bytes[17] * 65536 + $Bytes[18] * 256 + $Bytes[19]
    $h = $Bytes[20] * 16777216 + $Bytes[21] * 65536 + $Bytes[22] * 256 + $Bytes[23]
    if ($w -lt 1 -or $h -lt 1) { return $null }
    if ($w -gt 256 -or $h -gt 256) {
        try { $Bytes = Resize-Png -Bytes $Bytes } catch { return $null }
        $w = 256; $h = 256
    }

    $out = New-Object System.IO.MemoryStream
    $bin = New-Object System.IO.BinaryWriter($out)
    $bin.Write([uint16]0); $bin.Write([uint16]1); $bin.Write([uint16]1)   # cabecalho: 1 imagem
    $bin.Write([byte]($w % 256)); $bin.Write([byte]($h % 256))            # 0 quer dizer 256
    $bin.Write([byte]0); $bin.Write([byte]0)
    $bin.Write([uint16]1); $bin.Write([uint16]32)
    $bin.Write([uint32]$Bytes.Length); $bin.Write([uint32]22)             # o PNG comeca no byte 22
    $bin.Write($Bytes)
    $bin.Flush()
    return ,$out.ToArray()
}

function New-ProjectsFolder {
    $dir = Join-Path $env:USERPROFILE 'Projetos'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    Write-Host "Pasta de projetos: $dir" -ForegroundColor Green
}

function Get-StartShortcuts {
    # Atalhos do Menu Iniciar (do usuario e de todos), por nome, sem desinstaladores e ajuda.
    param([Parameter(Mandatory)][string[]]$Folders)
    $found = @{}
    foreach ($folder in $Folders) {
        if (-not (Test-Path $folder)) { continue }
        foreach ($file in Get-ChildItem -Path $folder -Filter '*.lnk' -Recurse -File) {
            if ($file.BaseName -match '(?i)uninstall|desinstal|readme|help|ajuda|manual|license|documentation') { continue }
            $found[$file.BaseName] = $file.FullName
        }
    }
    return $found
}

function Add-DesktopShortcuts {
    # Janela com os programas do Menu Iniciar: os marcados ganham atalho na Area de Trabalho.
    $all = Get-StartShortcuts -Folders @(
        [Environment]::GetFolderPath('Programs'), [Environment]::GetFolderPath('CommonPrograms'))
    $desktop = [Environment]::GetFolderPath('Desktop')
    try {
        $form = New-Object System.Windows.Forms.Form
        $form.Text = 'Atalhos na Area de Trabalho'
        $form.StartPosition = 'CenterScreen'
        $form.ClientSize = New-Object System.Drawing.Size(520, 640)
        $form.Font = New-Object System.Drawing.Font('Segoe UI', 10)

        $list = New-Object System.Windows.Forms.CheckedListBox
        $list.Dock = 'Fill'
        $list.CheckOnClick = $true
        foreach ($name in ($all.Keys | Sort-Object)) { [void]$list.Items.Add($name) }

        $ok = New-Object System.Windows.Forms.Button
        $ok.Text = 'Criar os marcados'
        $ok.Dock = 'Bottom'
        $ok.Height = 44
        $ok.DialogResult = [System.Windows.Forms.DialogResult]::OK
        $form.AcceptButton = $ok

        $form.Controls.Add($list)
        $form.Controls.Add($ok)
        Set-DarkTheme -Control $form
        $list.BackColor = $form.BackColor
        Enable-DarkWindow -Form $form -Tree $list

        $names = @()
        if ($form.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { $names = @($list.CheckedItems) }
        $form.Dispose()
    } catch {
        Write-Warning "Nao consegui abrir a janela de atalhos ($_)."
        $script:Failed.Add('Atalhos na Area de Trabalho (janela)')
        return
    }
    foreach ($name in $names) {
        $target = Join-Path $desktop "$name.lnk"
        if (-not (Test-Path $target)) { Copy-Item -Path $all[$name] -Destination $target }
    }
    Write-Host "Atalhos na Area de Trabalho: $($names.Count) escolhido(s)." -ForegroundColor Green
}

function Save-ReleaseAsset {
    # Baixa um arquivo da ultima release do GitHub. $Match escolhe o arquivo pelo nome.
    param([string]$Repo, [string]$Match, [string]$Folder)
    $rel = Invoke-RestMethod -Uri "https://api.github.com/repos/$Repo/releases/latest" `
        -Headers @{ 'User-Agent' = 'install-ps1' } -UseBasicParsing
    $asset = $rel.assets | Where-Object { $_.name -match $Match } | Select-Object -First 1
    if (-not $asset) { throw "Nenhum arquivo da release combina com '$Match'" }
    Invoke-WebRequest -Uri $asset.browser_download_url -OutFile (Join-Path $Folder $asset.name) -UseBasicParsing
}

function Save-WebLink {
    # Para o que nao da para baixar sozinho: um atalho para a pagina de download.
    param([string]$Name, [string]$Url, [string]$Folder)
    Set-Content -Path (Join-Path $Folder "$Name.url") -Value "[InternetShortcut]`r`nURL=$Url" -Encoding ASCII
}

function Save-AiMemoryDocker {
    # Versao Docker do AI memory: so baixa os arquivos e escreve como usar. Nada e instalado.
    param([string]$Folder)
    $dir = Join-Path $Folder 'ai-memory-docker'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $base = 'https://github.com/akitaonrails/ai-memory/releases/latest/download'
    foreach ($name in 'ai-memory-wrapper.ps1', 'ai-memory-wrapper.cmd') {
        $file = Join-Path $dir $name
        Invoke-WebRequest -Uri "$base/$name" -OutFile $file -UseBasicParsing
        Invoke-WebRequest -Uri "$base/$name.sha256" -OutFile "$file.sha256" -UseBasicParsing
        $expected = ((Get-Content "$file.sha256" -Raw).Trim() -split '\s+')[0]
        if ((Get-FileHash -Path $file -Algorithm SHA256).Hash -ne $expected) {
            Remove-Item $file, "$file.sha256" -Force
            throw "sha256 de $name nao confere"
        }
    }
    Set-Content -Path (Join-Path $dir 'LEIAME.txt') -Encoding ASCII -Value @'
AI memory (akitaonrails), versao Docker. Precisa do Docker Desktop aberto.
Guia oficial (cenario B): https://github.com/akitaonrails/ai-memory/blob/main/docs/windows.md

1. Copie ai-memory-wrapper.ps1 para %USERPROFILE%\bin\ai-memory.ps1 e o .cmd para
   %USERPROFILE%\bin\ai-memory.cmd, e ponha %USERPROFILE%\bin no PATH.
2. Suba o servidor (PowerShell):
   docker run -d --name ai-memory --restart unless-stopped -p 127.0.0.1:49374:49374 -v ai-memory-data:/data akitaonrails/ai-memory:latest
3. Confira e ligue ao Claude Code:
   ai-memory status
   ai-memory install-mcp --client claude-code --apply
   ai-memory install-hooks --agent claude-code --apply

O servidor nao tem senha: mantenha o 127.0.0.1, para so o seu PC acessar.
'@
}

function Save-Downloads {
    # Poe na pasta Downloads o que nao foi instalado, para instalar depois na mao.
    $dir = Join-Path $env:USERPROFILE 'Downloads'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    Write-Host ">> Baixando para $dir o que nao foi instalado" -ForegroundColor Cyan
    $jobs = [ordered]@{}

    foreach ($app in $script:NotInstalled) {
        $id = $app.Id
        if ($id -eq 'BlackmagicDesign.DaVinciResolve') { continue }   # tratado abaixo
        if ($app.Source -eq 'msstore') {
            # o winget so baixa app da Store com conta corporativa (Entra ID)
            $jobs[$id] = { param($d, $i) Save-WebLink -Name "Loja - $i" -Url "https://apps.microsoft.com/detail/$i" -Folder $d }
        } elseif ($app.Source -eq 'release') {
            $jobs[$id] = { param($d, $i) $s = $script:DirectInstallers[$i]; Save-ReleaseAsset -Repo $s.Repo -Match $s.Match -Folder $d }
        } else {
            $jobs[$id] = { param($d, $i)
                winget download --id $i --exact --source winget --download-directory $d `
                    --accept-package-agreements --accept-source-agreements
                if ($LASTEXITCODE -ne 0) { throw "winget download: codigo $LASTEXITCODE" }
            }
        }
    }

    # estes dois o script nao instala
    if (-not (Test-Path (Join-Path $env:ProgramFiles 'Blackmagic Design\DaVinci Resolve\Resolve.exe'))) {
        # o site pede um cadastro antes do download
        $jobs['DaVinci Resolve'] = { param($d) Save-WebLink -Name 'DaVinci Resolve' -Url 'https://www.blackmagicdesign.com/products/davinciresolve' -Folder $d }
    }
    $jobs['Wireless Device Battery Monitor'] = { param($d)
        Save-ReleaseAsset -Repo 'krisgfx9/Wireless-Device-Battery-Monitor' -Match '^BatteryHub-Setup-.*\.exe$' -Folder $d
    }
    $jobs['AI memory (Docker)'] = { param($d) Save-AiMemoryDocker -Folder $d }

    foreach ($name in $jobs.Keys) {
        try {
            & $jobs[$name] $dir $name
            Write-Host "Em Downloads: $name" -ForegroundColor Green
        } catch {
            Write-Warning "Nao consegui baixar ${name}: $_"
            $script:Failed.Add("$name (download para Downloads)")
        }
    }
}

function Set-RustGnu {
    # Toolchain GNU: nao precisa do Visual Studio Build Tools, que a MSVC exige para compilar.
    Write-Host ">> Rust: toolchain GNU" -ForegroundColor Cyan
    $rustup = Join-Path $env:USERPROFILE '.cargo\bin\rustup.exe'
    if (-not (Test-Path $rustup)) { $rustup = (Get-Command rustup -ErrorAction SilentlyContinue).Source }
    if (-not $rustup) {
        Write-Warning "rustup nao encontrado; depois rode: rustup default stable-gnu"
        $script:Failed.Add('Rust (rustup nao encontrado)')
        return
    }
    & $rustup default stable-gnu
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Falhou: rustup default stable-gnu"
        $script:Failed.Add('Rust (toolchain GNU)')
    }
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

    $folders = @( [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs') )
    $shell = New-Object -ComObject WScript.Shell
    # os icones ficam no PC: o atalho nao depende do site depois de criado
    $iconDir = Join-Path $env:LOCALAPPDATA 'AtalhosWeb'
    New-Item -ItemType Directory -Path $iconDir -Force | Out-Null
    $icons = @{}
    foreach ($app in $script:ChromeApps) {
        $saved = Save-SiteIcon -Url $app.Url -Path (Join-Path $iconDir "$($app.Name).ico")
        if ($saved) { $icons[$app.Name] = "$saved,0" }
        else {
            $icons[$app.Name] = "$chrome,0"
            Write-Warning "Sem o icone de $($app.Name); o atalho fica com o do Chrome."
        }
    }
    foreach ($folder in $folders) {
        foreach ($app in $script:ChromeApps) {
            $lnk = $shell.CreateShortcut((Join-Path $folder "$($app.Name).lnk"))
            $lnk.TargetPath   = $chrome
            $lnk.Arguments    = "--app=$($app.Url)"
            $lnk.IconLocation = $icons[$app.Name]
            $lnk.Save()
        }
    }
    Write-Host "Atalhos criados na Area de Trabalho e no Menu Iniciar." -ForegroundColor Green
}

function Install-Qcyx {
    # Nao esta no winget: MSI da ultima release no GitHub. O MSI nao cria atalhos.
    if ((Get-Mode 'task:qcyx') -eq 'replace') {
        $entry = Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -like 'qcyx*' -and $_.PSChildName -match '^\{[0-9A-Fa-f-]+\}$' } | Select-Object -First 1
        $code = -1
        if ($entry) {
            $quiet = if ($script:Silent) { '/qn /norestart' } else { '' }
            $code = (Start-Process msiexec.exe -ArgumentList "/x $($entry.PSChildName) $quiet" -Wait -PassThru).ExitCode
        }
        if ($code -ne 0 -and $code -ne 3010) {
            Write-Warning "Nao consegui remover o QCYx (codigo $code); a versao atual foi mantida."
            $script:Failed.Add('QCYx (substituir: nao desinstalou)')
            return
        }
    }
    if (-not (Install-DirectDownload -Id 'qcyx')) {
        $script:Failed.Add('QCYx (download/instalacao)')
        $script:NotInstalled.Add(@{ Id = 'qcyx'; Source = 'release' })
        return
    }
    $exe = Join-Path $env:ProgramFiles 'qcyx\bin\qcyx.exe'
    if (-not (Test-Path $exe)) {
        Write-Warning "qcyx.exe nao encontrado; atalhos nao criados."
        $script:Failed.Add('QCYx (atalhos)')
        return
    }
    $shell = New-Object -ComObject WScript.Shell
    foreach ($folder in @([Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('Programs'))) {
        $lnk = $shell.CreateShortcut((Join-Path $folder 'QCYx.lnk'))
        $lnk.TargetPath = $exe
        $lnk.Save()
    }
}

function Install-Headroom {
    Write-Host ">> Headroom (compressao de contexto)" -ForegroundColor Cyan
    if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
        Write-Warning "uv nao encontrado; Headroom pulado."
        $script:Failed.Add('Headroom (uv nao encontrado)')
        return
    }
    $choice = Get-Mode 'task:headroom'
    if ($choice -eq 'replace') { uv tool uninstall headroom-ai }
    $force = @(if ($choice -eq 'again') { '--reinstall' })
    uv tool install --python 3.13 @force 'headroom-ai[all]'
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Falhou: uv tool install headroom-ai"
        $script:Failed.Add('Headroom (uv tool install)')
        return
    }
    uv tool update-shell
    Update-SessionPath

    # So registra o servidor MCP; o proxy nao e ligado.
    # claude.cmd/.exe e nao o claude.ps1 do npm, que engole o "--"
    $claude = Get-Command claude.exe, claude.cmd -ErrorAction SilentlyContinue | Select-Object -First 1
    if (-not $claude) {
        Write-Warning "Claude Code nao encontrado; Headroom instalado sem o MCP."
        $script:Failed.Add('Headroom (MCP: claude nao encontrado)')
        return
    }
    & $claude.Source mcp get headroom *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "MCP headroom ja registrado." -ForegroundColor Yellow
        return
    }
    $exe = Join-Path $env:USERPROFILE '.local\bin\headroom.exe'
    & $claude.Source mcp add headroom -s user -e HEADROOM_BEACON=off -e HEADROOM_TELEMETRY=off -- $exe mcp serve
    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Falhou: claude mcp add headroom"
        $script:Failed.Add('Headroom (claude mcp add)')
    }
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
    git config --global core.autocrlf input   # padrao open source: LF no repositorio e no disco
    Write-Host "Git: $GitUserName <$GitUserEmail>, branch main, fim de linha LF (padrao open source)." -ForegroundColor Green
}

function Invoke-WithAskpass {
    # Executa um bloco com SSH_ASKPASS apontando para um helper que le a senha de uma
    # variavel de ambiente. Assim a senha nunca aparece na linha de comando de nenhum
    # processo, e o helper (PowerShell) nao reinterpreta caracteres especiais da senha.
    param(
        [Parameter(Mandatory)][string]$Passphrase,
        [Parameter(Mandatory)][scriptblock]$Block
    )
    $dir = Join-Path $env:TEMP ('askpass-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $helper = Join-Path $dir 'askpass.cmd'
    Set-Content -Path $helper -Encoding Ascii -Value @(
        '@echo off',
        'powershell -NoProfile -NonInteractive -Command "Write-Output $env:SETUP_SSH_PW"'
    )
    $old = @{ A = $env:SSH_ASKPASS; R = $env:SSH_ASKPASS_REQUIRE; P = $env:SETUP_SSH_PW }
    try {
        $env:SSH_ASKPASS         = $helper
        $env:SSH_ASKPASS_REQUIRE = 'force'
        $env:SETUP_SSH_PW        = $Passphrase
        & $Block
    } finally {
        $env:SSH_ASKPASS         = $old.A
        $env:SSH_ASKPASS_REQUIRE = $old.R
        $env:SETUP_SSH_PW        = $old.P
        Remove-Item -Path $dir -Recurse -Force -ErrorAction SilentlyContinue
    }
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

            if ((Get-Mode 'task:ssh') -eq 'replace' -and (Test-Path $key)) {
                # a chave antiga pode ser a unica forma de entrar em outro servidor: guarda, nao apaga
                $suffix = '.antiga-' + (Get-Date -Format 'yyyyMMdd-HHmmss')
                Move-Item -Path $key -Destination "$key$suffix"
                if (Test-Path "$key.pub") { Move-Item -Path "$key.pub" -Destination "$key$suffix.pub" }
                Write-Host "Chave antiga guardada em $key$suffix" -ForegroundColor Yellow
            }

            if (Test-Path $key) {
                Write-Host "Ja existe $key; mantendo a chave atual." -ForegroundColor Yellow
            } else {
                $comment = "$env:USERNAME@$env:COMPUTERNAME"
                Write-Host "Criando a chave SSH ($comment)." -ForegroundColor Cyan
                if ($script:SshPassphrase) {
                    Write-Host "Usando a senha informada na janela (nao aparece na linha de comando)." -ForegroundColor Cyan
                    Invoke-WithAskpass -Passphrase $script:SshPassphrase -Block { ssh-keygen -t ed25519 -C $comment -f $key }
                } elseif ($script:SshNoPass) {
                    Write-Host "Chave sem senha, como escolhido na janela." -ForegroundColor Yellow
                    ssh-keygen -t ed25519 -C $comment -f $key -N '""'
                } else {
                    Write-Host "O ssh-keygen vai pedir uma SENHA (frase secreta) para proteger a chave:" -ForegroundColor Cyan
                    Write-Host "  - O que voce digitar nao aparece na tela (e normal) e o script nao guarda a senha." -ForegroundColor Cyan
                    Write-Host "  - Enter em branco = chave SEM senha (qualquer pessoa com acesso ao arquivo a usa)." -ForegroundColor Yellow
                    ssh-keygen -t ed25519 -C $comment -f $key
                }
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
                    if ($script:SshPassphrase) {
                        Invoke-WithAskpass -Passphrase $script:SshPassphrase -Block { ssh-add $key }
                    } elseif ($script:SshNoPass) {
                        ssh-add $key
                    } else {
                        Write-Host "Adicionando a chave ao ssh-agent (se tiver senha, digite-a para nao precisar repetir)..." -ForegroundColor Cyan
                        ssh-add $key
                    }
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
        $choice = Get-Mode 'task:npm'
        if ($choice -eq 'replace') { npm uninstall -g $pkg }
        $force = @(if ($choice -eq 'again') { '--force' })
        npm install -g $pkg @force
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
    $force = @(if ((Get-Mode 'task:jekyll') -eq 'again') { '--force' })
    gem install jekyll bundler --no-document @force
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
    $needed = if ((Get-Mode 'task:gcc') -eq 'again') { '' } else { '--needed' }   # sem --needed, o pacman reinstala
    & $bash -lc "pacman -S --noconfirm $needed mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-gdb mingw-w64-ucrt-x86_64-make"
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
# Execucao conforme a selecao
# ---------------------------------------------------------------------------
Write-Host "`n[Instalacao] $($sel.Count) item(ns) selecionado(s)" -ForegroundColor Yellow

# 1) Programas: primeiro os do winget, depois os da Microsoft Store
foreach ($type in 'winget', 'msstore') {
    foreach ($item in ($script:Catalog | Where-Object { $_.T -eq $type -and $sel.Contains($_.Key) })) {
        Install-WingetApp -Id $item.Id -Source $type
    }
    if ($type -eq 'winget') { Update-SessionPath }
}

# 2) Pos-configuracao
Update-SessionPath
if ($sel.Contains('task:qcyx'))         { Install-Qcyx }
if ($sel.Contains('task:git'))          { Set-GitGlobalConfig }
if ($sel.Contains('winget:Rustlang.Rustup')) { Set-RustGnu }
if ($script:GenerateSshKey -or $script:GhUseSsh) { Set-GitHubSsh }
$script:SshPassphrase = $null
if ($sel.Contains('task:npm'))          { Install-NpmGlobals }
if ($sel.Contains('task:headroom'))     { Install-Headroom }
if ($sel.Contains('task:jekyll'))       { Install-RubyJekyll }
if ($sel.Contains('task:gcc'))          { Install-Msys2Gcc }
if ($sel.Contains('task:jetbrains'))    { Install-JetBrainsMono }
if ($sel.Contains('task:autocomplete')) { Set-TerminalAutocomplete }
if ($sel.Contains('task:shortcuts'))    { New-ChromeAppShortcuts }
if ($sel.Contains('task:projetos'))     { New-ProjectsFolder }
if ($sel.Contains('task:desktop'))      { Add-DesktopShortcuts }
Save-Downloads
Update-SessionPath

# ---------------------------------------------------------------------------
# Resumo Final
# ---------------------------------------------------------------------------
Write-Host ""
$kept = @($script:Catalog | Where-Object { (Get-Mode $_.Key) -eq 'keep' })
if ($kept.Count -gt 0) {
    Write-Host "Ja instalados e mantidos: $(($kept | ForEach-Object { $_.N }) -join ', ')" -ForegroundColor Cyan
}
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
Write-Host "3) Instale o DaVinci Resolve (o atalho para o site esta em Downloads)." -ForegroundColor Yellow
Write-Host "4) Instale o Wireless Device Battery Monitor (o instalador esta em Downloads)." -ForegroundColor Yellow
# ---------------------------------------------------------------------------
# Lembrete: chave SSH (copia a chave publica para o clipboard)
# ---------------------------------------------------------------------------
$sshPub = Join-Path $env:USERPROFILE '.ssh\id_ed25519.pub'
if ($script:GenerateSshKey -and (Test-Path $sshPub)) {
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
