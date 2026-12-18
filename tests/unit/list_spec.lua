local list = require("harth.components.list")
local msg = require("harth.msg")
local style = require("harth.style")

return function(t)
  local l = list.new{
    items = { "alpha", "beta", "gamma" },
    delegate = function(item, i, selected) return (selected and "> " or "  ") .. item end,
    width = 10,
    height = 2,
  }
  local state = { filter = "", cursor = 1, offset = 0 }

  t.eq(l:view(state):text(), "> alpha\n  beta", "initial window")

  state = l:update(msg.key("down"), state)
  t.eq(state.cursor, 2, "down moves cursor")

  local entered = { type = "key", name = "enter" }
  local _, handled, event = l:update(entered, state)
  t.eq(event.type, "choose", "enter emits choose")
  t.eq(event.item, "beta", "choose carries item")

  state = l:update(msg.key("g"), state)
  t.eq(state.filter, "g", "typing filters")
  t.eq(state.cursor, 1, "cursor resets on filter change")
  t.eq(l:view(state):text(), "> gamma", "filtered view")

  state = l:update(msg.key("backspace"), state)
  t.eq(state.filter, "", "backspace removes filter char")

  -- view geometry and selection styling
  state = { filter = "", cursor = 1, offset = 0 }
  local view = l:view(state)
  t.eq(view.w, 10, "view width")
  t.eq(view.h, 2, "view height")
  local reverse = style.define{ reverse = true }
  t.eq(view.rows[1][1].style, reverse, "selected row is reversed")
  t.eq(view.rows[2][1].style, style.none, "unselected row keeps its style")

  -- k/j move like up/down
  state = l:update(msg.key("j"), state)
  t.eq(state.cursor, 2, "j moves down")
  state = l:update(msg.key("k"), state)
  t.eq(state.cursor, 1, "k moves up")

  -- pagination keeps the cursor visible
  local p = list.new{
    items = { "one", "two", "three", "four", "five" },
    delegate = function(item, i, selected) return (selected and "* " or "  ") .. item end,
    width = 10,
    height = 2,
  }
  local ps = { filter = "", cursor = 1, offset = 0 }
  ps = p:update(msg.key("down"), ps)
  ps = p:update(msg.key("down"), ps)
  t.eq(ps.cursor, 3, "cursor moves past the window")
  t.eq(ps.offset, 1, "offset follows the cursor")
  t.eq(p:view(ps):text(), "  two\n* three", "scrolled window")

  ps = p:update(msg.key("pgdn"), ps)
  t.eq(ps.cursor, 5, "pgdn moves a page")
  t.eq(ps.offset, 3, "pgdn scrolls a page")
  t.eq(ps.cursor > ps.offset and ps.cursor <= ps.offset + 2, true, "cursor stays visible")

  ps = p:update(msg.key("pgup"), ps)
  t.eq(ps.cursor, 3, "pgup moves back a page")
  t.eq(ps.cursor > ps.offset and ps.cursor <= ps.offset + 2, true, "cursor stays visible after pgup")

  -- default filter: case-insensitive subsequence, original order
  local f = list.new{ items = { "Alpha", "beta", "Gamma", "delta" }, width = 10, height = 4 }
  t.eq(
    f:view({ filter = "gm", cursor = 1, offset = 0 }):text(),
    "Gamma",
    "default filter is a case-insensitive subsequence"
  )
  t.eq(
    f:view({ filter = "ta", cursor = 1, offset = 0 }):text(),
    "beta\ndelta",
    "filter preserves the original order"
  )

  -- custom filter
  local c = list.new{
    items = { "aa", "bb", "cc" },
    filter = function(items, text)
      local out = {}
      for i = 1, #items do
        if items[i]:sub(1, 1) == text then out[#out + 1] = items[i] end
      end
      return out
    end,
    width = 5,
    height = 2,
  }
  t.eq(c:view({ filter = "b", cursor = 1, offset = 0 }):text(), "bb", "custom filter is used")

  -- delegate receives the row index and the selected flag
  local seen = {}
  local d = list.new{
    items = { "x", "y" },
    delegate = function(item, i, selected)
      seen[#seen + 1] = { item = item, index = i, selected = selected }
      return item
    end,
    width = 4,
    height = 2,
  }
  d:view({ filter = "", cursor = 2, offset = 0 })
  t.eq(seen[1].index, 1, "delegate gets the first row index")
  t.eq(seen[1].selected, false, "delegate first row is not selected")
  t.eq(seen[2].index, 2, "delegate gets the second row index")
  t.eq(seen[2].selected, true, "delegate second row is selected")

  -- choose carries the index in the filtered list
  local el = list.new{ items = { "a", "b", "c" }, width = 4, height = 3 }
  local _, _, ev = el:update(msg.key("enter"), { filter = "b", cursor = 1, offset = 0 })
  t.eq(ev.item, "b", "choose carries the filtered item")
  t.eq(ev.index, 1, "choose carries the filtered index")

  -- empty list, unhandled keys, empty backspace
  local empty = list.new{ items = {}, width = 4, height = 2 }
  local es = { filter = "", cursor = 1, offset = 0 }
  local _, ehandled, eevent = empty:update(msg.key("enter"), es)
  t.eq(ehandled, true, "enter is handled on an empty list")
  t.eq(eevent, nil, "empty list emits no event")

  local _, uhandled = l:update(msg.key("f1"), state)
  t.eq(uhandled, false, "unknown key is not handled")

  state = l:update(msg.key("backspace"), state)
  t.eq(state.filter, "", "backspace on an empty filter is a no-op")

  -- utf-8 filter editing
  state = l:update(msg.key("é"), state)
  t.eq(state.filter, "é", "multibyte text joins the filter")
  state = l:update(msg.key("backspace"), state)
  t.eq(state.filter, "", "backspace removes the whole multibyte char")

  -- clipping
  local narrow = list.new{ items = { "abcdef" }, width = 3, height = 1 }
  t.eq(narrow:view({ filter = "", cursor = 1, offset = 0 }):text(), "abc", "rows clip to the width")
  local wide = list.new{ items = { "漢字" }, width = 3, height = 1 }
  t.eq(wide:view({ filter = "", cursor = 1, offset = 0 }):text(), "漢", "wide chars clip whole")

  -- default delegate renders the string form
  local plain = list.new{ items = { 42, true }, width = 6, height = 2 }
  t.eq(
    plain:view({ filter = "", cursor = 1, offset = 0 }):text(),
    "42\ntrue",
    "default delegate uses tostring"
  )

  -- an out-of-range offset still shows the cursor
  t.eq(
    l:view({ filter = "", cursor = 1, offset = 99 }):text(),
    "> alpha\n  beta",
    "offset clamps to keep the cursor visible"
  )
end
