# Keyboard and directions

The input parser turns bytes into key messages:
`{type = "key", name = "j"}`, `name = "up"` for arrows, `"enter"`, `"ctrl+c"`...

```lua
harth.key.matches(m, "q")   -- compare
harth.key.text(m)          -- printable text ("a", " "), nil for arrows
```

The parser is **incremental**: an arrow arrives as three bytes (`\27[A`) that
can be split across two reads from the terminal. It keeps the incomplete
piece and only emits the key when it is complete - you never deal with that.

## Mapping keys to directions

```lua
local DIRECTIONS = {
  up = { x = 0, y = -1 },
  down = { x = 0, y = 1 },
  left = { x = -1, y = 0 },
  right = { x = 1, y = 0 },
  k = { x = 0, y = -1 },
  j = { x = 0, y = 1 },
  h = { x = -1, y = 0 },
  l = { x = 1, y = 0 },
}
```

## Applying it in update

```lua
elseif m.type == "key" then
  if key.matches(m, "q") then
    return model, harth.cmd.quit()
  end
  local d = DIRECTIONS[m.name]
  local base = model.pending or model.dir
  if d and not (d.x == -base.x and d.y == -base.y) then
    model.pending = d
  end
```

Two rules:

1. the requested direction goes into `pending` and only applies on the next
   tick - so a quick tap cannot make the snake bite itself;
2. no 180° reversal: compare against the last requested direction
   (`pending`) or the current one (`dir`), never just `dir` - otherwise `↑`
   then `↓` within one tick would slip through.

## What you should see

Nothing changes on screen yet - the snake only moves in the next chapter.
But the model already records the request. In the harness:

```lua
h:feed("j"); h:step()
h.program.model.pending   -- { x = 0, y = 1 }
```

## Exercises

- wire up `w/a/s/d` too;
- show the current direction in the header (`dir.x, dir.y`).
