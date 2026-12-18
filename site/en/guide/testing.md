# Testing

harth was built to be tested without a terminal. The harness is a fake
driver where you control input and the clock, and read the screen as text.

```lua
local harness = require("harth.test.harness")

local h = harness.new({
  width = 40,  -- optional (default 80)
  height = 12, -- optional (default 24)
  init = function() return { n = 0 } end,
  update = function(m, model)
    if m.type == "key" and m.name == "+" then model.n = model.n + 1 end
    return model
  end,
  view = function(model) return harth.layout.text("n=" .. model.n) end,
})

h:step()          -- run one loop iteration
h:feed("+")       -- raw bytes
h:key("enter")    -- shorthand for a named key
h:tick(120)       -- advance the virtual clock and run one step
h:resize(50, 20)  -- resize the fake terminal
h:screen()        -- the screen as text
h:expect("n=1")   -- assert the screen
h:write_log()     -- everything written to the terminal
h.program.model   -- the model, for inspection
```

## The harth suite

```sh
lua tests/run.lua
```

Every `tests/unit/*_spec.lua` returns `function(t)` and asserts with
`t.eq(actual, expected, name)`. No external framework. A real UI test lives
in `tests/unit/examples_spec.lua`, driving the example apps - including
Snake - with keys and checking the screen.
