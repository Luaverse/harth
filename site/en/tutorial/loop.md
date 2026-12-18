# The Elm loop

A harth app is a trio of functions:

- `init()` returns the **model** (the app state, any table) and optionally
  a **command**;
- `update(msg, model)` receives a **message** and returns the new model
  (and maybe a command);
- `view(model, size)` returns a **Buffer** - the screen.

Messages are tables. Core ones have a `type`:

```lua
{ type = "key", name = "j" }   -- a key
{ type = "resize", w = 80, h = 24 }
{ type = "quit" }
```

Commands are effects: `harth.cmd.quit()` stops the program,
`harth.cmd.every(ms, fn)` schedules periodic messages, and so on.

## The Snake model

```lua
function app.init()
  return {
    gw = 20, gh = 10,          -- board size
    dir = { x = 1, y = 0 },    -- current direction
    pending = nil,            -- direction requested by the player
    snake = { { x = 10, y = 5 }, { x = 9, y = 5 }, { x = 8, y = 5 } },
    food = { x = 15, y = 5 },
    score = 0,
  }
end
```

The head is the first element; each segment is `{x, y}`.

## Resizing

When the terminal changes size - including at startup - harth delivers
`{type = "resize", w, h}`. The board takes the whole screen except the
header (1 row), the two box borders and the help line (1):

```lua
function app.update(m, model)
  if m.type == "resize" then
    model.gw = math.max(1, m.w - 2)
    model.gh = math.max(1, m.h - 4)
  elseif m.type == "key" and m.name == "q" then
    return model, harth.cmd.quit()
  end
  return model
end
```

`update` mutates the model and returns it - harth does not demand
immutability, but never reuse the same Buffer in `view` (the program keeps
the last frame to diff; a recycled buffer would freeze the screen).
