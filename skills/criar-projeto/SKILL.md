---
name: criar-projeto
description: Use quando o usuário quiser criar, começar ou iniciar um projeto novo neste PC (app, site, API, bot, CLI, biblioteca, script que vai virar repositório), mesmo que ele já tenha dito a linguagem ou pareça ter pressa.
---

# Criar projeto

Discuta primeiro, crie depois. Nenhuma pasta, arquivo, instalação ou repositório antes de o usuário aprovar o resumo da etapa 1.

## 1. Discutir

Antes de recomendar, veja o que há em `D:\templates` (comece pelo `README.md`). Se houver template para a tecnologia, ele é a sua recomendação e o ponto de partida.

Converse sobre os itens abaixo, um assunto por mensagem. Em cada um, recomende uma opção, diga o motivo e a principal alternativa. Não pergunte de novo o que o usuário já respondeu.

1. **Objetivo:** o que o projeto faz, para quem, o que entra na primeira versão e o que fica de fora.
2. **Stack:** linguagem, framework, versão do runtime e gerenciador de pacotes.
3. **Libs:** cada dependência e para que serve. Confira na documentação atual se ainda é mantida.
4. **Dados e integrações:** banco, autenticação, APIs externas, segredos.
5. **Deploy:** onde roda (Vercel, Cloudflare, GitHub Pages, VPS, executável, nenhum), como publica, domínio, custo, variáveis de ambiente.
6. **Qualidade:** testes, lint, formatação, CI.
7. **Repositório:** nome, descrição, público ou privado, pasta (padrão `D:\<nome>`), licença (padrão MIT).

Termine com um resumo de todas as decisões e peça aprovação.

## 2. Criar os arquivos

Se `D:\<nome>` já existir com conteúdo, pare e pergunte.

### Esqueleto

1. **Há template em `D:\templates`** (ex.: `web/astro`, `web/html-estatico`, `web/vite`): copie os arquivos, inclusive os ocultos, sem `node_modules`, `dist` nem caches, e siga o `README.md` do template, se houver. Arquivo de workflow solto vai para `.github/workflows/`. Atualize versões antigas de dependências e actions. Não altere o `D:\templates`.
2. **Python** (com ou sem template): sempre `uv` e `pyproject.toml`, nunca `pip` nem `requirements.txt`.
   ```powershell
   uv init D:\<nome> --vcs none
   uv add --directory D:\<nome> <lib>
   uv add --directory D:\<nome> --dev pytest ruff
   uv run --directory D:\<nome> <nome>
   ```
   Versione o `uv.lock` e o `.python-version`. Para escolher outra versão do Python, use `--python`.
3. **Demais casos:** use a ferramenta oficial da stack, quando houver.

### Arquivos obrigatórios

Valem sobre o que vier do template ou do gerador (incluindo `end_of_line` e licença).

**Agentes:** copie `D:\templates\agentes\` (`AGENTS.md`, `CLAUDE.md`, `ligar-claude.ps1`) para a raiz. Preencha o `AGENTS.md`; o `CLAUDE.md` fica só com `@AGENTS.md`. Rode `.\ligar-claude.ps1`, que liga `.claude\skills` a `.agents\skills` por junção, e ponha `.claude/` no `.gitignore`. Skills do projeto vão em `.agents\skills`.

**README.md:** nome, descrição, stack, requisitos, como instalar, rodar, testar e fazer deploy, licença. Só comandos que você executou e funcionaram; os não testados, marque como não testados.

**.editorconfig:**

```ini
root = true

[*]
charset = utf-8
indent_style = space
indent_size = 2
insert_final_newline = true
trim_trailing_whitespace = true
end_of_line = crlf

[*.{py,sql,c,h,cpp,cc,hpp,rs,rb,java,kt,cs,php,swift}]
indent_size = 4

# Só se a linguagem existir no projeto: Go e Makefile exigem tab
[{*.go,Makefile}]
indent_style = tab
indent_size = 4
```

Linguagem fora da lista que por convenção usa 4 espaços entra no grupo de 4. Ajuste o formatador (Prettier, Ruff etc.) para não contradizer este arquivo.

**.gitignore:** conforme a stack escolhida (dependências, build, caches, cobertura, logs), sempre com `.env` e `.env.*` e, se houver exemplo, `!.env.example`.

**LICENSE:** texto MIT completo, com `Copyright (c) <ano atual> Davi Reis Furtado`.

## 3. Publicar no GitHub

Confira `git status` antes do primeiro commit: nada de `.env`, chaves ou dependências.

Use o `gh` só para criar o repositório. O `gh` deste PC está em protocolo HTTPS, então adicione a `origin` por SSH manualmente:

```powershell
git init -b main
git add -A
git commit -m "chore: estrutura inicial do projeto"
gh repo create davi-furtado/<nome> --private --description "<descrição>"   # ou --public, como aprovado
git remote add origin git@github.com:davi-furtado/<nome>.git
git push -u origin main
```

Se o gerador já tiver feito `git init` ou commit, aproveite. Se ele tiver criado uma `origin`, mostre ao usuário antes de trocar. Não crie o remote `https`.

## 4. Conferir

- `git remote -v` mostra só a `origin`, por SSH.
- `git status -sb` mostra `main...origin/main`, sem pendências.
- O projeto instala e roda.

Informe a pasta, o link do repositório e o que ficou pendente (deploy, segredos, domínio). Fazer o deploy em si exige pedido do usuário.
