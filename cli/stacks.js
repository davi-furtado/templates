/* O que cada stack oferece. É a única lista de stacks do projeto. */
export const STACKS = {
  astro: {
    nome: 'Astro',
    dica: 'sites, landing pages e wikis; aceita componentes React',
    extras: ['react', 'copy-assets', 'docker', 'pages', 'ci']
  },
  vite: {
    nome: 'Vite com React',
    dica: 'aplicativos quase todos interativos',
    extras: ['ts', 'copy-assets', 'docker', 'pages', 'ci']
  },
  html: {
    nome: 'HTML, CSS e JS puros',
    dica: 'páginas simples, sem npm; com copy-assets, usam Bootstrap',
    extras: ['copy-assets', 'docker', 'pages', 'ci']
  },
  python: {
    nome: 'Python com uv',
    dica: 'scripts, bots e APIs',
    extras: ['docker', 'ci']
  }
}

export const EXTRAS = {
  react: { nome: 'React', dica: 'componentes interativos dentro do Astro' },
  ts: { nome: 'TypeScript', dica: 'em vez de JavaScript' },
  'copy-assets': {
    nome: 'Copy assets',
    dica: 'copia o Bootstrap do npm para o site; dá para acrescentar outras'
  },
  docker: { nome: 'Docker', dica: 'Dockerfile e .dockerignore' },
  pages: { nome: 'GitHub Pages', dica: 'publica a cada push na main' },
  ci: { nome: 'CI', dica: 'confere o código a cada push e pull request' }
}

/* Vão em qualquer stack e já vêm ligados. */
export const COMUNS = {
  readme: { nome: 'READMEs', dica: 'em português e inglês' },
  agentes: { nome: 'Arquivos para agentes', dica: 'AGENTS.md e CLAUDE.md' },
  licenca: { nome: 'Licença MIT' },
  git: { nome: 'Iniciar o Git', dica: 'git init, sem commit' },
  instalar: { nome: 'Instalar as dependências' }
}

/*
  O CI já vem ligado no Astro e no Vite. No HTML ele depende do copy-assets,
  porque sem npm não há o que instalar nem conferir.
*/
export const ciPorPadrao = (stack, opcoes) =>
  stack === 'astro' ||
  stack === 'vite' ||
  (stack === 'html' && Boolean(opcoes['copy-assets']))
