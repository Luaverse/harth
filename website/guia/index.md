# O que é o harth

harth é um framework de TUI (interface de terminal) escrito em Lua 5.4 puro,
sem dependências obrigatórias. Ele te dá as peças para um app de terminal
completo:

- um **loop Elm** (`init` / `update` / `view` + comandos) com timers e
  tratamento de resize;
- um **buffer de células** estilizadas e um **renderer com diff** (só os bytes
  que mudaram vão para o terminal);
- um kit de **layout** (bordas, padding, joins, wrap, truncate) e **estilo**
  (ANSI truecolor com fallback para 256/16 cores);
- **componentes** prontos: lista com filtro, viewport, input de texto e ajuda;
- um **harness de teste headless**: mande teclas, controle o relógio e
  asserta a tela como texto;
- **drivers** plugáveis: `stty` puro em Lua por padrão, e um driver POSIX
  nativo em C opcional (`harth-native`).

## Para quem

Para quem quer construir ferramentas de terminal em Lua com prazer: código
curto, legível e hackeável, sem curses e sem compilar nada para começar.

## Por onde seguir

- [Instalação](/guia/instalacao)
- [Arquitetura](/guia/arquitetura)
- [O loop Elm](/guia/loop-elm)
- [Tutorial: um mini jogo](/tutorial/)
