// Copia para src/ (ignorada pelo Git) os arquivos usados das dependências npm.
import { cp, rm } from 'node:fs/promises'

const files = [
  ['bootstrap/dist/css/bootstrap.min.css', 'css/bootstrap.min.css'],
  ['bootstrap/dist/js/bootstrap.bundle.min.js', 'js/bootstrap.bundle.min.js'],
  [
    'bootstrap-icons/font/bootstrap-icons.min.css',
    'css/bootstrap-icons.min.css'
  ],
  ['bootstrap-icons/font/fonts', 'css/fonts']
]

await rm('src', { recursive: true, force: true })
for (const [source, target] of files) {
  await cp(`node_modules/${source}`, `src/${target}`, { recursive: true })
}
