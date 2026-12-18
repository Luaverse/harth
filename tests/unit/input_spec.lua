local input = require("harth.input")
local key = require("harth.key")

local function names(parser, bytes)
  local out = {}
  for _, m in ipairs(parser:feed(bytes)) do out[#out + 1] = m.name end
  return table.concat(out, ",")
end

return function(t)
  local p = input.new()
  t.eq(names(p, "ab"), "a,b", "plain chars")
  t.eq(names(p, "\3"), "ctrl+c", "control char")
  t.eq(names(p, "\r"), "enter", "CR is enter")
  t.eq(names(p, "\n"), "enter", "LF is enter")
  t.eq(names(p, "\127"), "backspace", "DEL is backspace")
  t.eq(names(p, "\27[A"), "up", "CSI arrow")
  t.eq(names(p, "\27OA"), "up", "SS3 arrow")
  t.eq(names(p, "\27[5~"), "pgup", "CSI tilde")
  t.eq(names(p, "\27x"), "alt+x", "alt+char")
  t.eq(names(p, " "), "space", "space")

  -- split sequences across feeds (Review Focus #1)
  t.eq(names(p, "\27"), "", "pending ESC emits nothing yet")
  t.eq(names(p, "[A"), "up", "CSI completed by next feed")
  local p2 = input.new()
  t.eq(names(p2, "\240\159"), "", "partial UTF-8 emits nothing")
  t.eq(names(p2, "\152\128"), "😀", "UTF-8 completed by next feed")

  -- flush of lone ESC
  local p3 = input.new()
  p3:feed("\27")
  local flushed = p3:flush()
  t.eq(#flushed, 1, "flush emits one msg")
  t.eq(flushed[1].name, "esc", "flush emits esc")

  -- unknown CSI is consumed, never crashes
  t.eq(names(input.new(), "\27[<0;1;2M"), "unknown", "mouse sequence consumed as unknown")

  -- key matching
  t.eq(key.matches({ type = "key", name = "ctrl+c" }, "ctrl+c"), true, "matches ctrl+c")
  t.eq(key.matches({ type = "key", name = "up" }, "ctrl+c"), false, "does not match")
  t.eq(key.text({ type = "key", name = "space" }), " ", "space text")
  t.eq(key.text({ type = "key", name = "a" }), "a", "char text")
  t.eq(key.text({ type = "key", name = "up" }), nil, "arrow has no text")
end
