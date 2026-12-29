/* O que cada stack oferece. É a única lista de stacks do projeto. */
export const STACKS = {
  astro: {
    nome: 'Astro',
    dica: 'sites, landing pages e wikis; aceita componentes React',
    extras: ['react', 'docker', 'pages']
  },
  vite: {
    nome: 'Vite com React',
    dica: 'aplicativos quase todos interativos',
    extras: ['ts', 'docker', 'pages']
  },
  html: {
    nome: 'HTML, CSS e JS puros',
    dica: 'páginas simples, com Bootstrap',
    extras: ['docker', 'pages']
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
  docker: { nome: 'Docker', dica: 'Dockerfile e .dockerignore' },
  pages: { nome: 'GitHub Pages', dica: 'publica a cada push na main' },
  ci: { nome: 'CI', dica: 'lint e testes no GitHub Actions' }
}

/* Vão em qualquer stack e já vêm ligados. */
export const COMUNS = {
  readme: { nome: 'READMEs', dica: 'em português e inglês' },
  agentes: { nome: 'Arquivos para agentes', dica: 'AGENTS.md e CLAUDE.md' },
  licenca: { nome: 'Licença MIT' },
  git: { nome: 'Iniciar o Git', dica: 'git init, sem commit' },
  instalar: { nome: 'Instalar as dependências' }
}
