# Instruções do projeto

Este arquivo vale para qualquer agente de código. O `CLAUDE.md` só o importa: escreva as instruções aqui.

## Sobre

Descreva em uma ou duas frases o que o projeto faz.

## Comandos

- Instalar:
- Rodar:
- Testar:

## Convenções

- Formatação: siga o `.editorconfig`.
- Comentários: depois do comentário inicial grande de um arquivo, deixe uma linha vazia. Em comentário ou texto de mais de uma linha, `/*`, `*/`, `'''` e `"""` ficam sozinhos na linha.
- Arquivos externos: sempre que possível, sirva do próprio projeto (fontes, ícones, imagens, CSS e JavaScript), sem CDN. Confira a licença antes de copiar. O que muda com frequência pode vir de fora, para não exigir um deploy a cada mudança.

## Skills

As skills do projeto ficam em `.agents/skills/`. O Claude Code as lê por `.claude/skills/`, uma junção criada por `ligar-claude.ps1` (rode uma vez após clonar).
