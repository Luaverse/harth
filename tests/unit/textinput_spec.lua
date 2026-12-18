local textinput = require("harth.components.textinput")
local msg = require("harth.msg")

return function(t)
  local ti = textinput.new{ width = 5 }
  local state = { value = "", cursor = 1 }

  state = ti:update(msg.key("a"), state)
  state = ti:update(msg.key("b"), state)
  t.eq(state.value, "ab", "typing")
  t.eq(state.cursor, 3, "cursor after typing")

  state = ti:update(msg.key("left"), state)
  t.eq(state.cursor, 2, "left moves one byte")
  state = ti:update(msg.key("backspace"), state)
  t.eq(state.value, "b", "backspace deletes before cursor")

  state = { value = "漢a", cursor = 4 }
  ti:update(msg.key("left"), state)
  t.eq(state.cursor, 1, "left jumps over a whole UTF-8 char")

  state = { value = "abcdef", cursor = 7 }
  local view = ti:view(state)
  t.eq(view.w, 5, "view width")
  t.eq(view.h, 1, "view height")
  t.eq(view:text():find("f", 1, true) ~= nil, true, "cursor visible after horizontal scroll")

  local empty = textinput.new{ width = 4, placeholder = "hi" }
  t.eq(empty:view({ value = "", cursor = 1 }):text(), "hi", "placeholder")

  -- delete removes the character under the cursor
  state = { value = "ab", cursor = 1 }
  ti:update(msg.key("delete"), state)
  t.eq(state.value, "b", "delete removes at cursor")
  t.eq(state.cursor, 1, "delete keeps the cursor")

  -- home / end / right
  state = { value = "abc", cursor = 2 }
  ti:update(msg.key("end"), state)
  t.eq(state.cursor, 4, "end moves past the last byte")
  ti:update(msg.key("home"), state)
  t.eq(state.cursor, 1, "home moves to the start")
  ti:update(msg.key("right"), state)
  t.eq(state.cursor, 2, "right moves one byte")

  -- backspace deletes a whole multi-byte character
  state = { value = "a漢", cursor = 5 }
  ti:update(msg.key("backspace"), state)
  t.eq(state.value, "a", "backspace deletes the whole previous char")
  t.eq(state.cursor, 2, "backspace lands on the char start")

  -- space is printable text
  state = { value = "", cursor = 1 }
  ti:update(msg.key("space"), state)
  t.eq(state.value, " ", "space types a space")

  -- unhandled keys leave the state alone
  state = { value = "x", cursor = 2 }
  local _, handled = ti:update(msg.key("f1"), state)
  t.eq(handled, false, "unknown key is not handled")
  t.eq(state.value, "x", "unknown key leaves the value")
end
