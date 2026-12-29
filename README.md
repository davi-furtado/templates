<div align="center">

# Templates

_Arquivos de configuração e modelos de projeto que uso em todas as máquinas e projetos._

![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge)
![VS Code](https://img.shields.io/badge/VS_Code-007ACC?style=for-the-badge)
![Astro](https://img.shields.io/badge/Astro-BC52EE?style=for-the-badge&logo=astro&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white)
[![Licença MIT](https://img.shields.io/badge/licen%C3%A7a-MIT-green?style=for-the-badge)](LICENSE)

🇧🇷 Português | [🇺🇸 English](en.md)

</div>

## Sobre

Guarda num lugar só o que eu repetiria a cada projeto novo ou computador formatado: modelos de site, de README e de instruções para agentes, configuração do VS Code e de programas, e a instalação do Windows pelo pendrive.

## Funcionalidades

- Modelos de site com Astro, Vite e HTML puro, prontos para o GitHub Pages.
- Modelo de README em português e inglês.
- Instruções para agentes de código e skills globais do Claude Code.
- Configurações e extensões do VS Code.
- Pós-instalação do Windows e arquivos do Ventoy.

## Instalação

Não há nada para instalar: clone o repositório e copie o que precisar.

```bash
git clone https://github.com/davi-furtado/templates.git
```

## Como usar

- **Agentes:** copie o conteúdo de `agentes/` para a raiz do projeto, ponha `.claude/` no `.gitignore` e rode `ligar-claude.ps1`.
- **Skills:** copie o conteúdo de `skills/` para `%USERPROFILE%\.claude\skills\`.
- **VS Code:** copie `vscode/settings.json` para `%APPDATA%\Code\User\settings.json` e instale as extensões com `Get-Content vscode\extensions.txt | ForEach-Object { code --install-extension $_ }`.
- **Site com Astro:** copie `web/astro/` para o novo projeto e siga o `README.md` dessa pasta.
- **Windows novo:** rode `pendrive/windows-installation/install.ps1` como administrador (veja o cabeçalho do arquivo).
- **README novo:** copie `readme/README.md` e `readme/en.md` para o projeto e siga o `LEIAME.md` dessa pasta.

## Desenvolvimento

### Estrutura

```text
agentes/                      instruções para agentes, copiadas para todo projeto novo
  AGENTS.md                   instruções do projeto
  CLAUDE.md                   só importa o AGENTS.md
  ligar-claude.ps1            liga .claude\skills a .agents\skills
skills/                       skills globais do Claude Code
  atualizar-pendrive          atualiza este repo e o pendrive
  criar-projeto               cria um projeto novo
readme/                       modelo de README, em português e inglês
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

## Histórico de versões

Ainda não há versões publicadas. Todas as mudanças estão no [histórico de commits](https://github.com/davi-furtado/templates/commits/main).

## Como contribuir

Encontrou um erro ou tem uma ideia? Abra uma [issue](https://github.com/davi-furtado/templates/issues). Para enviar uma mudança:

1. Faça um [fork](https://github.com/davi-furtado/templates/fork) do repositório.
2. Crie um branch: `git checkout -b minha-mudanca`.
3. Faça o commit: `git commit -m "Descreva a mudança"`.
4. Envie o branch: `git push origin minha-mudanca`.
5. Abra um pull request.

## Autores

- [Davi Reis Furtado](https://github.com/davi-furtado)

## Licença

Distribuído sob a licença MIT. Veja o arquivo [LICENSE](LICENSE).
