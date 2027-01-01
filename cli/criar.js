/* Cria o projeto: copia o modelo da stack, preenche os dados e liga os extras. */
import { spawnSync } from 'node:child_process'
import {
  cp,
  mkdir,
  readFile,
  readdir,
  rename,
  writeFile
} from 'node:fs/promises'
import { basename, dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

import {
  ARQUIVOS_HTML,
  comandos,
  icones,
  linksDosIcones,
  preencher,
  PRETTIER
} from './leiame.js'
import { EXTRAS, STACKS } from './stacks.js'

const MODELOS = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const PASTAS = {
  astro: 'web/astro',
  vite: 'web/vite-react',
  html: 'web/html-estatico',
  python: 'python'
}
/* Documentação do modelo, que não vai para o projeto. */
const FORA = new Set(['README.md'])

/* O nome e a descrição podem mudar a quebra das linhas: formata depois de criar. */
function formatador({ stack, 'copy-assets': copiar }) {
  if (stack === 'astro' || (stack === 'html' && copiar)) return 'npm run format'
  return stack === 'html' ? `${PRETTIER} --write ${ARQUIVOS_HTML}` : ''
}

export function erroNoNome(nome) {
  if (!/^[a-z0-9][a-z0-9._-]*$/i.test(nome)) {
    return 'Use só letras sem acento, números, ponto, hífen e sublinhado.'
  }
}

export async function pastaOcupada(pasta) {
  try {
    return (await readdir(pasta)).length > 0
  } catch (erro) {
    if (erro.code === 'ENOENT') return false
    throw erro
  }
}

/* Os comandos são texto fixo ou nomes já validados. O shell é necessário para achar o npm.cmd no Windows. */
function rodar(comando, cwd) {
  const { status, stdout, stderr } = spawnSync(comando, {
    cwd,
    shell: true,
    encoding: 'utf8'
  })
  return { ok: status === 0, saida: `${stdout}${stderr}`.trim() }
}

export function valorDoGit(chave) {
  const { ok, saida } = rodar(`git config --global ${chave}`)
  return ok ? saida : ''
}

/* Texto dentro de HTML. */
const html = (texto) =>
  texto.replace(
    /[&<>"]/g,
    (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]
  )
/* Atributo e texto em .astro: o que tem caractere especial vai como expressão. */
const especial = (texto) => /[&<>"{}\\]/.test(texto)
const atributo = (texto) =>
  especial(texto) ? `{${JSON.stringify(texto)}}` : `"${texto}"`
const conteudo = (texto) =>
  especial(texto) ? `{${JSON.stringify(texto)}}` : texto

/* O Git do Windows pode ter trocado o fim de linha dos modelos. */
const ler = async (caminho) =>
  (await readFile(caminho, 'utf8')).replaceAll('\r\n', '\n')

/* Edita um arquivo do projeto e avisa se o modelo mudou e a troca não serve mais. */
async function editar(pasta, arquivo, trocas) {
  const caminho = join(pasta, arquivo)
  let texto = await ler(caminho)
  for (const [de, para] of trocas) {
    if (!texto.includes(de)) throw new Error(`"${de}" não existe em ${arquivo}`)
    texto = texto.replaceAll(de, () => para)
  }
  await writeFile(caminho, texto)
}

async function editarJson(pasta, arquivo, mudar) {
  const caminho = join(pasta, arquivo)
  const dados = JSON.parse(await readFile(caminho, 'utf8'))
  await writeFile(caminho, `${JSON.stringify(mudar(dados), null, 2)}\n`)
}

const pacote =
  ({ nome, descricao, licenca }) =>
  (dados) => ({
    ...dados,
    name: nome.toLowerCase(),
    description: descricao,
    license: licenca ? 'MIT' : 'UNLICENSED'
  })

/* Dockerfile e nginx.conf dos sites gerados em dist/. Sem o Pages, o site fica na raiz. */
async function dockerDoSite(pasta, { nome, pages }, { gerador, com404 }) {
  await editar(pasta, 'Dockerfile', [
    [
      "# Com domínio próprio (base '/'), tire o /REPO daqui e do nginx.conf.\n",
      ''
    ],
    ['com o Astro', `com o ${gerador}`],
    ['/html/REPO', pages ? `/html/${nome}` : '/html']
  ])
  const trocas = []
  if (!com404) trocas.push(['\n  error_page 404 /REPO/404.html;\n', ''])
  if (!pages) {
    trocas.push([
      '  # O site mora em /REPO/, como no GitHub Pages.\n  location = / {\n    return 302 /REPO/;\n  }\n\n',
      '  location = / {\n    try_files /index.html =404;\n  }\n\n'
    ])
  }
  if (pages || com404) trocas.push(['/REPO/', pages ? `/${nome}/` : '/'])
  await editar(pasta, 'nginx.conf', trocas)
}

/* Acrescenta uma pasta gerada aos arquivos de ignorar que o projeto tiver. */
async function ignorar(pasta, gerada) {
  for (const arquivo of ['.gitignore', '.dockerignore', '.prettierignore']) {
    const caminho = join(pasta, arquivo)
    let texto
    try {
      texto = await ler(caminho)
    } catch (erro) {
      if (erro.code === 'ENOENT') continue
      throw erro
    }
    await writeFile(caminho, `${texto.trimEnd()}\n${gerada}\n`)
  }
}

/* Astro e Vite: copia o Bootstrap do npm para public/assets/vendor/ antes do dev e do build. */
async function copyAssets(pasta) {
  await copiarModelo('web/copy-assets', pasta, new Set())
  await editarJson(pasta, 'package.json', (dados) => {
    const { dev, build, ...scripts } = dados.scripts
    return {
      ...dados,
      scripts: {
        'prepare-assets': 'node ferramentas/copy-assets.mjs',
        predev: 'npm run prepare-assets',
        dev,
        prebuild: 'npm run prepare-assets',
        build,
        ...scripts
      },
      dependencies: { ...dados.dependencies, bootstrap: '^5.3.9' }
    }
  })
  await ignorar(pasta, 'public/assets/vendor/')
}

/* Tailwind e Bootstrap juntos brigam por classes e pelo reset: no Astro, o Bootstrap substitui. */
async function trocarTailwind(pasta) {
  await editarJson(pasta, 'package.json', (dados) => {
    delete dados.dependencies['@tailwindcss/vite']
    delete dados.dependencies.tailwindcss
    return dados
  })
  await editar(pasta, 'astro.config.mjs', [
    ["import tailwindcss from '@tailwindcss/vite'\n", ''],
    [',\n  vite: { plugins: [tailwindcss()] }', '']
  ])
  await editar(pasta, 'src/layouts/Base.astro', [
    [
      '    <slot name="head" />\n',
      '    <link\n      rel="stylesheet"\n      href={`${base}assets/vendor/bootstrap/bootstrap.min.css`}\n    />\n    <slot name="head" />\n'
    ],
    [' class="min-h-screen bg-white text-tinta antialiased"', ''],
    [
      '    <slot />\n',
      '    <slot />\n    <script\n      is:inline\n      src={`${base}assets/vendor/bootstrap/bootstrap.bundle.min.js`}></script>\n'
    ]
  ])
}

/* Com o CI, o deploy não precisa mais conferir o build nos pull requests. */
async function ciDoSite(pasta, { stack, pages }) {
  await copiarModelo('web/ci', pasta)
  if (pages && stack !== 'html') {
    await editar(pasta, '.github/workflows/deploy-pages.yml', [
      ['  pull_request:\n', ''],
      ["        if: github.event_name != 'pull_request'\n", ''],
      ["    if: github.event_name != 'pull_request'\n", '']
    ])
  }
}

const MONTAR = {
  async astro(pasta, opcoes) {
    const { nome, descricao, usuario, react, docker, pages } = opcoes
    const copiar = opcoes['copy-assets']
    if (copiar) await copiarModelo('web/astro-bootstrap', pasta)
    await editarJson(pasta, 'package.json', (dados) => {
      const novo = pacote(opcoes)(dados)
      if (react) {
        Object.assign(novo.dependencies, {
          '@astrojs/react': '^7.1.11',
          react: '^19.3.1',
          'react-dom': '^19.3.1'
        })
      }
      return novo
    })
    await editarJson(pasta, 'public/site.webmanifest', (dados) => ({
      ...dados,
      name: nome,
      short_name: nome,
      description: descricao
    }))
    await editar(pasta, 'public/robots.txt', [
      ['seu-usuario', usuario],
      ['nome-do-repositorio/', pages ? `${nome}/` : '']
    ])
    await editar(pasta, 'src/pages/index.astro', [
      ['titulo="Nome do projeto"', `titulo=${atributo(nome)}`],
      [
        'descricao="Descrição curta do projeto, usada pelo Google e pelas redes sociais."',
        `descricao=${atributo(descricao)}`
      ],
      ['Nome do projeto', conteudo(nome)],
      ...(react
        ? [
            [
              "import Base from '../layouts/Base.astro'\n",
              "import Contador from '../components/Contador.jsx'\nimport Base from '../layouts/Base.astro'\n"
            ],
            [
              '  </main>',
              `    <div class="${copiar ? 'mt-4' : 'mt-8'}">\n      <Contador client:load />\n    </div>\n  </main>`
            ]
          ]
        : [])
    ])
    await editar(pasta, 'src/layouts/Base.astro', [
      [
        "/* base = '/' no astro dev e '/nome-do-repositorio/' no build */\n",
        pages ? `/* base = '/' no astro dev e '/${nome}/' no build */\n` : ''
      ]
    ])
    await editar(pasta, 'astro.config.mjs', [
      [
        "/* TROQUE estes dois valores: usuário e nome do repositório no GitHub. */\nconst USUARIO = 'seu-usuario'\nconst REPO = 'nome-do-repositorio'\n",
        `const USUARIO = '${usuario}'\n${pages ? `const REPO = '${nome}'\n` : ''}`
      ],
      ...(pages
        ? [['/nome-do-repositorio/', `/${nome}/`]]
        : [
            [
              "/* O GitHub Pages serve o site em /nome-do-repositorio/. Localmente (astro dev) ele roda na raiz;\n   build e preview usam o mesmo prefixo do Pages. Com domínio próprio, use base: '/' e troque o site. */\nconst emBuild = !process.argv.includes('dev')\n\n",
              ''
            ],
            ["  base: emBuild ? `/${REPO}` : '/',\n", "  base: '/',\n"]
          ]),
      ...(react
        ? [
            [
              "import tailwindcss from '@tailwindcss/vite'\n",
              "import react from '@astrojs/react'\nimport tailwindcss from '@tailwindcss/vite'\n"
            ],
            ['[roteador404()]', '[react(), roteador404()]']
          ]
        : [])
    ])
    if (react) {
      await copiarModelo('web/astro-react', pasta)
      if (copiar) {
        await editar(pasta, 'src/components/Contador.jsx', [
          [
            'rounded-lg border border-marca px-5 py-3 font-semibold text-marca',
            'btn btn-outline-primary'
          ]
        ])
      }
    }
    if (copiar) {
      await copyAssets(pasta)
      await trocarTailwind(pasta)
    }
    if (docker) {
      await dockerDoSite(pasta, opcoes, { gerador: 'Astro', com404: true })
    }
  },

  async vite(pasta, opcoes) {
    const { ts, docker, pages, nome } = opcoes
    await editarJson(pasta, 'package.json', pacote(opcoes))
    await editar(
      pasta,
      'vite.config.js',
      pages
        ? [['/REPO/', `/${nome}/`]]
        : [
            [
              '/* O GitHub Pages serve o site em /REPO/. No npm run dev ele fica na raiz. */\n',
              ''
            ],
            ['defineConfig(({ command, isPreview }) => ({', 'defineConfig({'],
            [
              "  base: command === 'build' || isPreview ? '/REPO/' : '/',\n",
              ''
            ],
            ['}))', '})']
          ]
    )
    if (ts) {
      await rename(join(pasta, 'vite.config.js'), join(pasta, 'vite.config.ts'))
    }
    const gitignore = join(pasta, '.gitignore')
    await writeFile(
      gitignore,
      `${(await ler(gitignore)).trimEnd()}\n\n.claude/\n.env\n.env.*\n!.env.example\n`
    )
    for (const arquivo of [
      '.editorconfig',
      ...(docker ? ['Dockerfile', 'nginx.conf', '.dockerignore'] : []),
      ...(pages ? ['.github'] : [])
    ]) {
      await cp(join(MODELOS, 'web/astro', arquivo), join(pasta, arquivo), {
        recursive: true
      })
    }
    if (pages) {
      // o exemplo do gerador usa /icons.svg, que não existe na raiz do Pages
      const app = join(pasta, 'src', ts ? 'App.tsx' : 'App.jsx')
      await writeFile(
        app,
        (await ler(app)).replace(
          /"\/(icons\.svg[^"]*)"/g,
          '{`${import.meta.env.BASE_URL}$1`}'
        )
      )
      await editar(pasta, '.github/workflows/deploy-pages.yml', [
        ['(astro build)', '(vite build)']
      ])
    }
    if (docker) {
      await dockerDoSite(pasta, opcoes, { gerador: 'Vite', com404: false })
    }
    if (opcoes['copy-assets']) {
      await copyAssets(pasta)
      await editar(pasta, 'index.html', [
        [
          '  </head>',
          '    <link rel="stylesheet" href="/assets/vendor/bootstrap/bootstrap.min.css" />\n  </head>'
        ],
        [
          '    <script type="module"',
          '    <script src="/assets/vendor/bootstrap/bootstrap.bundle.min.js" defer></script>\n    <script type="module"'
        ]
      ])
    }
  },

  async html(pasta, opcoes) {
    const { nome, descricao } = opcoes
    if (opcoes['copy-assets']) {
      await editarJson(pasta, 'package.json', pacote(opcoes))
    }
    await editar(pasta, 'index.html', [
      ['{{NOME}}', html(nome)],
      ['{{DESCRICAO}}', html(descricao)]
    ])
    await editar(pasta, '404.html', [
      ['{{NOME}}', html(nome)],
      ['REPO', nome]
    ])
  },

  async python(pasta, { nome, descricao }) {
    await editar(pasta, 'pyproject.toml', [
      ['"nome-do-projeto"', JSON.stringify(nome.toLowerCase())],
      ['"Descrição do projeto"', JSON.stringify(descricao)]
    ])
  }
}

/* Copia uma pasta de modelos. O npm não empacota .gitignore, por isso o modelo usa _gitignore. */
async function copiarModelo(modelo, pasta, fora = FORA) {
  await cp(join(MODELOS, modelo), pasta, {
    recursive: true,
    filter: (origem) => !fora.has(basename(origem))
  })
}

/* Os ícones do README ficam no projeto, com os links de onde vieram. */
async function copiarIcones(pasta, opcoes) {
  const origem = join(MODELOS, 'readme/icons')
  const destino = join(pasta, 'docs/icons')
  await mkdir(destino, { recursive: true })
  for (const arquivo of [...icones(opcoes), 'LICENSE-skill-icons']) {
    await cp(join(origem, arquivo), join(destino, arquivo))
  }
  const modelo = await ler(join(origem, 'README.md'))
  await writeFile(join(destino, 'README.md'), linksDosIcones(modelo, opcoes))
}

async function copiarExtras(pasta, { nome, descricao, autor, ...opcoes }) {
  if (opcoes.agentes) {
    await copiarModelo('agentes', pasta, new Set())
    const { instalar, rodar, conferir } = comandos({ ...opcoes, nome })
    await editar(pasta, 'AGENTS.md', [
      ['Descreva em uma ou duas frases o que o projeto faz.', descricao],
      ['- Instalar:', `- Instalar: ${instalar ? `\`${instalar}\`` : 'nada'}`],
      ['- Rodar:', `- Rodar: \`${rodar}\``],
      [
        '- Testar:',
        `- Conferir: ${conferir
          .split('\n')
          .map((comando) => `\`${comando}\``)
          .join(', ')}`
      ]
    ])
  }
  if (opcoes.readme) {
    for (const [arquivo, idioma] of [
      ['README.md', 'pt'],
      ['en.md', 'en']
    ]) {
      const modelo = await ler(join(MODELOS, 'readme', arquivo))
      await writeFile(
        join(pasta, arquivo),
        preencher(modelo, { ...opcoes, nome, descricao, autor }, idioma)
      )
    }
    await copiarIcones(pasta, { ...opcoes, nome })
  }
  if (opcoes.licenca) {
    const mit = await ler(join(MODELOS, 'LICENSE'))
    await writeFile(
      join(pasta, 'LICENSE'),
      mit.replace(
        /^Copyright .*$/m,
        () => `Copyright (c) ${new Date().getFullYear()} ${autor}`
      )
    )
  }
}

/* O gerador oficial cria a pasta; os modelos entram por cima. */
function gerarVite(pasta, { ts }) {
  const { ok, saida } = rodar(
    `npm create vite@latest ${basename(pasta)} --yes -- --template react${ts ? '-ts' : ''} --no-interactive`,
    dirname(pasta)
  )
  if (!ok) throw new Error(`O gerador do Vite falhou:\n${saida}`)
}

/**
 * Cria o projeto e devolve os avisos do que não deu para fazer.
 * `opcoes`: pasta, nome, descricao, descricaoEn, usuario, autor, stack e um
 * booleano para cada extra de stacks.js.
 */
export async function criar(opcoes, informar = () => {}) {
  const { pasta, nome, stack } = opcoes
  if (!Object.hasOwn(STACKS, stack))
    throw new Error(`Stack "${stack}" não existe.`)
  for (const extra of Object.keys(EXTRAS)) {
    if (opcoes[extra] && !STACKS[stack].extras.includes(extra)) {
      throw new Error(`${STACKS[stack].nome} não tem a opção --${extra}.`)
    }
  }
  if (stack === 'html' && opcoes.ci && !opcoes['copy-assets']) {
    throw new Error('No HTML, --ci precisa do --copy-assets.')
  }
  const erro = erroNoNome(nome)
  if (erro) throw new Error(`Nome "${nome}" inválido. ${erro}`)
  if (await pastaOcupada(pasta)) {
    throw new Error(
      `A pasta ${pasta} já existe e não está vazia. Nada foi alterado.`
    )
  }

  const avisos = []
  informar('Copiando os modelos')
  await mkdir(dirname(pasta), { recursive: true })
  if (stack === 'vite') gerarVite(pasta, opcoes)
  const fora = new Set(FORA)
  if (!opcoes.docker) {
    for (const nome of ['Dockerfile', '.dockerignore', 'nginx.conf'])
      fora.add(nome)
  }
  if (!(stack === 'python' ? opcoes.ci : opcoes.pages)) fora.add('.github')
  await copiarModelo(PASTAS[stack], pasta, fora)
  if (stack !== 'vite') {
    await rename(join(pasta, '_gitignore'), join(pasta, '.gitignore'))
  }
  if (stack === 'html' && opcoes['copy-assets']) {
    await copiarModelo('web/html-copy-assets', pasta, fora)
    await ignorar(pasta, 'src/')
  }
  await MONTAR[stack](pasta, opcoes)
  // o git baixa tudo em LF, em qualquer computador
  await writeFile(join(pasta, '.gitattributes'), '* text=auto eol=lf\n')
  if (opcoes.ci && stack !== 'python') await ciDoSite(pasta, opcoes)
  await copiarExtras(pasta, opcoes)

  if (opcoes.git) {
    // dentro de outro repositório (monorepo), o Git já existe
    if (!rodar('git rev-parse --is-inside-work-tree', pasta).ok) {
      const { ok } = rodar('git init -b main', pasta)
      if (!ok) avisos.push('Não consegui iniciar o Git. Ele está instalado?')
    }
  }
  if (opcoes.instalar) {
    const { instalar } = comandos(opcoes)
    if (instalar) informar(`Instalando as dependências (${instalar})`)
    const { ok, saida } = instalar ? rodar(instalar, pasta) : { ok: true }
    if (!ok) {
      const fim = saida.split('\n').slice(-5).join('\n')
      avisos.push(
        `"${instalar}" falhou. Rode de novo na pasta do projeto.\n${fim}`
      )
    } else if (formatador(opcoes)) {
      rodar(formatador(opcoes), pasta)
    }
  } else if (
    comandos(opcoes).instalar &&
    (opcoes.docker || opcoes.pages || opcoes.ci)
  ) {
    avisos.push(
      `Rode "${comandos(opcoes).instalar}"${formatador(opcoes) ? ` e "${formatador(opcoes)}"` : ''} antes do primeiro commit: o Docker e o GitHub Actions precisam do arquivo de versões que ele cria.`
    )
  }
  return avisos
}
