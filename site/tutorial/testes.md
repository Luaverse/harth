# Testando sem terminal

O harth traz um **harness**: um driver falso onde você controla a entrada e o
tempo, e lê a tela como texto. É o diferencial para quem escreve TUI em Lua -
dá para testar interface como se fosse função pura.

```lua
local harness = require("harth.test.harness")
local snake = require("examples.snake")

snake.random = function(n) return 1 end -- fixa a comida para o teste

local h = harness.new({ -- width/height opcionais (padrão 80x24)
  width = 40,
  height = 16,
  init = snake.init,
  update = snake.update,
  view = snake.view,
})

h:step()                                   -- primeiro frame
local model = h.program.model             -- dá para inspecionar o estado
local head = { x = model.snake[1].x, y = model.snake[1].y }

h:tick(120)                                -- clock virtual: dispara o timer
assert(h.program.model.snake[1].x == head.x + 1)
```

Os métodos:

- `h:feed(bytes)` manda bytes crus; `h:key("enter")` codifica uma tecla;
- `h:tick(ms)` avança o relógio virtual e roda um passo;
- `h:resize(w, h)` muda o tamanho;
- `h:screen()` devolve a tela como texto;
- `h:expect("...")` compara com a tela esperada;
- `h:write_log()` o que foi escrito no terminal (dá para conferir o diff do
  renderer);
- `h.program` dá acesso ao `Program` e ao `model`.

O driver do harness tem `now_ms`, então o tempo não avança sozinho: só quando
você manda. Um teste de timer é determinístico - nada de `sleep`.

## O teste de verdade

Vive em `tests/unit/examples_spec.lua`:

```lua
local sh = harness.new(sized(snake, 40, 16))
sh:step()
t.eq(sh:screen():find("score: 0", 1, true) ~= nil, true, "snake score starts at 0")

sh:tick(120)
t.eq(sh.program.model.snake[1].x, head.x + 1, "snake moves right on a tick")

local m = sh.program.model
m.food = { x = m.snake[1].x + 1, y = m.snake[1].y }
sh:tick(120)
t.eq(sh.program.model.score, 1, "eating scores")
```

A ideia do TDD vale aqui também: escreva o teste antes do comportamento e
veja-o falhar. Rode a suíte:

```sh
lua tests/run.lua
```

Cada `tests/unit/*_spec.lua` devolve `function(t)` e usa
`t.eq(actual, expected, name)`. Sem framework externo.

## Exercícios

- teste o game over: posicione a cobra na parede e dê um tick
  (`h.program.model.snake = { { x = h.program.model.gw, y = 1 } }`);
- teste o reinício com `h:key("enter")` depois do game over;
- teste o filtro de uma lista com `examples/tasks.lua`.
