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

Por que não sortear `x` e `y` direto? Porque a comida poderia cair em cima da
cobra. Listando as células livres, qualquer sorteio cai num lugar válido.
O índice `y * stride + x` é só uma forma de guardar uma célula como um número
único (`stride = gw + 2` evita colisão entre linhas).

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
  hud = harth.style.define{ bold = true },
}
```

`style.define` devolve um id inteiro; passe para `buffer:set(x, y, ch, id)` ou
`layout.text(str, id)`. Comparar ids é barato (o renderer compara id por id
para saber o que mudou), e o mesmo estilo definido duas vezes devolve o mesmo
id.

```lua
board:set(model.food.x, model.food.y, "●", S.food)
board:set(s.x, s.y, i == 1 and "█" or "▓", i == 1 and S.head or S.body)
local header = layout.text((" snake   score: %d"):format(model.score), S.hud)
```

O perfil de cor vem do terminal (truecolor se ele suporta, senão 256/16).

## O que você deve ver

O score subindo e a cobra maior depois de comer:

```
 snake   score: 1
╭──────────────────────────────────────────────╮
│                                              │
│                                              │
│                                              │
│                                              │
│       ▓▓▓█                                   │
│                                              │
│                                              │
│●                                             │
╰──────────────────────────────────────────────╯
 ←↑↓→/hjkl mover · q sair
```

## Exercícios

- pinte o fundo da linha selecionada (não há seleção ainda - bom pretexto);
- faça a comida piscar alternando dois estilos a cada tick.
