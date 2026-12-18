local buffer = require("harth.buffer")
local render = require("harth.render")
local style = require("harth.style")

return function(t)
  local a = buffer.new(3, 2)
  a:set(1, 1, "abc", style.none)
  a:set(1, 2, "def", style.none)

  t.eq(render.diff(a:clone(), a), "", "identical frame emits nothing")

  local b = a:clone()
  b:set(2, 1, "X", style.none)
  t.eq(render.diff(a, b), "\27[1;2HX", "single changed cell: move + char")

  local c = a:clone()
  c:set(1, 2, "zzz", style.none)
  t.eq(render.diff(a, c), "\27[2;1Hzzz", "changed row rewritten from first change")

  local d = a:clone()
  d:set(1, 1, "a", style.define({ bold = true }))
  t.eq(render.diff(a, d), "\27[1;1H\27[1ma\27[0m", "style change emits SGR run")

  t.eq(render.diff(nil, a), render.full(a), "nil old = full paint")
end
