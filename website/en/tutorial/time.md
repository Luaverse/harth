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

Note that `init` returns **two** values: the model and the command. The loop
keeps the timers and keeps delivering them even if update replaces the whole
model - they live in the program, not the model.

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

Order matters: apply the **pending** direction first, compute the new head
from the current head, insert at the front and drop the tail. The snake keeps
its length.

## What you should see

The snake moving right by itself, one character per tick:

```
 snake   score: 0
╭──────────────────────────────────────────────╮
│                                              │
│                                              │
│                                              │
│        ▓▓█   ●                               │
│                                              │
╰──────────────────────────────────────────────╯
```

## Under the hood

- The read driver waits at most 100 ms for bytes; when the read times out,
  the loop uses the moment to check timers and resize. That is why animation
  works even when you type nothing.
- If the terminal stalls (say, a slow command inside `update`), the timer
  does not burst: `every` reschedules from its due time and skips late
  ticks.
- The snake still goes through walls: the buffer clips writes outside the
  grid, but the model keeps moving. The game over chapter fixes that.

## Exercises

- set `TICK_MS` to 300, then 50;
- add a pause on `p` (an `if model.paused then return end` in the tick).
