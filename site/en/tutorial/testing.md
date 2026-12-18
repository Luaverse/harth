# Testing without a terminal

harth ships a **harness**: a fake driver where you control input and time,
and read the screen as text. It is the differentiator for anyone writing
TUIs in Lua.

```lua
local harness = require("harth.test.harness")
local snake = require("examples.snake")

snake.random = function(n) return 1 end -- pin the food for the test

local h = harness.new({ -- width/height optional (default 80x24)
  width = 40,
  height = 16,
  init = snake.init,
  update = snake.update,
  view = snake.view,
})

h:step()                                  -- first frame
local model = h.program.model            -- you can inspect the state
local head = { x = model.snake[1].x, y = model.snake[1].y }

h:tick(120)                               -- virtual clock: fires the timer
assert(h.program.model.snake[1].x == head.x + 1)
```

The methods:

- `h:feed(bytes)` sends raw bytes; `h:key("enter")` encodes a named key;
- `h:tick(ms)` advances the virtual clock and runs a step;
- `h:resize(w, h)` changes the size;
- `h:screen()` returns the screen as text;
- `h:expect("...")` compares with the expected screen.

The real test for the game lives in `tests/unit/examples_spec.lua`:

```lua
local sh = harness.new(sized(snake, 40, 16))
sh:step()
t.eq(sh:screen():find("score: 0", 1, true) ~= nil, true, "snake score starts at 0")

sh:tick(120)
t.eq(sh.program.model.snake[1].x, head.x + 1, "snake moves right on a tick")

local m = sh.program.model
m.food = { x = m.snake[1].x + 1, y = m.snake[1].y }
sh:tick(120)
t.eq(sh.program.model.score, 1, "eating scores")
```

Run the project suite:

```sh
lua tests/run.lua
```

Every `tests/unit/*_spec.lua` returns `function(t)` and uses
`t.eq(actual, expected, name)`. No external framework.
