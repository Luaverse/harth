# Food, growth and style

## Food in a free cell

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

Why not roll `x` and `y` directly? Because the food could land on the snake.
By listing free cells, any roll lands somewhere valid. The `y * stride + x`
index is just a way to key a cell with one number (`stride = gw + 2` avoids
collisions between rows).

## Grow and score

On a tick, instead of always dropping the tail:

```lua
table.insert(model.snake, 1, { x = nx, y = ny })
if model.food and model.food.x == nx and model.food.y == ny then
  model.score = model.score + 1
  place_food(model)
else
  table.remove(model.snake)
end
```

Ate: keep the tail (grow) and replace the food. Otherwise: drop it.

## Style

Styles are interned and rendered as ANSI:

```lua
local S = {
  head = harth.style.define{ fg = "#9ece6a", bold = true },
  body = harth.style.define{ fg = "#73daca" },
  food = harth.style.define{ fg = "#f7768e", bold = true },
  hud = harth.style.define{ bold = true },
}
```

`style.define` returns an integer id; pass it to `buffer:set(x, y, ch, id)` or
`layout.text(str, id)`. Comparing ids is cheap (the renderer compares id by id
to know what changed), and defining the same style twice returns the same id.

```lua
board:set(model.food.x, model.food.y, "●", S.food)
board:set(s.x, s.y, i == 1 and "█" or "▓", i == 1 and S.head or S.body)
local header = layout.text((" snake   score: %d"):format(model.score), S.hud)
```

The color profile comes from the terminal (truecolor when supported, else
256/16).

## What you should see

The score going up and the snake longer after eating:

```
 snake   score: 1
╭──────────────────────────────────────────────╮
│                                              │
│                                              │
│       ▓▓▓█                                   │
│                                              │
│●                                             │
╰──────────────────────────────────────────────╯
 ←↑↓→/hjkl move · q quit
```

## Exercises

- paint the background of the selected row (there is no selection yet - a
  good excuse);
- make the food blink by alternating two styles on each tick.
