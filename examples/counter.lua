-- examples/counter: the smallest harth app, a number changed with +/-.
--
-- Run it interactively with `lua examples/counter.lua`. Requiring this file
-- returns the program spec instead of running it, so tests can drive the app
-- headless with harth.test.harness.

local harth = require("harth")

local layout = harth.layout
local help = harth.components.help

local help_line = help.new{
  { keys = { "+" }, help = "increment" },
  { keys = { "-" }, help = "decrement" },
  { keys = { "q" }, help = "quit" },
}

local spec = {
  init = function()
    return { count = 0 }
  end,

  update = function(m, model)
    if m.type == "key" then
      if m.name == "+" then
        model.count = model.count + 1
      elseif m.name == "-" then
        model.count = model.count - 1
      elseif m.name == "q" then
        return model, harth.cmd.quit()
      end
    end
    return model
  end,

  view = function(model, size)
    local main = layout.text("count: " .. model.count)
    local body = layout.place(size.w, math.max(0, size.h - 1), main, "left", "top")
    return layout.place(size.w, size.h, layout.vjoin(body, help_line:view(size.w)), "left", "top")
  end,

  driver = harth.drivers.stty.new(),
}

if arg and arg[0] and arg[0]:match("counter%.lua$") then
  harth.program.new(spec):run()
end

return spec
