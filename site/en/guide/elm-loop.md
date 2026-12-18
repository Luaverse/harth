# The Elm loop

A harth app is a trio of functions:

- `init()` returns the **model** (the state, any table) and, optionally, a
  **command**;
- `update(msg, model)` receives a **message** and returns the new model
  (and maybe a command);
- `view(model, size)` returns a **Buffer** - the screen.

```lua
local app = {
  init = function()
    return { n = 0 }
  end,
  update = function(m, model)
    if m.type == "key" and m.name == "+" then model.n = model.n + 1 end
    if m.type == "key" and m.name == "q" then return model, harth.cmd.quit() end
    return model
  end,
  view = function(model, size)
    return harth.layout.text("n = " .. model.n)
  end,
  driver = harth.drivers.stty.new(),
}
```

## Messages

Core messages carry a `type`:

```lua
{ type = "key", name = "j" }        -- a key
{ type = "resize", w = 80, h = 24 } -- terminal resized
{ type = "quit" }                  -- stop
```

Your own messages are any value your `update` understands - that is how
timers and I/O results come back into the loop.

## Commands

Commands are effects run by the loop:

```lua
harth.cmd.quit()            -- stop the program
harth.cmd.tick(500)          -- deliver {type="tick"} after 500ms
harth.cmd.every(120, fn)     -- deliver fn() every 120ms
harth.cmd.batch(a, b)        -- run several
harth.cmd.run(fn)            -- run fn() and deliver its result as a msg
```

## Lifecycle

- `program.new(spec)` runs `init` immediately.
- The first `step()` switches the terminal into raw mode and the alternate
  screen.
- On exit (quit, EOF or error) the terminal is restored - even when
  `update` or `view` raises.
- `program.new(spec):run()` is `while step() do end`; in tests use the
  [harness](/en/guide/testing), which steps for you.
