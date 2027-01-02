---
name: atualizar-pendrive
description: Use quando o usuário pedir para atualizar, sincronizar ou salvar o pendrive ou o repositório templates - repos e arquivos do pendrive, ISOs, Ventoy em pendrive vazio, settings.json e extensões do VS Code, skills.
---

# Atualizar templates e pendrive

Primeiro o `templates` (parte A), depois o pendrive (parte B). Se o usuário pedir só um dos dois, faça só aquela parte.

## Antes de tudo: pergunte as pastas

Esta skill não tem pasta padrão. Pergunte ao usuário onde fica cada uma que a parte pedida usa, numa mensagem só, e espere a resposta. Não suponha nem procure pelo disco; o que ele já disse nesta conversa não precisa ser perguntado de novo.

| Variável | O que é | Usada em |
|---|---|---|
| `$templates` | a cópia local do repositório `templates` | parte A |
| `$origem` | a pasta do PC que é a fonte dos arquivos do pendrive | partes A e B |
| `$pendrive` | a letra do pendrive, só com os dois-pontos (`X:`) | partes A3 e B |
| `$projetos` | a pasta do PC onde ficam os repositórios | parte B |

- Guarde os caminhos sem barra no final e confira que cada um existe antes de usar.
- O terminal esquece as variáveis entre um comando e outro: defina-as de novo no começo de cada bloco. Se alguma estiver vazia, pare: um caminho pela metade aponta para outro lugar do disco.
- Nos blocos em Bash, use as mesmas variáveis no formato do Git Bash: `X:\pasta` vira `/x/pasta`, e `X:` vira `/x`.
- Nos textos abaixo, `$pendrive\ISOs` e parecidos são esses caminhos já preenchidos.

## Parte A: templates

Repo `davi-furtado/templates`, branch `main`.

### A1. VS Code: settings.json

1. Compare `%APPDATA%\Code\User\settings.json` com `$templates\vscode\settings.json` ignorando CRLF: `diff --strip-trailing-cr`.
2. Leia o template inteiro antes de editar. As mudanças do usuário são a verdade: traga-as para o template, **reorganizadas**. Alterações que o VS Code grava soltas no fim do arquivo vão para a seção/bloco certo do template (seções numeradas 1-8; configuração de linguagem junto do seu bloco `[linguagem]`), mantendo os comentários e o estilo (2 espaços, LF).
3. Se o usuário removeu entradas existentes, mantenha a remoção, mas **avise** quais saíram.
4. Depois de editar, copie o template para `%APPDATA%\Code\User\settings.json` (guarde antes um backup em `/tmp/settings.bak`) para que os dois fiquem idênticos.

### A2. VS Code: extensions.txt

```bash
code --list-extensions | tr -d '\r' | sort -f > /tmp/new.txt
diff <(tr -d '\r' < "$templates/vscode/extensions.txt") /tmp/new.txt   # mostre o que entrou/saiu
cp /tmp/new.txt "$templates/vscode/extensions.txt"
```

Um id por linha, ordem alfabética sem diferenciar maiúsculas, LF, sem versões.

### A3. Arquivos do pendrive

`$templates\pendrive\` espelha `$origem`, que é a fonte. Para cada arquivo de `git -C "$templates" ls-files pendrive`, compare com o correspondente em `$origem` ignorando CRLF e copie o que diferir. Se o último commit do arquivo no templates for mais novo que a data do arquivo em `$origem`, mostre o diff e pergunte qual vale (o de `$pendrive\` ajuda a decidir).

### A4. Skills

A fonte é `~/.claude/skills`. Copie `atualizar-pendrive` e `criar-projeto` para `$templates\skills\` e `$origem\skills\` (a parte B leva para `$pendrive\skills`):

```powershell
foreach ($s in 'atualizar-pendrive', 'criar-projeto') {
  foreach ($destino in "$templates\skills", "$origem\skills") {
    robocopy "$HOME\.claude\skills\$s" "$destino\$s" /E /NJH /NJS /NDL /NP
  }
}
```

### A5. Commit e push

- Se `git status` mostrar alterações que não vieram de A1-A4, avise antes de incluí-las.
- Commit em português, mensagem curta dizendo o que mudou, com a linha de coautoria padrão.
- O repositório é público: antes do commit, confira no `git diff` que não entrou senha, chave, e-mail, nome de usuário do Windows nem nome de projeto privado.
- `git push`. Só use `--amend` + `push --force-with-lease` se o usuário pedir.
- Informe o que mudou e o hash do commit.

## Parte B: pendrive

Quatro partes: (1) repositórios Git: os listados em `repos.txt` são clonados se faltarem e todos os que estiverem no pendrive são atualizados; (2) arquivos de `$origem` copiados para `$pendrive\`, mais as ISOs listadas em `ISOs.txt`; (3) o executável `$pendrive\youtube-downloader.exe`, gerado a partir do repo em `$projetos\youtube-downloader`; (4) os sites listados em `sites.txt`, só o `dist` de cada um. Se `$pendrive\` não existir, avise que o pendrive pode não estar conectado e pare. Se ele estiver **vazio**, instale o Ventoy antes (próxima seção).

## Pendrive vazio: instalar o Ventoy

Instalar o Ventoy **formata o disco inteiro**. O usuário já autorizou a instalação quando o pendrive está vazio, então não pergunte de novo, mas só siga se **todas** as conferências abaixo passarem. Se o pendrive já tem o Ventoy, pule esta seção. Se alguma conferência falhar, não instale: mostre o motivo e pergunte.

```powershell
$disco = Get-Partition -DriveLetter $pendrive[0] | Get-Disk
$particoes = Get-Partition -DiskNumber $disco.Number
$rotulos = $particoes | Get-Volume -ErrorAction SilentlyContinue | ForEach-Object FileSystemLabel
$arquivos = Get-ChildItem "$pendrive\" -Force -ErrorAction Stop | Where-Object Name -notin 'System Volume Information', '$RECYCLE.BIN'

if ($rotulos -contains 'VTOYEFI') { 'Já tem o Ventoy: pule para a Parte 1.' }
elseif ($disco.BusType -ne 'USB' -or $disco.IsBoot -or $disco.IsSystem) { 'NÃO INSTALE: não é um pendrive USB.' }
elseif ($arquivos) { 'NÃO INSTALE: há arquivos.'; $arquivos.Name }
elseif (@($particoes).Count -ne 1) { 'NÃO INSTALE: há outras partições no disco, que podem ter arquivos.' }
else { "VAZIO: disco $($disco.Number), $($disco.FriendlyName), $([math]::Round($disco.Size / 1GB)) GB" }
```

Só com o resultado `VAZIO`, diga ao usuário o modelo e o tamanho e instale. Se o Ventoy não estiver no PC, instale-o com `winget install --id Ventoy.Ventoy -e`.

```powershell
$exe = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Ventoy.Ventoy*" -Recurse -Filter Ventoy2Disk.exe -ErrorAction SilentlyContinue | Select-Object -First 1
if (-not $exe) { throw 'Ventoy2Disk.exe não encontrado: pergunte ao usuário onde está.' }
$fim = Join-Path $exe.DirectoryName 'cli_done.txt'
Remove-Item $fim -ErrorAction SilentlyContinue
Start-Process $exe.FullName -ArgumentList 'VTOYCLI', '/I', "/Drive:$pendrive" -WorkingDirectory $exe.DirectoryName -Verb RunAs -Wait
if ((Test-Path $fim) -and (Get-Content $fim -Raw).Trim() -eq '0') { 'Ventoy instalado.' } else { 'FALHOU: veja cli_log.txt na mesma pasta.' }
Get-Volume | Where-Object FileSystemLabel -in 'Ventoy', 'VTOYEFI' | Format-Table DriveLetter, FileSystemLabel, Size
```

- Nunca use `/NOUSBCheck`, que desliga a proteção contra apagar um disco interno.
- A partição que recebe os arquivos é a de rótulo `Ventoy`, não a `VTOYEFI`. Se ela ficou com outra letra, pare e confirme com o usuário antes de usar a nova em `$pendrive`.
- Se falhar, não tente de novo sozinho: mostre o log.
- Depois, siga para as partes 1 a 4, que clonam os repositórios e copiam o `ventoy.json`, as ISOs e o resto.

## As listas: repos.txt, ISOs.txt e sites.txt

São arquivos de texto que o usuário edita no PC; a cópia mestre fica em `$origem` e segue para o pendrive pela Parte 2. Em todas: uma entrada por linha, `#` começa comentário (a linha inteira ou o resto dela), linhas em branco são ignoradas e `\r` é descartado. Mantêm-se os nomes `.txt` (abrem com duplo clique no Bloco de Notas e `repos.txt` já existia no pendrive); nomes como `.repos` e `.isos` não trazem vantagem. Se uma lista não existir, avise no relatório e pule só a parte que depende dela.

- `$origem\repos\repos.txt` (vai para `$pendrive\repos\repos.txt`): um repositório do GitHub por linha, no formato `dono/repo` (ex.: `davi-furtado/bisca`). Cada um é clonado em `$pendrive\repos\<repo>` se ainda não existir (Parte 1).
- `$origem\ISOs\ISOs.txt` (vai para `$pendrive\ISOs\ISOs.txt`): um **nome exato de arquivo** de `$origem\ISOs` por linha. Só as ISOs listadas são copiadas para `$pendrive\ISOs` (Parte 2). O arquivo é criado com todas as ISOs comentadas: o usuário escolhe tirando o `#`.
- `$origem\repos\sites.txt` (vai para `$pendrive\repos\sites.txt`): um site por linha, no formato `pasta branch [destino]` (ex.: `meu-site main` ou `meu-site main dominio`), em que `pasta` é o nome do repo em `$projetos`. O `destino`, opcional, é o argumento passado ao build (`npm run build -- <destino>`), para sites que geram mais de um endereço. O build de cada um vai para `$pendrive\<pasta>` (Parte 4).

As listas são pessoais e ficam **fora** do repositório `templates`, que é público: nunca as inclua no commit da parte A.

## Parte 1: repositórios Git no pendrive

Primeiro, **clone os que faltam** segundo `repos.txt`. Ignore linha fora do formato `dono/repo` (reporte). O repo completo de um site em `$pendrive\repos` é mantido normalmente (independe da pasta da Parte 4, que é só o build). Clone pelo endereço HTTPS, sem alterar nada do que já existe:

```bash
while IFS= read -r linha || [ -n "$linha" ]; do   # o "|| [ -n ... ]" pega a última linha sem quebra final
  linha=$(printf '%s' "${linha%%#*}" | tr -d '\r' | xargs)
  [ -z "$linha" ] && continue
  case "$linha" in */*) ;; *) echo "IGNORADO (formato inválido): $linha"; continue;; esac
  nome="${linha##*/}"
  [ -e "$pendrive/repos/$nome/.git" ] && continue
  echo "== clonando $linha"
  git clone "https://github.com/$linha.git" "$pendrive/repos/$nome" 2>&1 | tail -3
done < "$origem/repos/repos.txt"
```

Depois, **descubra** os repositórios a cada execução (não há outra lista fixa). É repositório toda pasta que contenha `.git` em `$pendrive\repos\*`, em `$pendrive\*` (primeiro nível) ou em `$pendrive\*\*` (segundo nível), ignorando `ISOs`, `System Volume Information` e as pastas de `sites.txt` (tratadas na Parte 4). Atualize **sem perder trabalho** (Bash, sintaxe POSIX):

```bash
for g in "$pendrive"/*/.git "$pendrive"/*/*/.git; do
  [ -e "$g" ] || continue
  d=$(dirname "$g")
  case "$d" in "$pendrive"/ISOs*|"$pendrive"/System\ Volume\ Information*) continue;; esac
  echo "== ${d#"$pendrive"/} [$(git -C "$d" branch --show-current)]"
  if [ -n "$(git -C "$d" status --porcelain)" ]; then
    echo "PULADO: há alterações locais não commitadas"
    continue
  fi
  git -C "$d" pull --ff-only 2>&1 | tail -3
done
```

Por fim, garanta em cada repo de `$pendrive\repos\` o remote `local`, apontando para o repo de mesmo nome no PC (PowerShell):

```powershell
Get-ChildItem "$pendrive\repos" -Directory | Where-Object { Test-Path "$($_.FullName)\.git" } | ForEach-Object {
  $alvo = "$projetos\$($_.Name)\"
  if (-not (Test-Path "${alvo}.git")) { "sem repo em $alvo : $($_.Name)"; return }
  $verbo = if ((git -c safe.directory=* -C $_.FullName remote) -contains 'local') { 'set-url' } else { 'add' }
  git -c safe.directory=* -C $_.FullName remote $verbo local $alvo
}
```

O `origin` continua como está e o `pull` continua vindo dele.

- Use só `pull --ff-only`: nunca `reset --hard`, `stash`, `merge`, `rebase` nem `--force`.
- Repositório com alterações locais, sem upstream ou sem fast-forward é **pulado e reportado**.
- Se aparecer "dubious ownership", use `-c safe.directory=<pasta>` só naquela chamada, sem mexer na configuração global.
- Nos repos do pendrive, não faça commit nem push. Só clone o que estiver em `repos.txt`; nunca por conta própria. Repositório que está no pendrive mas **não** está na lista continua sendo atualizado; apenas cite "fora da lista" no relatório. Nunca apague pasta por não estar na lista.
- Se um clone falhar (rede, repo privado, inexistente), reporte e siga com os demais.
- Se não achar nenhum repositório, diga isso no relatório.

## Parte 2: arquivos de `$origem` para o pendrive

Cada pasta de `$origem` vai para a pasta de mesmo nome em `$pendrive\`, **exceto**:

- `ISOs`: **não** entra nessa cópia em bloco; é tratada à parte, só pelo que está em `ISOs.txt` (seção "ISOs" abaixo).

Use PowerShell. Primeiro uma simulação (`/L`), mostre o que mudaria e só então copie:

```powershell
$excluir = 'ISOs'
Get-ChildItem $origem -Directory | Where-Object { $_.Name -notin $excluir } | ForEach-Object {
  robocopy $_.FullName "$pendrive\$($_.Name)" /E /XO /L /NJH /NJS /NDL /NP   # simulação
}
```

Depois, sem `/L`, a mesma linha de fato copia. Regras:

- `/E /XO`: copia arquivos novos e mais recentes, **sem apagar** nada do destino (nunca use `/MIR` nem `/PURGE`) e sem sobrescrever arquivo mais novo em `$pendrive\`.
- Arquivos soltos na raiz de `$origem` (se houver) são copiados do mesmo jeito para a raiz de `$pendrive\`.
- **Qualquer arquivo ou pasta que esteja em `$pendrive\` e não exista em `$origem` não deve ser alterado** (nem apagado, movido, renomeado ou sobrescrito), ex.: `repos`. As únicas exceções são o `youtube-downloader.exe` (Parte 3) e as pastas de `sites.txt` (Parte 4), regenerados de propósito.
- Se `$origem` tiver uma pasta nova, ela é criada no pendrive; mencione isso no relatório.

### ISOs (só as de ISOs.txt)

Depois da cópia em bloco, trate as ISOs, também com simulação antes (nada é copiado nesta etapa).

```powershell
$lista = "$origem\ISOs\ISOs.txt"
$nomes = Get-Content $lista | ForEach-Object { ($_ -split '#')[0].Trim() } | Where-Object { $_ }
New-Item -ItemType Directory -Force "$pendrive\ISOs" | Out-Null
$falta = 0
foreach ($n in $nomes) {
  $o = Join-Path "$origem\ISOs" $n; $d = Join-Path "$pendrive\ISOs" $n
  if (-not (Test-Path -LiteralPath $o)) { "NÃO ENCONTRADA em $origem\ISOs: $n"; continue }
  $fo = Get-Item -LiteralPath $o
  if (-not (Test-Path -LiteralPath $d) -or (Get-Item -LiteralPath $d).LastWriteTime -lt $fo.LastWriteTime -or (Get-Item -LiteralPath $d).Length -ne $fo.Length) { $falta += $fo.Length; "COPIAR: $n ({0:N1} GB)" -f ($fo.Length/1GB) }
}
"Total a copiar: {0:N1} GB; livre no pendrive: {1:N1} GB" -f ($falta/1GB), ((Get-PSDrive $pendrive[0]).Free/1GB)
```

- Se o total a copiar não couber no espaço livre do pendrive, **não copie nenhuma ISO**: mostre a conta e peça ao usuário para enxugar a lista (ou liberar espaço).
- Cabendo, copie uma a uma com `robocopy "$origem\ISOs" "$pendrive\ISOs" "<nome>" /XO /NJH /NJS /NP` (cópias grandes: rode em segundo plano se passarem do limite do shell) e depois copie também o `ISOs.txt` (`robocopy "$origem\ISOs" "$pendrive\ISOs" ISOs.txt /XO`).
- **Nunca apague, renomeie nem sobrescreva por versão mais antiga** nada em `$pendrive\ISOs`. Uma ISO que está em `$pendrive\ISOs` e **não** consta em `ISOs.txt` não é tocada: só liste no relatório como "fora da lista" (o usuário decide se apaga).
- Linha da lista sem arquivo correspondente em `$origem\ISOs` é reportada, sem erro fatal.
- Ao final, se `$origem\ventoy\ventoy.json` apontar (em `auto_install`) para uma ISO que não existe em `$pendrive\ISOs`, avise no relatório.

### Nome padrão das ISOs

Ao adicionar uma ISO nova, padronize o nome como `sistema-versão.extensão`, em que `versão` é só o código/número principal que, sozinho, já identifica a versão (ex.: `windows-11-25H2.iso`). Tire a palavra `linux` do nome das distros (ex.: `ubuntu`, não `linux-ubuntu`), **exceto** o Linux Mint, que mantém (`linux-mint-22.3.iso`). Mantenha o `os` quando fizer parte do nome do sistema (`zorin-os-18.2.iso`, `elementary-os-8.1.iso`, `pop-os-26.04.iso`). Ao renomear uma ISO existente, troque o nome nos dois lados (`$origem\ISOs` e `$pendrive\ISOs`) e atualize `ISOs.txt` nos dois lugares.

## Parte 3: youtube-downloader.exe

O `$pendrive\youtube-downloader.exe` é o `dist\interface.exe` do repo `$projetos\youtube-downloader`, gerado com PyInstaller. Use PowerShell:

```powershell
cd "$projetos\youtube-downloader"
git pull --ff-only                      # se houver alterações locais, avise e use o código como está
$ffmpeg = (Get-Command ffmpeg).Source   # ffmpeg do winget; sem ele, pare e avise
uv run pyinstaller --noconsole --onefile --clean --collect-all customtkinter --add-binary "$ffmpeg;." interface.py
```

Se o build der certo:

1. Copie `$projetos\youtube-downloader\dist\interface.exe` para `$pendrive\youtube-downloader.exe` (sobrescreve). Se o build falhar, **não** toque no exe antigo do pendrive e mostre o erro.
2. Limpe os artefatos em `$projetos\youtube-downloader`: apague `build\`, todo `__pycache__\` (fora de `.venv\`) e os arquivos `*.spec`. **Mantenha `dist\`** (e `.venv\`, `cookies.txt`, `links.txt`).
3. Confira com `Get-Item` o tamanho e a data do `$pendrive\youtube-downloader.exe`.

O build leva alguns minutos; rode em segundo plano se passar do limite do shell.

## Parte 4: sites prontos (só o dist)

Cada site de `sites.txt` vai para o pendrive **somente como build**: `$pendrive\<pasta>` contém o conteúdo da pasta `dist` gerada pela branch indicada do repo `$projetos\<pasta>`. Nunca copie o repositório em si para `$pendrive\<pasta>` (o repo completo fica em `$pendrive\repos`, via `repos.txt`). Só o que está commitado e enviado para a `origin` entra no build. Não mexa na árvore de trabalho de `$projetos\<pasta>` (pode ter alterações não commitadas): construa num worktree temporário. Para cada linha da lista:

```powershell
$pasta, $branch, $destino = '<pasta>', '<branch>', '<destino>'   # da linha de sites.txt; sem destino, use ''
$repo = "$projetos\$pasta"; $tmp = Join-Path $env:TEMP "site-$pasta"
git -C $repo fetch origin $branch 2>&1           # deixa o commit em FETCH_HEAD
if ($LASTEXITCODE -ne 0) { "branch inexistente: $branch"; return }   # PULE este site e avise
if (Test-Path $tmp) { git -C $repo worktree remove --force $tmp }
git -C $repo worktree add --detach $tmp FETCH_HEAD
cd $tmp; npm ci
if ($destino) { npm run build -- $destino } else { npm run build }
```

- Se a branch não existir ou o build falhar, **não toque** em `$pendrive\<pasta>` e reporte.
- Se o build der certo, espelhe: `robocopy "$tmp\dist" "$pendrive\$pasta" /MIR /NJH /NJS /NDL /NP`. Estas são as **únicas** pastas onde `/MIR` é permitido, porque são 100% geradas. Antes, confira que `$pendrive` e `$pasta` não estão vazios e que `$tmp\dist\index.html` existe.
- Depois remova o worktree (`git -C $repo worktree remove --force $tmp`) e confira que `$pendrive\<pasta>\index.html` existe.
- `$pendrive\repos\<pasta>` (repo completo) convive com `$pendrive\<pasta>` (só o build): são coisas diferentes, não avise nem apague nenhum dos dois.

## Relatório final

Uma tabela curta. Se o Ventoy foi instalado, comece por isso (disco e tamanho). Repositórios descobertos: caminho, branch, resultado (já atualizado / N commits / pulado + motivo / erro de rede). Arquivos: pasta, quantos arquivos copiados ou "já em dia". Inclua o resultado do exe (tamanho, data, build ok/falhou) e de cada site de `sites.txt` (commit da branch usada, build ok/falhou/branch inexistente). Inclua o resultado dos clones de `repos.txt` (clonado / já existia / falhou) e das ISOs de `ISOs.txt` (copiada / já em dia / não encontrada na origem / sem espaço), mais as ISOs de `$pendrive\ISOs` fora da lista e os repos fora da lista, só citados.
