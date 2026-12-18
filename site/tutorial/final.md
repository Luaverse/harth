# O jogo completo e próximos passos

O código final deste tutorial é `examples/snake.lua` no repositório - é o
checkpoint 6, com o driver real e o guard para poder ser `require`ado pelos
testes:

```sh
lua examples/snake.lua
```

Controles: setas ou `hjkl`, `enter` reinicia, `q` sai.

## O que você construiu

- um app harth completo: `init`/`update`/`view` com model próprio;
- entrada de teclado com parser de sequências;
- animação com timers (`cmd.every`);
- desenho com buffer, layout, bordas e estilos internados;
- colisões, game over e reinício;
- testes de interface sem terminal.

## Exercícios

- **Recorde persistente**: salve o maior score em um arquivo (de preferência
  como um comando, não dentro do `update` - veja `examples/tasks.lua`).
- **Colisão com o rabo**: o rabo vai sair da célula no mesmo tick; permita
  mover para lá quando não estiver comendo.
- **Níveis**: a cada 5 comidas, diminua o `TICK_MS`.
- **Cores melhores**: estilos diferentes para a cabeça conforme a direção.
- **Pausa**: `p` congela o jogo.
- **Port em Teal**: o harth publica `harth.d.tl`; tente `tl check` no seu port
  (o exemplo em Teal só existe para o counter ainda).

## Próximos passos no harth

- leia o [Guia](/guia/) para a visão geral dos módulos;
- veja `examples/tasks.lua`: um app completo com lista, filtro, input,
  viewport e persistência;
- a [API](/api/) tem a referência de cada função;
- o harness torna fácil dirigir qualquer app por testes - comece pelos seus.

Divirta-se.
