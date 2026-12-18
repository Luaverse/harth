# The board

Every harth screen is a **Buffer**: a grid of cells, each with a character
and a style (a color/attribute id).

```lua
local board = buffer.new(model.gw, model.gh)
board:set(model.food.x, model.food.y, "●")
for i = #model.snake, 1, -1 do
  local s = model.snake[i]
  board:set(s.x, s.y, i == 1 and "█" or "▓")
end
```

Why draw tail to head? Because `set` overwrites: drawing in reverse order
means the head is written last and stays on top if anything overlaps.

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

## What you should see

```
 snake   score: 0
╭──────────────────────────────────────────────╮
│                                              │
│                                              │
│                                              │
│                                              │
│       ▓▓█    ●                               │
│                                              │
│                                              │
│                                              │
│                                              │
│                                              │
╰──────────────────────────────────────────────╯
```

## Under the hood

- `buffer.new(gw, gh)` creates a grid of empty cells (space, style 0).
- `set(x, y, text, style)` is 1-based, advances by each character's
  **display width** and clips at the edges - no error if you write outside.
- Wide characters (CJK, emoji) take two cells: `harth.width` decides the
  width and the buffer marks the second cell as a continuation. That is why
  accents, Japanese and emoji never misalign the rest of the grid.
- The `resize` handling from the previous chapter exists so the board fits
  the screen: `gw = w - 2` (the borders).

## Exercises

- swap `▓` for `o` and see the width difference;
- draw a double border (`border = "normal"`);
- color the food red with `harth.style.define{ fg = "#f7768e" }` (the food
  chapter does it).
