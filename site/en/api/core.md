# Core: program, cmd, msg

## `harth.program`

### `program.new(spec) -> Program`

```lua
local p = harth.program.new({
  init = function() return model, cmd end,             -- cmd optional
  update = function(msg, model) return model, cmd end, -- cmd optional
  view = function(model, size) return buffer end,      -- size = { w, h }
  driver = driver,                                    -- required
})
```

`init` runs immediately.

### Methods

- `Program:step() -> boolean` - one loop iteration; `false` when finished.
- `Program:run()` - `while step() do end`, restoring the terminal on any
  exit (errors included, and they are rethrown).
- `Program:send(msg)` - queue a message from outside.
- `Program:quit()` - queue the quit message.

The terminal is prepared on the first `step()` (raw mode + alternate
screen) and restored exactly once at the end.

## `harth.cmd`

A **Cmd** is `function(ctx) -> Msg | {Msg} | nil`, where `ctx` is
`{ after(ms, msg), every(ms, msg), quit() }`.

```lua
cmd.quit()          -- stop
cmd.tick(500)       -- {type="tick"} after 500ms
cmd.tick(500, fn)    -- fn() after 500ms
cmd.every(120, fn)   -- fn() every 120ms
cmd.batch(a, b)      -- run in order
cmd.run(fn)         -- run fn() and deliver its result
```

## `harth.msg`

```lua
msg.key("j")        -- { type = "key", name = "j" }
msg.resize(80, 24)  -- { type = "resize", w = 80, h = 24 }
msg.quit()          -- { type = "quit" }
```
