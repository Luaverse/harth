local cmd = require("harth.cmd")
local msg = require("harth.msg")

local function fake_ctx()
  local c = { afters = {}, everys = {}, quit_called = false }
  c.after = function(ms, m) c.afters[#c.afters + 1] = { ms, m } end
  c.every = function(ms, m) c.everys[#c.everys + 1] = { ms, m } end
  c.quit = function() c.quit_called = true end
  return c
end

return function(t)
  local c1 = fake_ctx()
  cmd.quit()(c1)
  t.eq(c1.quit_called, true, "quit calls ctx.quit")

  local c2 = fake_ctx()
  cmd.tick(500)(c2)
  t.eq(c2.afters[1][1], 500, "tick schedules after ms")
  t.eq(c2.afters[1][2].type, "tick", "tick default msg")

  local c3 = fake_ctx()
  cmd.every(100, function() return msg.key("x") end)(c3)
  t.eq(c3.everys[1][1], 100, "every schedules interval")

  local batched = cmd.batch(cmd.quit(), cmd.tick(1))
  local c4 = fake_ctx()
  batched(c4)
  t.eq(c4.quit_called, true, "batch runs first")
  t.eq(#c4.afters, 1, "batch runs second")

  t.eq(cmd.run(function() return msg.key("z") end)(fake_ctx()).name, "z", "run returns fn result")

  t.eq(msg.resize(80, 24).w, 80, "resize msg")
  t.eq(msg.quit().type, "quit", "quit msg")
end
