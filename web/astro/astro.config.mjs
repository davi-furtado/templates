// @ts-check
import { defineConfig } from 'astro/config'
import tailwindcss from '@tailwindcss/vite'
import roteador404 from './integracoes/roteador-404.mjs'

/* TROQUE estes dois valores: usuário e nome do repositório no GitHub. */
const USUARIO = 'seu-usuario'
const REPO = 'nome-do-repositorio'

/* O GitHub Pages serve o site em /nome-do-repositorio/. Localmente (astro dev) ele roda na raiz;
   build e preview usam o mesmo prefixo do Pages. Com domínio próprio, use base: '/' e troque o site. */
const emBuild = !process.argv.includes('dev')

export default defineConfig({
  site: `https://${USUARIO}.github.io`,
  base: emBuild ? `/${REPO}` : '/',
  /* host: true = 0.0.0.0, para abrir o site no celular pelo IP do PC (dev e preview) */
  server: { port: 4321, host: true },
  /* pagina.html em vez de pagina/index.html: o GitHub Pages entrega /pagina a partir de pagina.html */
  build: { format: 'preserve' },
  integrations: [roteador404()],
  vite: { plugins: [tailwindcss()] }
})
