local viewport = require("harth.components.viewport")
local layout = require("harth.layout")
local msg = require("harth.msg")

return function(t)
  local vp = viewport.new{ width = 3, height = 2 }
  local content = layout.text("l1\nl2\nl3\nl4")
  local state = { y = 1, content = content }

  t.eq(vp:view(state):text(), "l1\nl2", "initial window")

  state = vp:update(msg.key("down"), state)
  t.eq(state.y, 2, "down scrolls")

  vp:update(msg.key("pgdn"), state)
  t.eq(state.y, 3, "pgdn clamps to last window start")

  vp:update(msg.key("end"), state)
  t.eq(state.y, 3, "end clamps")

  vp:update(msg.key("home"), state)
  t.eq(state.y, 1, "home returns")

  local narrow = viewport.new{ width = 0, height = 0 }
  local empty = narrow:view({ y = 1, content = content })
  t.eq(empty.w, 0, "zero-size viewport has zero width")
  t.eq(empty.h, 0, "zero-size viewport has zero height")
end
