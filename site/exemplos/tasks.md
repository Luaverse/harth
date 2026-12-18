# tasks

![tasks](/screenshots/tasks.svg)

Um gerenciador de tarefas completo - o template para um app de verdade:
lista com filtro, input de texto, painel de detalhe em viewport, modal de
confirmação, ajuda e persistência em arquivo.

```sh
lua examples/tasks.lua
```

Teclas: `a` adiciona, `space` marca, `d` deleta (com `y/n`), digitar filtra,
`tab` alterna o painel de detalhe, `?` ajuda, `q` sai. As tarefas ficam em
`$XDG_DATA_HOME/harth/tasks.tsv`.

<<< ../../examples/tasks.lua
