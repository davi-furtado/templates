<div align="center">

# Templates

_Configuration files and project templates I use on every machine and project._

![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge)
![VS Code](https://img.shields.io/badge/VS_Code-007ACC?style=for-the-badge)
![Astro](https://img.shields.io/badge/Astro-BC52EE?style=for-the-badge&logo=astro&logoColor=white)
![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white)
[![License MIT](https://img.shields.io/badge/license-MIT-green?style=for-the-badge)](LICENSE)

🇺🇸 English | [🇧🇷 Português](README.md)

</div>

## About

Keeps in one place what I would otherwise repeat for every new project or freshly formatted computer: website, README and agent instruction templates, VS Code and app settings, and the Windows setup that runs from a USB drive. The files themselves are in Portuguese.

## Features

- Website templates with Astro, Vite and plain HTML, ready for GitHub Pages.
- Docker for websites, Python, and PHP with MySQL.
- `.gitignore`, `.editorconfig` and CI for Python projects.
- README template in Portuguese and English.
- Instructions for coding agents and global Claude Code skills.
- VS Code settings and extensions.
- Windows post-installation and Ventoy files.

## Installation

There is nothing to install: clone the repository and copy what you need.

```bash
git clone https://github.com/davi-furtado/templates.git
```

## Usage

- **Agents:** copy the contents of `agentes/` to the project root, add `.claude/` to `.gitignore` and run `ligar-claude.ps1`.
- **Skills:** copy the contents of `skills/` to `%USERPROFILE%\.claude\skills\`.
- **VS Code:** copy `vscode/settings.json` to `%APPDATA%\Code\User\settings.json` and install the extensions with `Get-Content vscode\extensions.txt | ForEach-Object { code --install-extension $_ }`.
- **Astro website:** copy `web/astro/` to the new project and follow the `README.md` in that folder.
- **Plain HTML website:** copy `web/html-estatico/`, list the libraries in `copy-assets.js` and move `deploy-pages.yml` to `.github/workflows/`. The `Dockerfile` expects the `css/` and `js/` folders.
- **Python project:** copy `python/` to a project created with `uv init` and move `ci.yml` to `.github/workflows/`. The `Dockerfile` runs `main.py`; for an API, change the `CMD`.
- **PHP website with MySQL:** copy `php/`, replace `projeto` with the database name and put the tables in `banco/banco.sql`. The passwords in `compose.yaml` are only for testing on your computer.
- **Xournal++:** in `apps/xournalpp/settings.xml`, replace `SEU_USUARIO` with your Windows user name.
- **New Windows:** run `pendrive/windows-installation/install.ps1` as administrator (see the header of the file).
- **New README:** copy `readme/README.md` and `readme/en.md` to the project and follow the `LEIAME.md` in that folder.

> [!WARNING]
> The files in `pendrive/windows-installation/` really change Windows. `install.ps1` installs programs and changes settings. `autounattend.xml` turns off User Account Control (UAC), skips the Windows 11 minimum requirements, removes apps and deletes the `Windows.old` folder. Read both before using them and test in a virtual machine.

> [!NOTE]
> These are my own settings. The skills use my folders (`D:\templates`, `D:\pendrive`, `E:\`) and my GitHub user: replace them with yours. Live Server and Astro listen on `0.0.0.0`, so the site can be opened on a phone; on a public network, use `127.0.0.1`.

## Development

### Structure

```text
agentes/      instructions for agents, copied to every new project
skills/       global Claude Code skills
readme/       README template, in Portuguese and English
vscode/       VS Code settings, extensions and markdownlint rules
python/       Docker, .gitignore, .editorconfig and CI for uv projects
php/          Docker with Apache and MySQL, and the PDO connection
web/          website templates: astro, html-estatico and vite
pendrive/     what goes on the USB drive: Windows installation and Ventoy
apps/         app settings: Xournal++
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
