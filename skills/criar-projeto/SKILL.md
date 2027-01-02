---
name: criar-projeto
description: Use quando o usuário quiser criar, começar ou iniciar um projeto novo neste PC (app, site, API, bot, CLI, biblioteca, script que vai virar repositório), mesmo que ele já tenha dito a linguagem ou pareça ter pressa.
---

# Criar projeto

Discuta primeiro, crie depois. Nenhuma pasta, arquivo, instalação ou repositório antes de o usuário aprovar o resumo da etapa 1.

## 1. Discutir

Antes de recomendar, veja as [stacks padrão](#stacks-padrão). As que têm script são a sua recomendação quando servem ao projeto.

### Como perguntar

- **Uma pergunta por vez**, sempre com respostas sugeridas. Use a ferramenta `AskUserQuestion`, se houver: de 2 a 4 opções, a recomendada primeiro, marcada como "(Recomendada)", com o motivo na descrição. O usuário sempre pode responder outra coisa. Havendo mais de 4 possibilidades, cite as demais no texto da pergunta.
- Sem a ferramenta, liste as opções numeradas na mensagem e espere a resposta.
- As sugestões saem das respostas anteriores: depois de saber o que será feito, não ofereça opção que não serve ao projeto.
- Não pergunte de novo o que o usuário já respondeu; pule o que não se aplica.

### Fluxo

1. **O que você vai desenvolver?** Sugira tipos: site ou landing page; aplicação web; API, bot ou CLI; app de celular ou desktop. Depois, pergunte o que ele faz, para quem, e o que entra na primeira versão, sugerindo um escopo com base no que foi dito.
2. **Estrutura:** repositório único (uma parte só), monorepo (front e back juntos) ou 2 repositórios (front e back separados, com deploys ou históricos independentes).
3. **Stack**, a partir das [stacks padrão](#stacks-padrão):
   - repositório único: a stack e a linguagem (JS ou TS);
   - monorepo ou 2 repositórios: primeiro o **front** (stack e linguagem), depois o **back** (linguagem, framework e, em Python, `uv` ou `pip`). Se o back não for Python, sugira a opção que combina com o front.
4. **Estilos**, se houver interface: veja [Estilos](#estilos).
5. **Libs:** cada dependência e para que serve, por parte. Confira na documentação atual se ainda é mantida. Prefira as que dá para [servir do próprio projeto](#arquivos-servidos-pelo-projeto).
6. **Dados e integrações:** banco, autenticação, APIs externas, segredos.
7. **Deploy:** onde roda cada parte (Vercel, Cloudflare, GitHub Pages, VPS, executável, nenhum), como publica, domínio, custo, variáveis de ambiente.
8. **Qualidade:** testes, lint, formatação, CI.
9. **Repositório:** nome (em 2 repositórios, `<nome>-web` e `<nome>-api`), descrição, público ou privado, licença (padrão MIT). Pergunte também **em que pasta do PC** criar o projeto: não há pasta padrão, não suponha uma. Abaixo, `<pasta>` é a resposta.

Termine com um resumo de todas as decisões e peça aprovação.

## Stacks padrão

`<dir>` é a pasta do projeto (`<pasta>\<nome>`) ou, em monorepo, a subpasta da parte. Rode os comandos de dentro da pasta-pai de `<dir>`.

| Stack | Como criar |
|---|---|
| Python com uv (padrão para Python) | script com `--stack python`, depois `uv add --directory <dir> <lib>`. Outra versão: `uv python pin <versão>` e o `requires-python` do `pyproject.toml` |
| Python só com pip | `python -m venv <dir>\.venv`, depois `<dir>\.venv\Scripts\python -m pip install <lib> pytest ruff`. Dependências com versão fixa em `requirements.txt` (execução) e `requirements-dev.txt` (começa com `-r requirements.txt`). Sem `uv` |
| HTML, CSS, JS estático | script com `--stack html` (sem npm; Bootstrap com `--copy-assets`) |
| Astro | script com `--stack astro` (mais `--react` se houver componentes interativos) |
| Vite com React | script com `--stack vite` (TypeScript: `--ts`). Prefira Astro para sites; use Vite quando quase tudo for interativo |
| Next | `npx create-next-app@latest <dir> --ts --eslint --app --src-dir --use-npm --disable-git --yes` (JS: `--js`; com Tailwind: `--tailwind`, sem: `--no-tailwind`) |
| React Native | Expo: `npx create-expo-app@latest <dir>` (TS; JS: `--template blank`) |
| Electron | Electron Forge: `npx create-electron-app@latest <dir> --template=vite --typescript --skip-git` (JS: sem `--typescript`) |

**Script** é o gerador do repositório `templates`. Sem `--stack` ele faz perguntas; aqui, passe tudo o que foi decidido na etapa 1:

```powershell
npx --yes github:davi-furtado/templates <dir> --stack <astro|vite|html|python> --descricao "<frase>" --descricao-en "<frase em inglês>"
```

- Extras desligados por padrão: `--copy-assets` (sites; copia o Bootstrap do npm e, no Astro, tira o Tailwind), `--docker`, `--pages` (sites), `--react` (Astro), `--ts` (Vite), `--ci` (Python).
- Ligado por padrão no Astro, no Vite e no HTML com `--copy-assets`: CI com lint, formatação, testes e build. Desligue com `--no-ci`.
- Ligados por padrão: READMEs, arquivos para agentes, licença MIT, `git init` e instalação. Desligue com `--no-readme`, `--no-agentes`, `--no-licenca`, `--no-git` e `--no-instalar`.
- `--help` mostra todas as opções. Ele nunca escreve em pasta que já tem arquivos.

Comando que falhar por opção desconhecida: veja o `--help` da ferramenta, não chute.

Os geradores costumam trazer `AGENTS.md` próprio (Astro, Next, Expo): mantenha o conteúdo e junte o do modelo de agentes, sem sobrescrever. O Expo também cria `.git` e `.claude\`: use o `.git` dele com `git branch -M main` (em monorepo, apague esse `.git` recém-criado).

### Estilos

Podem ser combinados; instale só os aprovados. Siga o guia oficial de instalação para a stack.

| Estilo | Onde serve | Instalação |
|---|---|---|
| Tailwind CSS | todas as web e Electron | Vite: `npm install tailwindcss @tailwindcss/vite`, plugin no `vite.config` e `@import "tailwindcss";` no CSS. Astro: `npx astro add tailwind`. HTML estático: `@tailwindcss/cli`. React Native: NativeWind, conferindo a versão do Tailwind que ele aceita |
| shadcn ui | React (Vite, Next, Astro com React) | exige Tailwind e o alias `@/`: `npx shadcn@latest init` |
| MUI | React (Vite, Next, Astro com React, Electron com React) | `npm install @mui/material @emotion/react @emotion/styled` |
| Bootstrap | todas as web e Electron | Astro, Vite e HTML: `--copy-assets` no script. Nas outras: `npm install bootstrap` (em React, também `react-bootstrap`) |

MUI e shadcn não servem para HTML estático nem React Native; avise e ofereça alternativa. No Electron, adicione o React antes se o estilo exigir. Ao juntar Bootstrap e Tailwind (ou MUI e Tailwind), avise do conflito de reset e de classes e diga qual manda em quê.

### Arquivos servidos pelo projeto

O usuário gosta de servir os arquivos ele mesmo, sempre que possível. Siga isso sem perguntar:

- **O que vale:** fontes, ícones, imagens, CSS, JavaScript, modelos 3D e as imagens dos READMEs ficam no projeto. Nada de CDN, Google Fonts nem link direto para imagem de outro site.
- **Como trazer:** pelo npm, quando houver pacote (fontes: `@fontsource/<fonte>`; em HTML estático, `--copy-assets`). Sem pacote, baixe o arquivo para a pasta de assets.
- **Licença:** confira se ela permite redistribuir, guarde o texto dela quando exigir e anote o link de origem.
- **O que muda com frequência pode vir de fora:** conteúdo e dados que se atualizam sozinhos (selo com a versão atual, estatísticas, notícias, cotações, dados de uma API), para não precisar de um deploy a cada mudança. Biblioteca, fonte e ícone não entram aqui: ficam no projeto, com versão fixa. Trate a falha: se o serviço de fora cair, a página continua funcionando.
- **Outras exceções:** o que só funciona no serviço de origem (vídeo incorporado, mapa, pagamento) ou cuja licença não permite copiar. Nesses casos, diga ao usuário o que ficou de fora e por quê.

### 2 repositórios

`<pasta>\<nome>-web` e `<pasta>\<nome>-api`, cada um um projeto completo: repita as etapas 2 a 4 em cada um. No `README.md` e no `AGENTS.md` de cada um, ligue ao outro e diga como rodar os dois juntos (URL da API em variável de ambiente, com `.env.example`, e CORS no back).

### Monorepo

Combina stacks, por exemplo Vite com React + Python com uv, ou Astro + Python com pip:

- `apps\web` e `apps\api` (mais partes, mais pastas em `apps\`), cada uma criada pela sua linha da tabela, com as próprias dependências. No script, use `--no-readme --no-agentes --no-licenca --no-git` nas partes.
- Um só repositório, com `README.md`, `.editorconfig`, `.gitignore`, `LICENSE` e arquivos de agentes na raiz; o `.git` e os arquivos duplicados que o gerador criar nas subpastas saem.
- No `README.md`, como rodar cada parte e as duas juntas. Em desenvolvimento, ligue o front à API pelo proxy do servidor de desenvolvimento.
- CI e deploy por parte (`working-directory`). GitHub Pages não roda a API Python: escolha onde ela vai.

## 2. Criar os arquivos

Se `<pasta>\<nome>` já existir com conteúdo, pare e pergunte.

### Esqueleto

1. **A stack tem script** (Astro, Vite com React, HTML estático, Python com uv): use-o. Ele já cria `README.md`, `en.md`, `.editorconfig`, `.gitignore`, `LICENSE`, os arquivos para agentes, o Docker e os workflows. Não refaça esses arquivos à mão: só complete o que falta (abaixo). Se o script falhar, mostre o erro em vez de imitá-lo.
2. **Sem script:** use a linha da stack em [Stacks padrão](#stacks-padrão) e crie os arquivos obrigatórios. Python é com `uv`; `pip` só se o usuário escolher.
3. **Fora da lista:** use a ferramenta oficial da stack, quando houver.

### Arquivos obrigatórios

Com o script, eles já existem: complete a seção "Funcionalidades" dos READMEs e o `AGENTS.md`, e mantenha o `.editorconfig` dele. Nas outras stacks, crie todos; valem sobre o que vier do gerador. Os modelos vêm do repositório `templates`: pergunte ao usuário em que pasta está a cópia dele (abaixo, `<templates>`); se não houver, clone `https://github.com/davi-furtado/templates` numa pasta temporária. O `.editorconfig` é obrigatório em qualquer projeto.

**Agentes:** copie `<templates>\agentes\` (`AGENTS.md`, `CLAUDE.md`, `ligar-claude.ps1`) para a raiz. Preencha o `AGENTS.md`; o `CLAUDE.md` fica só com `@AGENTS.md`. Rode `.\ligar-claude.ps1`, que liga `.claude\skills` a `.agents\skills` por junção, e ponha `.claude/` no `.gitignore`. Skills do projeto vão em `.agents\skills`.

**README.md e en.md:** copie `<templates>\readme\` e siga o `LEIAME.md` dessa pasta (seções, badges e versão em inglês). Só comandos que você executou e funcionaram; os não testados, marque como não testados.

**.gitattributes:** uma linha, `* text=auto eol=lf`, para o git baixar tudo em LF em qualquer computador.

**.editorconfig:**

```ini
root = true

[*]
charset = utf-8
indent_style = space
indent_size = 2
insert_final_newline = true
trim_trailing_whitespace = true
end_of_line = lf

[*.{py,sql,c,h,cpp,cc,hpp,rs,rb,java,kt,cs,php,swift}]
indent_size = 4

# Só se a linguagem existir no projeto: Go e Makefile exigem tab
[{*.go,Makefile}]
indent_style = tab
indent_size = 4
```

Linguagem fora da lista que por convenção usa 4 espaços entra no grupo de 4. Ajuste o formatador (Prettier, Ruff etc.) para não contradizer este arquivo.

**Docker:** se o projeto roda em contêiner, use o `Dockerfile` e o `.dockerignore` do template da stack mais parecida (`web/astro`, `web/html-estatico` ou `python`). Construa e rode a imagem antes de citá-la no README. Segredo nunca entra na imagem.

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
- As páginas não carregam arquivo de outro site, fora o que muda com frequência e as outras exceções: confira na aba Rede do navegador ou procurando `https://` em `src`, `href`, `url()` e `@import`.

Informe a pasta, o link do repositório e o que ficou pendente (deploy, segredos, domínio). Fazer o deploy em si exige pedido do usuário.
