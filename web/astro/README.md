# Template: site com Astro

Site estático com [Astro](https://astro.build) e [Tailwind CSS](https://tailwindcss.com) v4, publicado pelo GitHub Pages.

## Começando

O jeito mais fácil é `npx github:davi-furtado/templates`, que faz os passos abaixo por você. À mão:

Precisa do [Node.js](https://nodejs.org) 22.23 ou mais novo (o deploy usa o 26).

1. Copie esta pasta para o novo projeto e troque o nome de `_gitignore` para `.gitignore`.
2. Em `astro.config.mjs`, troque `USUARIO` e `REPO` pelo seu usuário e pelo nome do repositório no GitHub. Troque o `REPO` também em `Dockerfile` e `nginx.conf`.
3. Em `package.json`, troque `name` e `description`.
4. Em `src/pages/index.astro`, `public/site.webmanifest`, `public/robots.txt` e `public/favicon.svg`, troque nome, descrição e ícone.
5. Instale e rode:

```bash
npm install
npm run dev
```

Abra http://localhost. O servidor usa a porta 80; se ela estiver ocupada ou bloqueada, rode `npm run dev -- --port 4321`. O servidor escuta em `0.0.0.0`, então dá para abrir pelo celular na mesma rede com `http://IP-DO-PC/`.

| Comando | O que faz |
| --- | --- |
| `npm run dev` | servidor local com recarga automática (404 e URLs limpas como no GitHub Pages) |
| `npm run build` | gera o site pronto em `dist/` |
| `npm run preview` | serve o `dist/` com o mesmo prefixo do GitHub Pages |
| `npm run lint` | procura erros no código com o ESLint |
| `npm run format` | formata o código com o Prettier |
| `npm run format:check` | só confere a formatação |

## Estrutura

```text
astro.config.mjs        configuração (site, base do GitHub Pages, Tailwind, roteador 404)
Dockerfile, nginx.conf  imagem que serve o site pronto, na porta 8080
eslint.config.mjs       regras do ESLint
integracoes/            roteador-404.mjs: imita o GitHub Pages no astro dev
public/                 arquivos servidos como estão (favicon, robots.txt, manifest)
src/layouts/Base.astro  <head> (SEO, ícones, CSS) e <body> comuns a todas as páginas
src/pages/              cada arquivo .astro vira uma página (404.astro vira a página de erro)
src/styles/site.css     entrada do Tailwind e cores/fontes do projeto (@theme)
.github/workflows/      deploy automático no GitHub Pages a cada push na main
```

## Docker

Depois do primeiro `npm install` (que cria o `package-lock.json`):

```bash
docker build -t meu-site .
docker run --rm -p 80:8080 meu-site
```

Abra `http://localhost/REPO/`.

## Bibliotecas servidas como arquivo

Para usar uma biblioteca com `<link>` e `<script>`, como o Bootstrap, em vez de importá-la no Astro, crie o projeto com `--copy-assets`. À mão, copie `web/copy-assets/ferramentas/`, ajuste a lista do `copy-assets.mjs`, instale a biblioteca com o `npm`, ponha `public/assets/vendor/` no `.gitignore` e no `.dockerignore` e acrescente aos `scripts` do `package.json` `"predev"` e `"prebuild"` com `node ferramentas/copy-assets.mjs`.

## Publicar

No repositório, em **Settings → Pages**, escolha **GitHub Actions** como fonte. A cada push na `main`, o workflow `deploy-pages.yml` roda `npm ci`, `npm run build` e publica o `dist/`. Em pull requests ele só gera o site, para conferir se o build passa.

## Domínio próprio

Em `astro.config.mjs`, troque o `site` pelo domínio e deixe `base: '/'`. No Docker, tire o `/REPO` do `Dockerfile` e do `nginx.conf` (e o `location = /`). Crie `public/CNAME` com o domínio.

## Convenções

- Fim de linha, indentação e codificação ficam no `.editorconfig`; o estilo do código, no `.prettierrc.json` (sem ponto e vírgula, aspas simples, sem vírgula final).
- Cores e fontes do projeto ficam em `@theme` no `src/styles/site.css` e viram classes do Tailwind (`bg-marca`, `text-tinta`).
- Links e arquivos usam `import.meta.env.BASE_URL` para funcionar com o prefixo `/nome-do-repositorio/` do GitHub Pages.
