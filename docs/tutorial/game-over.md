# Game over e reinício

## Colisões

Antes de mover, calcule a nova cabeça e teste:

```lua
local head = model.snake[1]
local nx, ny = head.x + model.dir.x, head.y + model.dir.y
if nx < 1 or nx > model.gw or ny < 1 or ny > model.gh then
  model.over = true
  return model
end
for _, s in ipairs(model.snake) do
  if s.x == nx and s.y == ny then
    model.over = true
    return model
  end
end
```

Paredes: saiu do tabuleiro. Corpo: a nova cabeça coincide com um segmento.
A checagem também acusa o rabo que ia sair nesta mesma rodada - deixamos
assim de propósito; refinar (pular o último segmento quando não comeu) é um
exercício.

## A tela de game over

Depois de desenhar o tabuleiro, escreva por cima:

```lua
if model.over then
  local text = (" GAME OVER  score: %d "):format(model.score)
  local x = math.max(1, math.floor((model.gw - width.string(text)) / 2) + 1)
  local y = math.max(1, math.floor(model.gh / 2))
  board:set(x, y, text, S.over)
end
```

`width.string` mede a largura de exibição (acentos e CJK contam certo) - a
mesma conta que o harth usa para desenhar.

## Reinício

```lua
local function reset(model)
  local cx = math.max(3, math.floor(model.gw / 2))
  local cy = math.max(2, math.floor(model.gh / 2))
  model.snake = {
    { x = cx, y = cy },
    { x = cx - 1, y = cy },
    { x = cx - 2, y = cy },
  }
  model.dir = { x = 1, y = 0 }
  model.pending = nil
  model.score = 0
  model.over = false
  place_food(model)
end
```

No update:

```lua
if key.matches(m, "enter") and model.over then
  reset(model)
  return model
end
```

E o tick ignora quando acabou: `if m.type == "tick" and not model.over then`.

Detalhe importante: `reset` **não** cria um timer novo. O `every` foi criado uma única vez no `init`; recriá-lo a cada reinício faria a cobra andar cada vez mais rápido.

## O que você deve ver

Depois de bater na parede:

```
 snake   score: 0
╭──────────────────────────────────────────────╮
│  ●                                          █│
│                                              │
│                                              │
│             GAME OVER  score: 0              │
│                                              │
╰──────────────────────────────────────────────╯
 ←↑↓→/hjkl mover · enter reiniciar · q sair
```

`enter` recomeça, `q` sai.

## Exercícios

- pule o rabo na checagem de colisão quando a cobra não comeu;
- mostre recorde (guardado em arquivo - veja `examples/tasks.lua` para
  persistência via comando).
