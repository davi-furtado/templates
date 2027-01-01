<div align="center">

# Templates

_Arquivos de configuração e modelos de projeto que uso em todas as máquinas e projetos._

<img src="readme/icons/powershell.svg" width="48" height="48" alt="PowerShell" title="PowerShell" />
<img src="readme/icons/vscode.svg" width="48" height="48" alt="VS Code" title="VS Code" />
<img src="readme/icons/astro.svg" width="48" height="48" alt="Astro" title="Astro" />
<img src="readme/icons/tailwindcss.svg" width="48" height="48" alt="Tailwind CSS" title="Tailwind CSS" />

[![Licença MIT](readme/icons/licenca-mit.svg)](LICENSE)

🇧🇷 Português | [🇺🇸 English](en.md)

</div>

## Sobre

Guarda num lugar só o que eu repetiria a cada projeto novo ou computador formatado: modelos de site, de README e de instruções para agentes, configuração do VS Code e de programas, e a instalação do Windows pelo pendrive.

## Funcionalidades

- Um comando que pergunta a stack e monta o projeto.
- Modelos de site com Astro, Vite e HTML puro, prontos para o GitHub Pages.
- Docker para sites e projetos Python.
- CI para sites e projetos Python, com `.gitignore` e `.editorconfig`.
- Modelo de README em português e inglês.
- Instruções para agentes de código e skills globais do Claude Code.
- Configurações e extensões do VS Code.
- Pós-instalação do Windows e arquivos do Ventoy.

## Instalação

Para criar projetos, basta ter o [Node.js](https://nodejs.org) 22.12 ou mais novo e o Git. Para o resto, clone o repositório e copie o que precisar.

```bash
git clone https://github.com/davi-furtado/templates.git
```

## Como usar

### Criar um projeto

```bash
npx github:davi-furtado/templates
```

O script pergunta o nome, a stack e o que incluir. Ele nunca escreve em uma pasta que já tem arquivos.

| Stack | Para quê | Extras |
| --- | --- | --- |
| `astro` | sites, landing pages e wikis | `--react`, `--copy-assets`, `--docker`, `--pages` |
| `vite` | aplicativos em React, quase todos interativos | `--ts`, `--copy-assets`, `--docker`, `--pages` |
| `html` | páginas simples, sem npm | `--copy-assets`, `--docker`, `--pages` |
| `python` | scripts, bots e APIs, com [uv](https://docs.astral.sh/uv/) | `--docker`, `--ci` |

O `--copy-assets` copia o Bootstrap do npm para o site e o carrega com `<link>` e `<script>`. No Astro, ele entra no lugar do Tailwind. Para usar outra biblioteca, instale-a com o npm e acrescente os arquivos à lista do `copy-assets`.

O CI já vem ligado no Astro, no Vite e no HTML com `--copy-assets`. Ele roda lint, formatação, testes e build no GitHub Actions; desligue com `--no-ci`.

Todo projeto já vem com `.editorconfig`, `.gitattributes` (fim de linha LF), `.gitignore`, READMEs em português e inglês, arquivos para agentes, licença MIT e Git iniciado. Nenhum modelo carrega arquivos de outros sites: fontes, ícones e bibliotecas ficam no próprio projeto. No seu projeto, traga de fora só o que muda com frequência, para não exigir um deploy a cada mudança. Para criar sem perguntas:

```bash
npx github:davi-furtado/templates meu-site --stack astro --react --docker --descricao "O que o site faz"
```

Veja todas as opções com `npx github:davi-furtado/templates --help`.

### Outros arquivos

- **Agentes:** copie o conteúdo de `agentes/` para a raiz do projeto, ponha `.claude/` no `.gitignore` e rode `ligar-claude.ps1`.
- **Skills:** copie o conteúdo de `skills/` para `%USERPROFILE%\.claude\skills\`.
- **VS Code:** copie `vscode/settings.json` para `%APPDATA%\Code\User\settings.json` e instale as extensões com `Get-Content vscode\extensions.txt | ForEach-Object { code --install-extension $_ }`.
- **Xournal++:** em `apps/xournalpp/settings.xml`, troque `SEU_USUARIO` pelo seu usuário do Windows.
- **Windows novo:** rode `pendrive/windows-installation/install.ps1` como administrador (veja o cabeçalho do arquivo).
- **README novo:** copie `readme/README.md` e `readme/en.md` para o projeto, com os ícones de `readme/icons/`, e siga o `LEIAME.md` dessa pasta.

> [!WARNING]
> Os arquivos de `pendrive/windows-installation/` mudam o Windows de verdade. O `install.ps1` instala programas e altera configurações. O `autounattend.xml` desliga o Controle de Conta de Usuário (UAC), ignora os requisitos mínimos do Windows 11, remove aplicativos e apaga a pasta `Windows.old`. Leia os dois antes de usar e teste em uma máquina virtual.

> [!NOTE]
> São as minhas configurações. As skills usam as minhas pastas (`D:\templates`, `D:\pendrive`, `E:\`) e o meu usuário do GitHub: troque pelos seus. O Live Server e o Astro escutam em `0.0.0.0`, para abrir o site no celular; em rede pública, troque por `127.0.0.1`.

## Desenvolvimento

### Estrutura

Gerada com o [PyleTree](https://github.com/davi-furtado/pyletree) (`pyletree -git -d -n -i "agentes/*" "apps/xournalpp/*" "cli/testes/*" "pendrive/*/*" "python/*" "readme/*" "skills/*/*" "web/*/*"`); os comentários foram acrescentados à mão:

```text
templates/
├── agentes/                   # instruções para agentes, copiadas para todo projeto novo
├── apps/                      # configuração de programas
│   └── xournalpp/             # paletas, barra de ferramentas e configurações
├── cli/                       # script que cria os projetos
│   ├── testes/                # criam um projeto de cada stack
│   ├── criar.js
│   ├── index.js
│   ├── leiame.js              # README de cada projeto
│   └── stacks.js              # stacks e extras oferecidos
├── pendrive/                  # o que fica no pendrive (espelha D:\pendrive)
│   ├── ventoy/                # ventoy.json
│   └── windows-installation/  # install.ps1 (pós-instalação), autounattend.xml, Windhawk
├── python/                    # Docker, .gitignore, .editorconfig e CI de projetos com uv
├── readme/                    # modelo de README, em português e inglês
│   └── icons/                 # ícones das tecnologias e os links de onde vieram
├── skills/                    # skills globais do Claude Code
│   ├── atualizar-pendrive/    # atualiza este repo e o pendrive
│   └── criar-projeto/         # cria um projeto novo
├── vscode/                    # configuração do VS Code
│   ├── .markdownlint.json     # regras do markdownlint
│   ├── extensions.txt         # extensões instaladas (code --install-extension)
│   └── settings.json          # configurações do usuário (por seção e por linguagem)
├── web/                       # modelos de sites
│   ├── astro/                 # Astro + Tailwind v4, ESLint, Docker e deploy no GitHub Pages
│   ├── astro-bootstrap/       # páginas do Astro com --copy-assets
│   ├── astro-react/           # o que entra a mais com --react
│   ├── ci/                    # CI dos sites: lint, formatação, testes e build
│   ├── copy-assets/           # script que copia bibliotecas do npm, para Astro e Vite
│   ├── html-copy-assets/      # o que muda no HTML com --copy-assets
│   ├── html-estatico/         # HTML/CSS/JS puro, com Docker e deploy no GitHub Pages
│   ├── vite/                  # configuração do Vite e roteador para o servidor de desenvolvimento
│   └── vite-react/            # configuração aplicada sobre o gerador oficial do Vite
├── .editorconfig              # padrão de formatação deste repositório
├── .gitattributes
├── .gitignore
├── en.md                      # este README em inglês
├── LICENSE
├── package-lock.json
├── package.json
└── README.md
```

Nos modelos, o `.gitignore` se chama `_gitignore`, porque o npm não empacota arquivos com o nome original; o script renomeia. Ao mudar um modelo ou o script, rode os testes, que criam um projeto de cada stack:

```bash
npm install
npm test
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
