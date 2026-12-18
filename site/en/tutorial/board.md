# The board

Every harth screen is a **Buffer**: a grid of cells, each with a character
and a style.

```lua
local board = buffer.new(model.gw, model.gh)
board:set(model.food.x, model.food.y, "●")
for i = #model.snake, 1, -1 do
  local s = model.snake[i]
  board:set(s.x, s.y, i == 1 and "█" or "▓")
end
```

We draw from tail to head so the head ends up on top if anything overlaps.
`set` is 1-based and clips at the buffer edges without erroring.

## Composing the screen

```lua
function app.view(model, size)
  local board = buffer.new(model.gw, model.gh)
  -- ... draw ...

  local header = layout.text((" snake   score: %d"):format(model.score))
  local box = layout.box{ child = board, border = "rounded" }
  return layout.place(size.w, size.h, layout.vjoin(header, box), "left", "top")
end
```

- `layout.text` turns text into a Buffer;
- `layout.box` wraps a Buffer with a border;
- `layout.vjoin` stacks vertically;
- `layout.place` positions the result within the screen size.

Run it and see the snake sitting on the board - not moving yet.
