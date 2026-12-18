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

The `y * stride + x` index is just a way to key a cell with a single number.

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

`style.define` returns an integer id; pass it to `buffer:set(x, y, ch, id)`
or `layout.text(str, id)`. With the right colors the screen comes alive:

```lua
board:set(model.food.x, model.food.y, "●", S.food)
-- ...
board:set(s.x, s.y, i == 1 and "█" or "▓", i == 1 and S.head or S.body)
```

And a help footer:

```lua
local help = layout.text(" ←↑↓→/hjkl move · q quit", S.help)
```

Run it: the snake now grows and the score goes up when you eat.
