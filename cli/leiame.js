/* Preenche os modelos de readme/ com os dados do projeto. */

/* Tecnologia e o arquivo dela em readme/icons/. */
const ICONES = {
  Astro: 'astro',
  React: 'react',
  Vite: 'vite',
  Python: 'python',
  Bootstrap: 'bootstrap',
  JavaScript: 'javascript',
  TypeScript: 'typescript',
  'Tailwind CSS': 'tailwindcss',
  HTML5: 'html5',
  Docker: 'docker'
}

/* Só para o HTML sem npm: o mesmo que npm run format, baixado na hora pelo npx. */
export const PRETTIER = 'npx --yes prettier@3'
export const ARQUIVOS_HTML = '"**/*.{html,css,js,json}"'

const COPIADOR = [
  'ferramentas/copy-assets.mjs',
  'copia bibliotecas do npm para public/assets/vendor/',
  'copies npm libraries to public/assets/vendor/'
]

const NODE = '- [Node.js](https://nodejs.org) 22.23'

function dados(opcoes) {
  const { stack, react, ts, nome, pages } = opcoes
  const copiar = opcoes['copy-assets']
  return {
    astro: {
      tecnologias: [
        'Astro',
        ...(react ? ['React'] : []),
        copiar ? 'Bootstrap' : 'Tailwind CSS'
      ],
      requisito: NODE,
      instalar: 'npm install',
      rodar: 'npm run dev',
      endereco: 'http://localhost/',
      outraPorta: 'npm run dev -- --port 4321',
      conferir: 'npm run lint\nnpm run format:check\nnpm run build',
      estrutura: [
        ['astro.config.mjs', 'configuração do site', 'site configuration'],
        [
          'integracoes/',
          'imita o GitHub Pages no npm run dev',
          'mimics GitHub Pages in npm run dev'
        ],
        ['public/', 'arquivos servidos como estão', 'files served as they are'],
        [
          'src/pages/',
          'cada arquivo vira uma página',
          'each file becomes a page'
        ],
        ...(react
          ? [['src/components/', 'componentes React', 'React components']]
          : []),
        [
          'src/layouts/',
          'o que se repete nas páginas',
          'what every page shares'
        ],
        [
          'src/styles/',
          'cores e fontes do projeto',
          'project colors and fonts'
        ],
        ...(copiar ? [COPIADOR] : [])
      ],
      caminho: pages ? `${nome}/` : ''
    },
    vite: {
      tecnologias: [
        'Vite',
        'React',
        ts ? 'TypeScript' : 'JavaScript',
        ...(copiar ? ['Bootstrap'] : [])
      ],
      requisito: NODE,
      instalar: 'npm install',
      rodar: 'npm run dev',
      endereco: 'http://localhost/',
      outraPorta: 'npm run dev -- --port 4321',
      conferir: 'npm run lint\nnpm run build',
      estrutura: [
        [
          `vite.config.${ts ? 'ts' : 'js'}`,
          'configuração do Vite',
          'Vite configuration'
        ],
        [
          'index.html',
          'página que carrega o aplicativo',
          'page that loads the app'
        ],
        ['public/', 'arquivos servidos como estão', 'files served as they are'],
        ['src/', 'código do aplicativo', 'app code'],
        ...(copiar ? [COPIADOR] : [])
      ],
      caminho: pages ? `${nome}/` : ''
    },
    html: {
      tecnologias: ['HTML5', 'JavaScript', ...(copiar ? ['Bootstrap'] : [])],
      requisito: NODE,
      instalar: copiar ? 'npm install' : '',
      rodar: copiar ? 'npm run dev' : 'npx serve --listen 80 .',
      endereco: 'http://localhost/',
      outraPorta: 'npx serve --listen 4321 .',
      conferir: copiar
        ? 'npm run format:check'
        : `${PRETTIER} --check ${ARQUIVOS_HTML}`,
      estrutura: [
        ['index.html', 'página inicial', 'home page'],
        ['404.html', 'página de erro', 'error page'],
        ['css/', 'estilos do projeto', 'project styles'],
        ['js/', 'scripts do projeto', 'project scripts'],
        ...(copiar
          ? [
              [
                'copy-assets.js',
                'copia as bibliotecas para src/',
                'copies the libraries to src/'
              ]
            ]
          : [])
      ],
      caminho: ''
    },
    python: {
      tecnologias: ['Python'],
      requisito:
        '- [uv](https://docs.astral.sh/uv/)\n- [Python](https://www.python.org/) 3.14',
      instalar: 'uv sync',
      rodar: 'uv run main.py',
      conferir:
        'uv run ruff check .\nuv run ruff format --check .\nuv run pytest',
      estrutura: [
        ['main.py', 'ponto de entrada', 'entry point'],
        ['tests/', 'testes', 'tests'],
        [
          'pyproject.toml',
          'dependências e ferramentas',
          'dependencies and tools'
        ]
      ]
    }
  }[stack]
}

const tecnologias = (opcoes) => [
  ...dados(opcoes).tecnologias,
  ...(opcoes.docker ? ['Docker'] : [])
]

/* Arquivos de readme/icons/ que o README do projeto usa. */
export function icones(opcoes) {
  return [
    ...tecnologias(opcoes).map((tecnologia) => ICONES[tecnologia]),
    ...(opcoes.licenca ? ['licenca-mit', 'license-mit'] : [])
  ].map((icone) => `${icone}.svg`)
}

/* O README da pasta dos ícones, só com as linhas dos que o projeto usa. */
export function linksDosIcones(modelo, opcoes) {
  const usados = icones(opcoes)
  return modelo
    .split('\n')
    .filter((linha) => {
      const icone = linha.match(/<img src="([^"]+)"/)?.[1]
      return !icone || usados.includes(icone)
    })
    .join('\n')
    .replace(
      '[README.md](../../README.md), [en.md](../../en.md) e nos projetos novos',
      '[README.md](../../README.md) e [en.md](../../en.md)'
    )
    .replace(/\nO script `npx [^\n]*\n/, '')
}

export function comandos(opcoes) {
  const { instalar, rodar, conferir } = dados(opcoes)
  return { instalar, rodar, conferir }
}

const bash = (texto) => `\`\`\`bash\n${texto}\n\`\`\``

/* Troca o conteúdo de uma seção "## Título", até a próxima. */
function secao(texto, titulo, conteudo) {
  const inicio = texto.indexOf(`\n## ${titulo}\n`)
  if (inicio < 0) throw new Error(`seção "${titulo}" não existe no modelo`)
  const proxima = texto.indexOf('\n## ', inicio + 1)
  const fim = proxima < 0 ? '\n' : texto.slice(proxima)
  const meio = conteudo === null ? '' : `\n## ${titulo}\n\n${conteudo}\n`
  return texto.slice(0, inicio) + meio + fim
}

export function preencher(modelo, opcoes, idioma) {
  const {
    nome,
    descricao,
    descricaoEn,
    usuario,
    autor,
    docker,
    pages,
    licenca
  } = opcoes
  const pt = idioma === 'pt'
  const t = (portugues, ingles) => (pt ? portugues : ingles)
  const d = dados(opcoes)
  const frase = pt ? descricao : descricaoEn || descricao
  const github = `https://github.com/${usuario}/${nome}`

  const imagens = tecnologias(opcoes)
    .map(
      (tecnologia) =>
        `<img src="docs/icons/${ICONES[tecnologia]}.svg" width="48" height="48" alt="${tecnologia}" title="${tecnologia}" />`
    )
    .join('\n')
  const selo = modelo.split('\n').find((linha) => linha.startsWith('[![Li'))

  const cabecalho = [
    '<div align="center">',
    `# ${nome}`,
    `_${frase}_`,
    imagens,
    ...(licenca ? [selo] : []),
    t(
      '🇧🇷 Português | [🇺🇸 English](en.md)',
      '[🇧🇷 Português](README.md) | 🇺🇸 English'
    ),
    ...(pages
      ? [
          `[${t('Acessar o site', 'Visit the site')}](https://${usuario}.github.io/${nome}/)`
        ]
      : []),
    '</div>'
  ].join('\n\n')

  let texto = `${cabecalho}\n${modelo.slice(modelo.indexOf(t('\n## Sobre\n', '\n## About\n')))}`

  const temSite = Boolean(d.endereco)
  const comDocker = docker
    ? `\n\n### ${t('Com Docker', 'With Docker')}\n\n${t(
        'Em vez dos passos acima, com o [Docker](https://docs.docker.com/get-started/get-docker/) instalado, rode na pasta do projeto:',
        'Instead of the steps above, with [Docker](https://docs.docker.com/get-started/get-docker/) installed, run this in the project folder:'
      )}\n\n${bash(
        `docker build -t ${nome.toLowerCase()} .\ndocker run --rm ${temSite ? '-p 80:8080 ' : ''}${nome.toLowerCase()}`
      )}${temSite ? `\n\n${t('Abra', 'Open')} \`http://localhost/${d.caminho}\`.` : ''}`
    : ''

  const largura = Math.max(...d.estrutura.map(([arquivo]) => arquivo.length))
  const estrutura = d.estrutura
    .map(
      ([arquivo, portugues, ingles]) =>
        `${arquivo.padEnd(largura)}  ${t(portugues, ingles)}`
    )
    .join('\n')

  const secoes = {
    [t('Sobre', 'About')]: frase,
    [t('Funcionalidades', 'Features')]: t(
      '- Descreva aqui o que o projeto faz.',
      '- Describe here what the project does.'
    ),
    [t('Instalação', 'Installation')]:
      `### ${t('Requisitos', 'Requirements')}\n\n${d.requisito} ${t('ou mais novo', 'or later')}\n\n### ${t('Passo a passo', 'Steps')}\n\n${bash(
        `git clone ${github}.git\ncd ${nome}${d.instalar && `\n${d.instalar}`}`
      )}${comDocker}`,
    [t('Como usar', 'Usage')]:
      bash(d.rodar) +
      (temSite
        ? `\n\n${t('Abra', 'Open')} \`${d.endereco}\`. ${t('Se a porta 80 estiver ocupada ou bloqueada, rode', 'If port 80 is busy or blocked, run')} \`${d.outraPorta}\`.`
        : '') +
      (opcoes.stack === 'html'
        ? t(
            ' Use o servidor em vez de abrir o arquivo: links sem `.html` não funcionam com o arquivo aberto direto no navegador.',
            ' Use the server instead of opening the file: links without `.html` do not work when the file is opened directly in the browser.'
          )
        : ''),
    [t('Seção livre do projeto', 'Project-specific section')]: null,
    [t('Desenvolvimento', 'Development')]: `${t(
      'Antes de enviar uma mudança:',
      'Before sending a change:'
    )}\n\n${bash(d.conferir)}\n\n### ${t('Estrutura', 'Structure')}\n\n\`\`\`text\n${estrutura}\n\`\`\``,
    [t('Histórico de versões', 'Release history')]: t(
      `Ainda não há versões publicadas. Todas as mudanças estão no [histórico de commits](${github}/commits/main).`,
      `There are no published releases yet. Every change is in the [commit history](${github}/commits/main).`
    ),
    [t('Autores', 'Authors')]: `- [${autor}](https://github.com/${usuario})`
  }
  if (!licenca) {
    secoes[t('Licença', 'License')] = t(
      'Todos os direitos reservados.',
      'All rights reserved.'
    )
  }
  for (const [titulo, conteudo] of Object.entries(secoes)) {
    texto = secao(texto, titulo, conteudo)
  }
  return texto.replaceAll('https://github.com/davi-furtado/REPO', github)
}
