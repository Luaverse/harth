# Game over and restart

## Collisions

Before moving, compute the new head and test:

```lua
local head = model.snake[1]
local nx, ny = head.x + model.dir.x, head.y + model.dir.y
if nx < 1 or nx > model.gw or ny < 1 or ny > model.gh then
  model.over = true
  return model
end
for _, s in ipairs(model.snake) do
  if s.x == nx and s.y == ny then
    model.over = true
    return model
  end
end
```

Walls: left the board. Body: the new head coincides with a segment. The check
also flags the tail that was about to move away on the same tick - we left it
like that on purpose; refining it (skip the last segment when not eating) is
an exercise.

## The game over screen

After drawing the board, write over it:

```lua
if model.over then
  local text = (" GAME OVER  score: %d "):format(model.score)
  local x = math.max(1, math.floor((model.gw - width.string(text)) / 2) + 1)
  local y = math.max(1, math.floor(model.gh / 2))
  board:set(x, y, text, S.over)
end
```

`width.string` measures display width (accents and CJK count correctly) -
the same math harth uses to draw.

## Restart

```lua
local function reset(model)
  local cx = math.max(3, math.floor(model.gw / 2))
  local cy = math.max(2, math.floor(model.gh / 2))
  model.snake = {
    { x = cx, y = cy },
    { x = cx - 1, y = cy },
    { x = cx - 2, y = cy },
  }
  model.dir = { x = 1, y = 0 }
  model.pending = nil
  model.score = 0
  model.over = false
  place_food(model)
end
```

In update:

```lua
if key.matches(m, "enter") and model.over then
  reset(model)
  return model
end
```

And the tick ignores the game once it is over:
`if m.type == "tick" and not model.over then`.

Important detail: `reset` does **not** create a new timer. The `every` was
created once in `init`; recreating it on every restart would make the snake
move faster and faster.

## What you should see

After hitting the wall:

```
 snake   score: 0
╭──────────────────────────────────────────────╮
│  ●                                          █│
│                                              │
│             GAME OVER  score: 0              │
│                                              │
╰──────────────────────────────────────────────╯
 ←↑↓→/hjkl move · enter restart · q quit
```

`enter` restarts, `q` quits.

## Exercises

- skip the tail in the collision check when the snake did not eat;
- show a high score (kept in a file - see `examples/tasks.lua` for
  persistence through a command).
