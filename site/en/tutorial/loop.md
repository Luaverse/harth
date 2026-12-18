# The Elm loop

A harth app is a trio of functions:

- `init()` returns the **model** (the app state, any table) and optionally
  a **command**;
- `update(msg, model)` receives a **message** and returns the new model
  (and maybe a command);
- `view(model, size)` returns a **Buffer** - the screen.

harth does not impose a model shape: it is your table. What it does impose is
the flow: **every state change goes through update**, and every side effect
enters as a **command**.

## Messages and commands

Messages are tables. Core ones carry a `type`:

```lua
{ type = "key", name = "j" }   -- a key
{ type = "resize", w = 80, h = 24 }
{ type = "quit" }
```

Commands are effects the loop runs: `harth.cmd.quit()` stops,
`harth.cmd.every(ms, fn)` schedules periodic messages, `harth.cmd.run(fn)`
runs a function and delivers its result as a message. You will use `every`
in the time chapter.

## The Snake model

```lua
function app.init()
  return {
    gw = 20, gh = 10,          -- board size (cells)
    dir = { x = 1, y = 0 },    -- current direction
    pending = nil,            -- direction requested by the player
    snake = { { x = 10, y = 5 }, { x = 9, y = 5 }, { x = 8, y = 5 } },
    food = { x = 15, y = 5 },
    score = 0,
  }
end
```

The head is the first element; each segment is `{x, y}`.

Two fields deserve attention:

- `dir` is what the snake **is** doing; `pending` is what the player
  **asked**. Separating them keeps two fast taps between ticks from making
  the snake bite itself.
- `gw`/`gh` live in the model (not just in the view) because update needs
  them to detect walls.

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

`math.max(1, ...)` protects against tiny terminals - a negative width would
break `buffer.new`.

`update` mutates the model and returns it - harth does not demand
immutability. But never reuse the same Buffer in `view`: the program keeps
the last frame to diff, and a recycled buffer would freeze the screen.

## Exercises

- add `speed` to the model and use it in the timer later;
- make `r` reset the model to its initial state (hint: extract a
  `new_model()` function used by both `init` and the reset).
