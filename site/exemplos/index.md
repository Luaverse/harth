# Exemplos

Apps de exemplo no repo (`examples/`), do menor ao mais completo:

| Exemplo | O que mostra |
|---|---|
| [counter](/exemplos/counter) | o mínimo: model, update, view |
| [filter-list](/exemplos/filter-list) | lista com filtro, viewport e painel de detalhe |
| [tasks](/exemplos/tasks) | app completo: lista, input, modal, persistência |
| [snake](/exemplos/snake) | o jogo do [tutorial](/tutorial/): timers, colisão, game over |

Cada exemplo exporta o seu programa como spec - dá para dirigi-los com o
[harness](/guia/testes) (é o que `tests/unit/examples_spec.lua` faz) - e roda
como script (`lua examples/snake.lua`).

Há também `examples/teal/counter.tl`, a versão Teal do counter.
