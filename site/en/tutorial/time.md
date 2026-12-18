# Time: the snake moves

## Timers

harth does not need threads to animate: `cmd.every(ms, fn)` schedules a
message every interval. In `init`:

```lua
local TICK_MS = 120

function app.init()
  local model = { --[[ ... the model ... ]] }
  return model, harth.cmd.every(TICK_MS, function()
    return { type = "tick" }
  end)
end
```

The command is executed by the loop; every 120 ms a `tick` arrives in
`update`.

## Moving

```lua
elseif m.type == "tick" then
  if model.pending then
    model.dir = model.pending
    model.pending = nil
  end
  local head = model.snake[1]
  table.insert(model.snake, 1, { x = head.x + model.dir.x, y = head.y + model.dir.y })
  table.remove(model.snake)
end
```

Each tick: apply the pending direction, insert the new head at the front and
drop the tail. The snake keeps its length.

Run it: it moves on its own in the current direction. It still goes through
walls and does not grow - the next chapters take care of that.
