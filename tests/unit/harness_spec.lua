local harness = require("harth.test.harness")
local layout = require("harth.layout")
local cmd = require("harth.cmd")

return function(t)
  local h = harness.new{
    width = 10,
    height = 3,
    init = function() return { n = 0 } end,
    update = function(m, model)
      if m.type == "key" and m.name == "+" then model.n = model.n + 1 end
      return model
    end,
    view = function(model) return layout.text("n=" .. model.n) end,
  }

  h:step()
  t.eq(h:screen(), "n=0", "initial screen")

  h:feed("+")
  h:step()
  t.eq(h:screen(), "n=1", "after feed")

  h:key("+")
  h:step()
  t.eq(h:screen(), "n=2", "key helper encodes bytes")

  h:resize(4, 2)
  h:step()
  t.eq(h:screen(), "n=2", "screen survives resize")

  h:expect("n=2")
  local ok, err = pcall(function() h:expect("n=3") end)
  t.eq(ok, false, "expect raises on mismatch")
  t.eq(tostring(err):find("n=3", 1, true) ~= nil, true, "expect error shows expected")
  t.eq(tostring(err):find("n=2", 1, true) ~= nil, true, "expect error shows actual")

  t.eq(h:write_log():find("\27[?1049h", 1, true) ~= nil, true, "write log has alt screen")

  -- named keys and ctrl+<letter> encode to the bytes the parser names
  local seen = {}
  local h2 = harness.new{
    init = function() return {} end,
    update = function(m)
      if m.type == "key" then seen[#seen + 1] = m.name end
      return m
    end,
    view = function() return layout.text("k") end,
  }
  h2:step()
  h2:key("enter")
  h2:key("ctrl+c")
  h2:key("up")
  h2:step(3)
  t.eq(table.concat(seen, ","), "enter,ctrl+c,up", "named keys encode")
  t.eq(pcall(function() h2:key("nope") end), false, "unknown key name errors")

  -- tick advances the virtual clock, firing timers that come due
  local fired = 0
  local h3 = harness.new{
    init = function() return {}, cmd.tick(50) end,
    update = function(m)
      if m.type == "tick" then fired = fired + 1 end
      return m
    end,
    view = function() return layout.text("t") end,
  }
  h3:step()
  t.eq(fired, 0, "timer not fired yet")
  h3:tick(50)
  t.eq(fired, 1, "tick fires due timer")

  -- width/height default to 80x24 and spec.driver is ignored
  local got_size
  local h4 = harness.new{
    driver = setmetatable({}, { __index = function() error("spec driver used") end }),
    init = function() return {} end,
    update = function(m, model) return model end,
    view = function(_, size) got_size = size return layout.text("x") end,
  }
  h4:step()
  t.eq(got_size.w, 80, "default width")
  t.eq(got_size.h, 24, "default height")
end
