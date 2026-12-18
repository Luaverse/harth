-- examples/teal/counter: the counter example, written in Teal.
-- Type-check with `tl check examples/teal/counter.tl`; generate with `tl gen`.

local harth = require("harth")

local help_line = harth.components.help.new({
  { keys = { "+" }, help = "increment" },
  { keys = { "-" }, help = "decrement" },
  { keys = { "q" }, help = "quit" },
})

local record Model
  count: number
end

local spec: harth.Spec<Model> = {
  init = function(): Model, harth.Cmd
    return { count = 0 }
  end,

  update = function(m: harth.Msg, model: Model): Model, harth.Cmd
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

  view = function(model: Model, size: harth.Size): harth.Buffer
    local main = harth.layout.text("count: " .. model.count, nil)
    local body = harth.layout.place(size.w, math.max(0, size.h - 1), main, "left", "top")
    return harth.layout.place(size.w, size.h, harth.layout.vjoin(body, help_line:view(size.w)), "left", "top")
  end,

  driver = harth.drivers.stty.new(nil),
}

if arg and arg[0] and arg[0]:match("counter") then
  harth.program.new(spec):run()
end

return spec
