# Comida, crescimento e estilo

## Comida em lugar livre

```lua
local function place_food(model)
  local taken = {}
  local stride = model.gw + 2
  for _, s in ipairs(model.snake) do taken[s.y * stride + s.x] = true end
  local free = {}
  for y = 1, model.gh do
    for x = 1, model.gw do
      if not taken[y * stride + x] then free[#free + 1] = { x = x, y = y } end
    end
  end
  if #free == 0 then
    model.food = nil
    return
  end
  model.food = free[math.random(#free)]
end
```

O índice `y * stride + x` é só uma forma de guardar a chave de uma célula num
único número.

## Crescer e pontuar

No tick, em vez de sempre descartar o rabo:

```lua
table.insert(model.snake, 1, { x = nx, y = ny })
if model.food and model.food.x == nx and model.food.y == ny then
  model.score = model.score + 1
  place_food(model)
else
  table.remove(model.snake)
end
```

Comeu: não remove o rabo (cresce) e repõe a comida. Senão, remove.

## Estilo

Estilos são internados e renderizados como ANSI:

```lua
local S = {
  head = harth.style.define{ fg = "#9ece6a", bold = true },
  body = harth.style.define{ fg = "#73daca" },
  food = harth.style.define{ fg = "#f7768e", bold = true },
  border = harth.style.define{ fg = "#565f89" },
  hud = harth.style.define{ bold = true },
  help = harth.style.define{ dim = true },
}
```

`style.define` devolve um id inteiro; passe para `buffer:set(x, y, ch, id)`
ou `layout.text(str, id)`. Com a cor certa, a tela ganha vida:

```lua
board:set(model.food.x, model.food.y, "●", S.food)
-- ...
board:set(s.x, s.y, i == 1 and "█" or "▓", i == 1 and S.head or S.body)
```

E um rodapé de ajuda:

```lua
local help = layout.text(" ←↑↓→/hjkl mover · q sair", S.help)
```

Rode: agora a cobra cresce e o score sobe quando você come.
