<div align="center">

# Templates

_Configuration files and project templates I use on every machine and project._

<img src="readme/icons/powershell.svg" width="48" height="48" alt="PowerShell" title="PowerShell" />
<img src="readme/icons/vscode.svg" width="48" height="48" alt="VS Code" title="VS Code" />
<img src="readme/icons/astro.svg" width="48" height="48" alt="Astro" title="Astro" />
<img src="readme/icons/tailwindcss.svg" width="48" height="48" alt="Tailwind CSS" title="Tailwind CSS" />

[![License MIT](readme/icons/license-mit.svg)](LICENSE)

[🇧🇷 Português](README.md) | 🇺🇸 English

</div>

## About

Keeps in one place what I would otherwise repeat for every new project or freshly formatted computer: website, README and agent instruction templates, VS Code and app settings, and the Windows setup that runs from a USB drive. The files themselves are in Portuguese.

## Features

- A command that asks for the stack and builds the project.
- Website templates with Astro, Vite and plain HTML, ready for GitHub Pages.
- Docker for websites and Python projects.
- CI for websites and Python projects, with `.gitignore` and `.editorconfig`.
- README template in Portuguese and English.
- Instructions for coding agents and global Claude Code skills.
- VS Code settings and extensions.
- Windows post-installation and Ventoy files.

## Installation

To create projects you only need [Node.js](https://nodejs.org) 22.12 or later and Git. For the rest, clone the repository and copy what you need.

```bash
git clone https://github.com/davi-furtado/templates.git
```

## Usage

### Creating a project

```bash
npx github:davi-furtado/templates
```

The script asks for the name, the stack and what to include (the questions are in Portuguese). It never writes to a folder that already has files.

| Stack | For | Extras |
| --- | --- | --- |
| `astro` | websites, landing pages and wikis | `--react`, `--copy-assets`, `--docker`, `--pages` |
| `vite` | React apps that are mostly interactive | `--ts`, `--copy-assets`, `--docker`, `--pages` |
| `html` | simple pages, without npm | `--copy-assets`, `--docker`, `--pages` |
| `python` | scripts, bots and APIs, with [uv](https://docs.astral.sh/uv/) | `--docker`, `--ci` |

`--copy-assets` copies Bootstrap from npm to the site and loads it with `<link>` and `<script>`. In Astro, it replaces Tailwind. To use another library, install it with npm and add its files to the `copy-assets` list.

CI comes on in Astro, in Vite and in HTML with `--copy-assets`. It runs lint, formatting, tests and build on GitHub Actions; turn it off with `--no-ci`.

Every project comes with `.editorconfig`, `.gitattributes` (LF line endings), `.gitignore`, READMEs in Portuguese and English, files for agents, the MIT license and Git started. No template loads files from other websites: fonts, icons and libraries stay in the project. In your project, load from outside only what changes often, so it does not need a new deploy each time. To create one without questions:

```bash
npx github:davi-furtado/templates my-site --stack astro --react --docker --descricao "O que o site faz" --descricao-en "What the site does"
```

See every option with `npx github:davi-furtado/templates --help`.

### Other files

- **Agents:** copy the contents of `agentes/` to the project root, add `.claude/` to `.gitignore` and run `ligar-claude.ps1`.
- **Skills:** copy the contents of `skills/` to `%USERPROFILE%\.claude\skills\`.
- **VS Code:** copy `vscode/settings.json` to `%APPDATA%\Code\User\settings.json` and install the extensions with `Get-Content vscode\extensions.txt | ForEach-Object { code --install-extension $_ }`.
- **Xournal++:** in `apps/xournalpp/settings.xml`, replace `SEU_USUARIO` with your Windows user name.
- **New Windows:** run `pendrive/windows-installation/install.ps1` as administrator (see the header of the file).
- **New README:** copy `readme/README.md` and `readme/en.md` to the project, with the icons from `readme/icons/`, and follow the `LEIAME.md` in that folder.

> [!WARNING]
> The files in `pendrive/windows-installation/` really change Windows. `install.ps1` installs programs and changes settings. `autounattend.xml` turns off User Account Control (UAC), skips the Windows 11 minimum requirements, removes apps and deletes the `Windows.old` folder. Read both before using them and test in a virtual machine.

> [!NOTE]
> These are my own settings. The skills use my folders (`D:\templates`, `D:\pendrive`, `E:\`) and my GitHub user: replace them with yours. Live Server and Astro listen on `0.0.0.0`, so the site can be opened on a phone; on a public network, use `127.0.0.1`.

## Development

### Structure

Generated with [PyleTree](https://github.com/davi-furtado/pyletree) (`pyletree -git -d -n -i "agentes/*" "apps/xournalpp/*" "cli/testes/*" "pendrive/*/*" "python/*" "readme/*" "skills/*/*" "web/*/*"`); the comments were added by hand:

```text
templates/
├── agentes/                   # instructions for agents, copied to every new project
├── apps/                      # app settings
│   └── xournalpp/             # palettes, toolbar and settings
├── cli/                       # script that creates the projects
│   ├── testes/                # create one project of each stack
│   ├── criar.js
│   ├── index.js
│   ├── leiame.js              # README of each project
│   └── stacks.js              # stacks and extras on offer
├── pendrive/                  # what goes on the USB drive (mirrors D:\pendrive)
│   ├── ventoy/                # ventoy.json
│   └── windows-installation/  # install.ps1 (post-install), autounattend.xml, Windhawk
├── python/                    # Docker, .gitignore, .editorconfig and CI for uv projects
├── readme/                    # README template, in Portuguese and English
│   └── icons/                 # technology icons and the links they came from
├── skills/                    # global Claude Code skills
│   ├── atualizar-pendrive/    # updates this repo and the USB drive
│   └── criar-projeto/         # creates a new project
├── vscode/                    # VS Code configuration
│   ├── .markdownlint.json     # markdownlint rules
│   ├── extensions.txt         # installed extensions (code --install-extension)
│   └── settings.json          # user settings (by section and by language)
├── web/                       # website templates
│   ├── astro/                 # Astro + Tailwind v4, ESLint, Docker and GitHub Pages deploy
│   ├── astro-bootstrap/       # Astro pages with --copy-assets
│   ├── astro-react/           # what --react adds
│   ├── ci/                    # CI for websites: lint, formatting, tests and build
│   ├── copy-assets/           # script that copies libraries from npm, for Astro and Vite
│   ├── html-copy-assets/      # what changes in HTML with --copy-assets
│   ├── html-estatico/         # plain HTML/CSS/JS, with Docker and GitHub Pages deploy
│   ├── vite/                  # Vite settings and router for the development server
│   └── vite-react/            # settings applied over the official Vite generator
├── .editorconfig              # formatting standard of this repository
├── .gitattributes
├── .gitignore
├── en.md
├── LICENSE
├── package-lock.json
├── package.json
└── README.md                  # this README in Portuguese
```

In the templates, `.gitignore` is called `_gitignore`, because npm does not pack files with the original name; the script renames it. After changing a template or the script, run the tests, which create one project of each stack:

```bash
npm install
npm test
```

## Release history

There are no published releases yet. Every change is in the [commit history](https://github.com/davi-furtado/templates/commits/main).

## Contributing

Found a bug or have an idea? Open an [issue](https://github.com/davi-furtado/templates/issues). To send a change:

1. [Fork](https://github.com/davi-furtado/templates/fork) the repository.
2. Create a branch: `git checkout -b my-change`.
3. Commit your change: `git commit -m "Describe the change"`.
4. Push the branch: `git push origin my-change`.
5. Open a pull request.

## Authors

- [Davi Reis Furtado](https://github.com/davi-furtado)

## License

Distributed under the MIT license. See the [LICENSE](LICENSE) file.
