# harth: um mini jogo em Lua

Neste livro você constrói, capítulo a capítulo, um **Snake** de terminal em
Lua puro usando o **harth** - um framework de TUI sem dependências, feito
para ser lido e hackeado.

O que você vai aprender:

- o loop Elm do harth: `init`, `update`, `view` e comandos;
- desenhar com células estilizadas (`buffer`) e compor telas (`layout`);
- ler teclado, inclusive setas e outras sequências de escape;
- timers com `cmd.every`;
- testar a interface sem terminal, com o harness.

Pré-requisitos: Lua 5.4 e um terminal. Nenhuma dependência externa.

O jogo completo (a referência deste tutorial) está em `examples/snake.lua`
no repositório do harth.
