<#
.SYNOPSIS
  Pos-instalacao do Windows: abre direto a janela de selecao, onde voce marca o que instalar.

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
    @{ G='Desenvolvimento'; T='winget'; Id='RubyInstallerTeam.Ruby.4.0';     N='Ruby 4.0';                              D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='StrawberryPerl.StrawberryPerl';  N='Strawberry Perl';                       D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='MSYS2.MSYS2';                    N='MSYS2';                                 D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='MiKTeX.MiKTeX';                  N='MiKTeX (LaTeX)';                        D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='yt-dlp.yt-dlp';                  N='yt-dlp';                                D=$true }
    @{ G='Desenvolvimento'; T='winget'; Id='Microsoft.PowerShell';           N='PowerShell 7';                          D=$true }

    @{ G='Inteligencia artificial'; T='winget';  Id='Anthropic.Claude';      N='Claude (desktop)';                      D=$true }
    @{ G='Inteligencia artificial'; T='winget';  Id='OpenAI.Codex';          N='Codex';                                 D=$true }
    @{ G='Inteligencia artificial'; T='winget';  Id='Google.GeminiDesktop';  N='Gemini (desktop)';                       D=$true }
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
)
foreach ($c in $script:Catalog) { $c.Key = "$($c.T):$($c.Id)" }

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
    param([string]$DefaultName, [string]$DefaultEmail)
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
    $top.Height = 82
    $intro = New-Object System.Windows.Forms.Label
    $intro.Text = "Preencha tudo aqui. Depois de clicar em Instalar, o script roda sozinho. A unica etapa manual e autorizar o login do GitHub no navegador (se voce marcar a chave SSH)."
    $intro.SetBounds(10, 8, 680, 44)
    $hint = New-Object System.Windows.Forms.Label
    $hint.Text = "Marque ou desmarque item por item abaixo. Clicar na caixa de um grupo marca tudo dentro dele."
    $hint.SetBounds(10, 56, 680, 22)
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
    $tbName = New-Object System.Windows.Forms.TextBox; $tbName.Text = $DefaultName; $tbName.SetBounds(72, 25, 250, 26)
    $l2 = New-Object System.Windows.Forms.Label; $l2.Text = 'E-mail:'; $l2.SetBounds(336, 28, 62, 24)
    $tbEmail = New-Object System.Windows.Forms.TextBox; $tbEmail.Text = $DefaultEmail; $tbEmail.SetBounds(400, 25, 266, 26)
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
    param([string]$DefaultName, [string]$DefaultEmail)
    $form = New-SetupWizard -DefaultName $DefaultName -DefaultEmail $DefaultEmail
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
    param([string]$DefaultName, [string]$DefaultEmail)
    Write-Host "Sem a janela, vou instalar a selecao padrao (todos os itens que vem marcados nela)."

    $keys = New-Object System.Collections.Generic.List[string]
    foreach ($k in (Get-DefaultKeys)) { $keys.Add($k) }

    Write-Host ""
    Write-Host "--- Modo de instalacao ---" -ForegroundColor Cyan
    Write-Host "  Silencioso: instala tudo sem janelas, sem precisar de cliques."
    Write-Host "  Nao silencioso: abre o instalador de cada programa para voce acompanhar."
    $silent = Read-YesNo -Question "Deseja instalar os programas silenciosamente?" -Default $true

    $name = $DefaultName; $email = $DefaultEmail
    if ($keys -contains 'task:git') {
        Write-Host ""
        Write-Host "--- Configuracao do Git (Enter mantem o valor entre colchetes) ---" -ForegroundColor Cyan
        do {
            $inName = Read-Host "Nome para os commits do Git [$name]"
            if (-not [string]::IsNullOrWhiteSpace($inName)) { $name = $inName.Trim() }
        } while ($name -eq '')
        do {
            $inEmail = (Read-Host "E-mail para os commits do Git [$email]").Trim()
            if ($inEmail -eq '' -and $email -ne '') { break }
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
# Valores que ja aparecem preenchidos (deixe vazio para digitar na hora)
$GitUserName  = ''
$GitUserEmail = ''

$cfg = $null
$wizardOk = $true
try {
    Write-Host "Abrindo a janela de configuracao..." -ForegroundColor Cyan
    $cfg = Show-SetupWizard -DefaultName $GitUserName -DefaultEmail $GitUserEmail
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
    $cfg = Get-ConsoleSetup -DefaultName $GitUserName -DefaultEmail $GitUserEmail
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

function Install-Qcyx {
    # Nao esta no winget: MSI da ultima release no GitHub. O MSI nao cria atalhos.
    if (-not (Install-DirectDownload -Id 'qcyx')) {
        $script:Failed.Add('QCYx (download/instalacao)')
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
    uv tool install --python 3.13 'headroom-ai[all]'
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
if ($script:GenerateSshKey -or $script:GhUseSsh) { Set-GitHubSsh }
$script:SshPassphrase = $null
if ($sel.Contains('task:npm'))          { Install-NpmGlobals }
if ($sel.Contains('task:headroom'))     { Install-Headroom }
if ($sel.Contains('task:jekyll'))       { Install-RubyJekyll }
if ($sel.Contains('task:gcc'))          { Install-Msys2Gcc }
if ($sel.Contains('task:jetbrains'))    { Install-JetBrainsMono }
if ($sel.Contains('task:autocomplete')) { Set-TerminalAutocomplete }
if ($sel.Contains('task:shortcuts'))    { New-ChromeAppShortcuts }
Update-SessionPath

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
