#!/usr/bin/env node
import { basename, relative, resolve } from 'node:path'
import { parseArgs } from 'node:util'

import * as p from '@clack/prompts'

import { criar, erroNoNome, pastaOcupada, valorDoGit } from './criar.js'
import { comandos } from './leiame.js'
import { ciPorPadrao, COMUNS, EXTRAS, STACKS } from './stacks.js'

const lista = (itens, prefixo) =>
  Object.entries(itens)
    .map(
      ([id, { nome, dica }]) =>
        `  ${(prefixo + id).padEnd(24)}${nome}${dica ? `: ${dica}` : ''}`
    )
    .join('\n')

const AJUDA = `Cria um projeto novo a partir dos modelos.

  npx github:davi-furtado/templates                    faz as perguntas
  npx github:davi-furtado/templates <pasta> --stack …  cria sem perguntar

Stacks (--stack):
${lista(STACKS, '')}

Extras, desligados por padrão:
${lista(EXTRAS, '--')}

O CI já vem ligado em astro, em vite e em html com --copy-assets; desligue com --no-ci.

Ligados por padrão:
${lista(COMUNS, '--no-')}

Dados do projeto:
  --descricao <texto>     o que o projeto faz
  --descricao-en <texto>  a mesma frase em inglês, para o en.md
  --usuario <nome>        usuário do GitHub (padrão: davi-furtado)
  --autor <nome>          autor (padrão: o do git config)
`

const texto = { type: 'string' }
const chave = { type: 'boolean' }
const chaves = (itens) =>
  Object.fromEntries(Object.keys(itens).map((id) => [id, chave]))

function lerArgumentos() {
  const { values, positionals } = parseArgs({
    allowPositionals: true,
    allowNegative: true,
    options: {
      stack: texto,
      descricao: texto,
      'descricao-en': texto,
      usuario: texto,
      autor: texto,
      help: { type: 'boolean', short: 'h' },
      ...chaves(EXTRAS),
      ...chaves(COMUNS)
    }
  })
  if (positionals.length > 1) {
    throw new Error(
      'Informe só uma pasta. Textos com espaço precisam de aspas.'
    )
  }
  return { ...values, destino: positionals[0] }
}

const padroes = (args) => ({
  usuario: args.usuario || 'davi-furtado',
  autor: args.autor || valorDoGit('user.name') || 'Davi Reis Furtado'
})

function semPerguntas(args) {
  if (!args.destino) throw new Error('Informe a pasta do projeto.')
  const ligados = Object.fromEntries(
    Object.keys(COMUNS).map((id) => [id, args[id] ?? true])
  )
  const nome = basename(resolve(args.destino))
  return {
    ...args,
    ...ligados,
    ci: args.ci ?? ciPorPadrao(args.stack, args),
    ...padroes(args),
    nome,
    descricao: args.descricao || nome,
    descricaoEn: args['descricao-en']
  }
}

async function perguntar(args) {
  const responder = async (pergunta) => {
    const resposta = await pergunta
    if (p.isCancel(resposta)) {
      p.cancel('Cancelado. Nada foi criado.')
      process.exit(0)
    }
    return resposta
  }
  const opcoesDe = (ids, itens) =>
    ids.map((id) => ({
      value: id,
      label: itens[id].nome,
      hint: itens[id].dica
    }))

  p.intro('Novo projeto')
  const destino =
    args.destino ??
    (await responder(
      p.text({
        message: 'Qual é o nome do projeto?',
        placeholder: 'meu-projeto',
        validate: (valor = '') => erroNoNome(basename(resolve(valor)))
      })
    ))
  if (await pastaOcupada(resolve(destino))) {
    throw new Error(`A pasta ${resolve(destino)} já existe e não está vazia.`)
  }
  const obrigatorio = (valor) =>
    valor?.trim() ? undefined : 'Escreva uma frase.'
  const descricao =
    args.descricao ??
    (await responder(
      p.text({ message: 'O que ele faz, em uma frase?', validate: obrigatorio })
    ))
  const descricaoEn =
    args['descricao-en'] ??
    (await responder(
      p.text({ message: 'A mesma frase em inglês (Enter para deixar depois)' })
    ))
  const stack = await responder(
    p.select({
      message: 'Qual é a stack?',
      options: opcoesDe(Object.keys(STACKS), STACKS)
    })
  )
  const extras = await responder(
    p.multiselect({
      message: 'O que incluir? (espaço marca, Enter confirma)',
      options: [
        // no HTML, o CI acompanha o copy-assets: não é uma escolha à parte
        ...opcoesDe(
          STACKS[stack].extras.filter((id) => stack !== 'html' || id !== 'ci'),
          EXTRAS
        ),
        ...opcoesDe(Object.keys(COMUNS), COMUNS)
      ],
      initialValues: [
        'docker',
        ...(ciPorPadrao(stack, {}) ? ['ci'] : []),
        ...Object.keys(COMUNS)
      ],
      required: false
    })
  )
  const padrao = padroes(args)
  const usuario = await responder(
    p.text({
      message: 'Usuário do GitHub',
      defaultValue: padrao.usuario,
      placeholder: padrao.usuario
    })
  )
  return {
    ...Object.fromEntries(extras.map((id) => [id, true])),
    ...(stack === 'html' && { ci: extras.includes('copy-assets') }),
    destino,
    nome: basename(resolve(destino)),
    descricao,
    descricaoEn,
    stack,
    usuario,
    autor: padrao.autor
  }
}

async function main() {
  const args = lerArgumentos()
  if (args.help) return console.log(AJUDA)
  if (!args.stack && !process.stdin.isTTY) {
    throw new Error('Sem terminal para perguntar: use --stack. Veja --help.')
  }

  const opcoes = args.stack ? semPerguntas(args) : await perguntar(args)
  opcoes.pasta = resolve(opcoes.destino)
  if (!/^[a-z0-9-]+$/i.test(opcoes.usuario)) {
    throw new Error(`"${opcoes.usuario}" não é um usuário do GitHub.`)
  }

  const avisos = await criar(opcoes, (etapa) => p.log.step(etapa))
  for (const aviso of avisos) p.log.warn(aviso)

  const passos = [`cd ${relative('.', opcoes.pasta) || '.'}`]
  const { instalar, rodar } = comandos(opcoes)
  if (instalar && !opcoes.instalar) passos.push(instalar)
  if (opcoes.agentes)
    passos.push('.\\ligar-claude.ps1   (só se usar o Claude Code)')
  passos.push(rodar)
  p.note(passos.join('\n'), 'Próximos passos')
  if (opcoes.pages) {
    p.log.info(
      'No GitHub, em Settings > Pages, escolha "GitHub Actions" como fonte.'
    )
  }
  p.outro(`${opcoes.nome} criado em ${opcoes.pasta}`)
}

main().catch((erro) => {
  p.log.error(erro.message)
  process.exitCode = 1
})
