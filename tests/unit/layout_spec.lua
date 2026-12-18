local layout = require("harth.layout")

return function(t)
  local s = layout.text("abc\n漢字")
  t.eq(s.w, 4, "text width is max display width")
  t.eq(s.h, 2, "text height")

  local hj = layout.hjoin(layout.text("ab"), layout.text("x\ny"))
  t.eq(hj.w, 3, "hjoin width")
  t.eq(hj.h, 2, "hjoin height")
  t.eq(hj:text(), "abx\n  y", "hjoin pads shorter block")

  local vj = layout.vjoin(layout.text("ab"), layout.text("x"))
  t.eq(vj:text(), "ab\nx", "vjoin pads to max width")

  local box = layout.box{ child = layout.text("hi"), border = "rounded" }
  t.eq(box:text(), "╭──╮\n│hi│\n╰──╯", "rounded box wraps child")

  local box2 = layout.box{ child = layout.text("hi"), border = "normal", padding = 1 }
  t.eq(box2:text(), "┌────┐\n│    │\n│ hi │\n│    │\n└────┘", "padding and normal border")

  -- buffer:text() right-trims rows, so the brief's "    \n x  \n    "
  -- expectation for place is checked row by row at full width instead.
  local placed = layout.place(4, 3, layout.text("x"), "center", "middle")
  t.eq(placed.w, 4, "place width")
  t.eq(placed.h, 3, "place height")
  t.eq(placed:row(1), "    ", "center/middle placement row 1")
  t.eq(placed:row(2), " x  ", "center/middle placement row 2")
  t.eq(placed:row(3), "    ", "center/middle placement row 3")

  t.eq(layout.place(3, 2, layout.text("ab")):text(), "ab", "place defaults to left/top")

  local long = layout.text(string.rep("漢", 5))
  t.eq(layout.wrap(long, 4):text(), "漢漢\n漢漢\n漢", "wrap never splits a wide char")
  t.eq(layout.wrap(layout.text("abcde"), 2):text(), "ab\ncd\ne", "wrap breaks exactly at width")

  t.eq(layout.truncate(layout.text("abcdef"), 3):text(), "abc", "truncate")
  t.eq(layout.truncate(layout.text("漢漢漢"), 3):text(), "漢", "truncate respects wide chars")

  -- explicit box size is honored but never shrinks below the content
  local sized = layout.box{ child = layout.text("hi"), border = "rounded", width = 6, height = 4 }
  t.eq(sized.w, 6, "box explicit width")
  t.eq(sized.h, 4, "box explicit height")
  local tiny = layout.box{ child = layout.text("hi"), border = "rounded", width = 1, height = 1 }
  t.eq(tiny.w, 4, "box width never below content")
  t.eq(tiny.h, 3, "box height never below content")
end
