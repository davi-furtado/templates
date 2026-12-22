# Templates

Arquivos de configuração e modelos de projeto que uso em todas as máquinas e projetos.

## Estrutura

```text
agentes/                      instruções para agentes, copiadas para todo projeto novo
  AGENTS.md                   instruções do projeto
  CLAUDE.md                   só importa o AGENTS.md
  ligar-claude.ps1            liga .claude\skills a .agents\skills
skills/                       skills globais do Claude Code
  atualizar-pendrive          atualiza este repo e o pendrive
  criar-projeto               cria um projeto novo
vscode/                       configuração do VS Code
  settings.json               configurações do usuário (organizado por seção e por linguagem)
  extensions.txt              extensões instaladas, uma por linha (code --install-extension)
  .markdownlint.json          regras do markdownlint
web/                          modelos de sites
  astro/                      Astro + Tailwind v4, deploy no GitHub Pages
  html-estatico/              HTML/CSS/JS puro com deploy no GitHub Pages
  vite/                       configuração do Vite e roteador para o servidor de desenvolvimento
pendrive/                     o que fica no pendrive (espelha D:\pendrive)
  windows-installation/       install.ps1 (pós-instalação), autounattend.xml, Windhawk
  ventoy/                     ventoy.json
apps/                         configuração de programas
  xournalpp/                  paletas, barra de ferramentas e configurações
.editorconfig                 padrão de formatação deste repositório
```

## Como usar

- **Agentes:** copie o conteúdo de `agentes/` para a raiz do projeto, ponha `.claude/` no `.gitignore` e rode `ligar-claude.ps1`.
- **Skills:** copie o conteúdo de `skills/` para `%USERPROFILE%\.claude\skills\`.
- **VS Code:** copie `vscode/settings.json` para `%APPDATA%\Code\User\settings.json` e instale as extensões com `Get-Content vscode\extensions.txt | ForEach-Object { code --install-extension $_ }`.
- **Site com Astro:** copie `web/astro/` para o novo projeto e siga o `README.md` dessa pasta.
- **Windows novo:** rode `pendrive/windows-installation/install.ps1` como administrador (veja o cabeçalho do arquivo).
