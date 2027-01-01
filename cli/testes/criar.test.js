/* Cria projetos em uma pasta temporária, sem instalar nada. O do Vite usa a internet. */
import assert from 'node:assert/strict'
import { spawnSync } from 'node:child_process'
import {
  existsSync,
  mkdtempSync,
  readdirSync,
  readFileSync,
  rmSync
} from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { after, test } from 'node:test'

const RAIZ = mkdtempSync(join(tmpdir(), 'templates-'))
const PROGRAMA = join(import.meta.dirname, '..', 'index.js')
after(() => rmSync(RAIZ, { recursive: true, force: true }))

function rodar(...args) {
  const { status, stdout, stderr } = spawnSync(
    process.execPath,
    [PROGRAMA, ...args],
    { cwd: RAIZ, encoding: 'utf8' }
  )
  return { status, saida: stdout + stderr }
}

function criar(nome, ...args) {
  const { status, saida } = rodar(
    nome,
    '--no-instalar',
    '--autor=Fulana de Tal',
    '--usuario=fulana',
    ...args
  )
  assert.equal(status, 0, saida)
  return {
    ler: (arquivo) => readFileSync(join(RAIZ, nome, arquivo), 'utf8'),
    tem: (arquivo) => existsSync(join(RAIZ, nome, arquivo)),
    arquivos: () =>
      readdirSync(join(RAIZ, nome), { recursive: true, withFileTypes: true })
        .filter((item) => item.isFile())
        .map((item) => join(item.parentPath, item.name))
        .filter((arquivo) => !/[\\/]\.git[\\/]/.test(arquivo))
  }
}

/* Nada do modelo pode sobrar no projeto. */
const SOBRAS =
  /\/REPO|REPO\/|(?<!\$)\{\{|seu-usuario|nome-do-(projeto|repositorio)|Nome do projeto|Project name|Descrição do projeto|Descreva em uma/

const TUDO = {
  astro: ['--react', '--copy-assets', '--docker', '--pages'],
  vite: ['--ts', '--copy-assets', '--docker', '--pages'],
  html: ['--copy-assets', '--docker', '--pages'],
  python: ['--docker', '--ci']
}

for (const [stack, extras] of Object.entries(TUDO)) {
  for (const [caso, args] of [
    ['completo', extras],
    [
      'minimo',
      [
        '--no-readme',
        '--no-agentes',
        '--no-licenca',
        '--no-git',
        ...(stack === 'python' ? [] : ['--no-ci'])
      ]
    ]
  ]) {
    test(`${stack} ${caso}`, () => {
      const projeto = criar(`${stack}-${caso}`, '--stack', stack, ...args)
      const completo = caso === 'completo'

      for (const arquivo of ['.editorconfig', '.gitattributes', '.gitignore']) {
        assert.ok(projeto.tem(arquivo), arquivo)
      }
      assert.match(projeto.ler('.gitignore'), /^\.env$/m)
      assert.ok(!projeto.tem('_gitignore'))
      for (const arquivo of [
        'README.md',
        'en.md',
        'AGENTS.md',
        'CLAUDE.md',
        'LICENSE',
        '.git',
        '.github',
        'Dockerfile',
        '.dockerignore'
      ]) {
        // o gerador do Vite traz o README.md dele
        if (!completo && stack === 'vite' && arquivo === 'README.md') continue
        assert.equal(projeto.tem(arquivo), completo, arquivo)
      }
      for (const arquivo of projeto.arquivos()) {
        const texto = readFileSync(arquivo, 'utf8')
        if (texto.includes('\0')) continue // imagem
        assert.equal(texto.match(SOBRAS)?.[0], undefined, arquivo)
      }
      if (completo) {
        assert.match(
          projeto.ler('LICENSE'),
          /Copyright \(c\) \d{4} Fulana de Tal/
        )
        assert.match(projeto.ler('README.md'), /github\.com\/fulana\//)
        // todo ícone citado existe no projeto e tem o link de origem
        const links = projeto.ler('docs/icons/README.md')
        for (const arquivo of ['README.md', 'en.md']) {
          const citados = projeto
            .ler(arquivo)
            .match(/docs\/icons\/[\w-]+\.svg/g)
          assert.ok(citados.length > 1, arquivo)
          for (const icone of citados) {
            assert.ok(projeto.tem(icone), icone)
            assert.ok(links.includes(`](${icone.split('/').at(-1)}) |`), icone)
          }
        }
        // a língua principal fica à esquerda nas duas versões
        assert.match(projeto.ler('README.md'), /^🇧🇷 Português \| \[🇺🇸/m)
        assert.match(
          projeto.ler('en.md'),
          /^\[🇧🇷 Português\]\(README\.md\) \| 🇺🇸/m
        )
      }
    })
  }
}

test('descrição com caracteres especiais não quebra os arquivos', () => {
  const descricao = 'Um "site" <b> & {x} \\ $& legal'
  const args = ['--descricao', descricao]
  const astro = criar('esp-astro', '--stack=astro', ...args)
  assert.equal(JSON.parse(astro.ler('package.json')).description, descricao)
  assert.ok(
    astro
      .ler('src/pages/index.astro')
      .includes(`descricao={${JSON.stringify(descricao)}}`)
  )
  const html = criar('esp-html', '--stack=html', ...args)
  assert.match(html.ler('index.html'), /&quot;site&quot; &lt;b&gt; &amp;/)
  const python = criar('esp-python', '--stack=python', ...args)
  assert.ok(python.ler('pyproject.toml').includes(JSON.stringify(descricao)))
})

test('recusa o que não faz sentido e não cria nada', () => {
  for (const [args, mensagem] of [
    [['x', '--stack', 'cobol'], /não existe/],
    [['x', '--stack', 'python', '--pages'], /não tem a opção --pages/],
    [['x', '--stack', 'html', '--react'], /não tem a opção --react/],
    [['x', '--stack', 'html', '--ci'], /precisa do --copy-assets/],
    [['x y', '--stack', 'html'], /inválido/],
    [['x;y', '--stack', 'vite'], /inválido/],
    [['x', '--stack', 'html', '--usuario', "a'b"], /não é um usuário/],
    [['x', 'y', '--stack', 'html'], /só uma pasta/],
    [['--stack', 'html'], /Informe a pasta/],
    [['x'], /use --stack/]
  ]) {
    const { status, saida } = rodar(...args)
    assert.equal(status, 1, args.join(' '))
    assert.match(saida, mensagem)
  }
  assert.ok(!existsSync(join(RAIZ, 'x')))
})

test('CI vem ligado nos sites e funciona com e sem o GitHub Pages', () => {
  const [ci, deploy] = ['ci', 'deploy-pages'].map(
    (nome) => `.github/workflows/${nome}.yml`
  )
  for (const [stack, ...assets] of [['astro'], ['html', '--copy-assets']]) {
    const soCi = criar(`ci-${stack}`, '--stack', stack, ...assets)
    assert.ok(soCi.tem(ci) && !soCi.tem(deploy))
    const soPages = criar(
      `pages-${stack}`,
      '--stack',
      stack,
      '--pages',
      '--no-ci',
      ...assets
    )
    assert.ok(!soPages.tem(ci) && soPages.tem(deploy))
    if (stack === 'astro') assert.match(soPages.ler(deploy), /pull_request/)
    const ambos = criar(
      `ambos-${stack}`,
      '--stack',
      stack,
      '--pages',
      ...assets
    )
    assert.ok(ambos.tem(ci))
    assert.doesNotMatch(ambos.ler(deploy), /pull_request/)
  }
})

test('copy-assets traz o Bootstrap, e sem ele nada sobra', () => {
  const astro = criar('ca-astro', '--stack=astro', '--copy-assets')
  assert.match(astro.ler('.gitignore'), /^public\/assets\/vendor\/$/m)
  assert.match(astro.ler('src/layouts/Base.astro'), /bootstrap\.min\.css/)
  for (const arquivo of astro.arquivos()) {
    assert.doesNotMatch(readFileSync(arquivo, 'utf8'), /tailwind/i, arquivo)
  }
  const vite = criar('ca-vite', '--stack=vite', '--copy-assets')
  assert.match(vite.ler('index.html'), /vendor\/bootstrap/)
  assert.equal(
    JSON.parse(vite.ler('package.json')).scripts.prebuild,
    'npm run prepare-assets'
  )
  const puro = criar('ca-html', '--stack=html', '--docker', '--pages')
  assert.ok(!puro.tem('package.json') && !puro.tem('.github/workflows/ci.yml'))
  for (const arquivo of puro.arquivos()) {
    assert.doesNotMatch(
      readFileSync(arquivo, 'utf8'),
      /bootstrap|npm (ci|run|install)/i,
      arquivo
    )
  }
  assert.ok(!criar('sem-ca', '--stack=astro').tem('ferramentas'))
})

test('não mexe em pasta que já tem arquivos', () => {
  const projeto = criar('ocupada', '--stack=html')
  const antes = projeto.arquivos().length
  const { status, saida } = rodar('ocupada', '--stack=python')
  assert.equal(status, 1)
  assert.match(saida, /não está vazia/)
  assert.equal(projeto.arquivos().length, antes)
})
