local buffer = require("harth.buffer")
local style = require("harth.style")

return function(t)
  local b = buffer.new(5, 2)
  b:set(1, 1, "abc", style.none)
  t.eq(b:text(), "abc", "ascii write, trailing spaces trimmed")

  b:set(4, 1, "漢", style.none)
  t.eq(b.rows[1][4].ch, "漢", "wide char in first cell")
  t.eq(b.rows[1][5].ch, "", "continuation cell")

  b:set(1, 2, "xy", style.none)
  t.eq(b:text(), "abc漢\nxy", "multi row")

  b:set(4, 2, "zzz", style.none) -- clips at width 5
  t.eq(b.rows[2][4].ch, "z", "clipped write")
  t.eq(b.rows[2][5].ch, "z", "clipped write 2")

  local s = style.define({ bold = true })
  local c = buffer.new(2, 1)
  c:set(1, 1, "hi", s)
  t.eq(c:row(1), "\27[1mhi\27[0m", "row renders SGR runs")

  local d = c:clone()
  t.eq(c:equal(d), true, "clone equal")
  d:set(1, 1, "x", style.none)
  t.eq(c:equal(d), false, "differs after change")

  c:resize(1, 1)
  t.eq(c.w, 1, "resize w")
  t.eq(c.rows[1][1].ch, "h", "resize keeps content")

  -- control characters are ignored, they neither render nor advance
  local e = buffer.new(3, 1)
  e:set(1, 1, "a\t\nb", style.none)
  t.eq(e:text(), "ab", "control chars ignored")

  -- zero-width codepoints join the previous cell instead of taking a column
  local f = buffer.new(3, 1)
  f:set(1, 1, "e\204\129", style.none)
  t.eq(f.rows[1][1].ch, "e\204\129", "combining mark appended to previous cell")
  t.eq(f.rows[1][2].ch, " ", "combining mark takes no column")

  -- an invalid byte is one column holding the raw byte
  local g = buffer.new(2, 1)
  g:set(1, 1, "\255x", style.none)
  t.eq(g.rows[1][1].ch, "\255", "invalid byte kept raw")
  t.eq(g.rows[1][2].ch, "x", "invalid byte advances one column")

  -- a wide char that would straddle the right edge is clipped
  local h = buffer.new(2, 1)
  h:set(2, 1, "漢", style.none)
  t.eq(h.rows[1][2].ch, " ", "straddling wide char clipped")

  -- writes outside the grid are ignored
  h:set(1, 2, "x", style.none)
  t.eq(h.rows[2], nil, "row outside grid ignored")

  -- fill covers the clipped rectangle and carries the style
  local filled = buffer.new(4, 2)
  local s2 = style.define({ underline = true })
  filled:fill(2, 1, 2, 2, "#", s2)
  t.eq(filled:text(), " ##\n ##", "fill rectangle")
  t.eq(filled.rows[2][3].style, s2, "fill carries style")

  -- resize grows with blank cells and keeps the top-left content
  filled:resize(6, 3)
  t.eq(filled.w, 6, "resize grow w")
  t.eq(filled.h, 3, "resize grow h")
  t.eq(filled.rows[3][6].ch, " ", "grown cells blank")
  t.eq(filled.rows[1][2].ch, "#", "grow keeps content")

  t.eq(filled:equal(buffer.new(6, 3)), false, "equal false on content")
  t.eq(buffer.new(1, 1):equal(buffer.new(2, 1)), false, "equal false on size")
end
