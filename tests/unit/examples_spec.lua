local harness = require("harth.test.harness")

local function lines(s)
  local out = {}
  for line in (s .. "\n"):gmatch("(.-)\n") do out[#out + 1] = line end
  return out
end

-- harness.new reads width/height from the spec, so hand it a sized copy.
local function sized(spec, width, height)
  local copy = {}
  for k, v in pairs(spec) do copy[k] = v end
  copy.width, copy.height = width, height
  return copy
end

return function(t)
  -- counter: +/- change a number, the help line sits at the bottom, q quits
  local counter = require("examples.counter")
  t.eq(type(counter), "table", "counter example is a program spec")

  local h = harness.new(counter)
  h:step()
  local screen = lines(h:screen())
  t.eq(screen[1], "count: 0", "counter starts at 0")
  t.eq(screen[#screen], "+ increment • - decrement • q quit", "counter help line at the bottom")

  h:feed("+")
  h:step()
  t.eq(lines(h:screen())[1], "count: 1", "counter increments on +")

  h:feed("-")
  h:step()
  t.eq(lines(h:screen())[1], "count: 0", "counter decrements on -")

  h:feed("q")
  h:step()
  t.eq(h.program.running, false, "counter quits on q")
  t.eq(
    h:write_log():find("\27[?1049l", 1, true) ~= nil,
    true,
    "counter restores the terminal on quit"
  )

  -- filter-list: typed text narrows the project list, pgdn scrolls the notes
  local filter_list = require("examples.filter-list")
  t.eq(type(filter_list), "table", "filter-list example is a program spec")

  local fh = harness.new(sized(filter_list, 40, 8))
  fh:step()
  t.eq(
    fh:screen():find("luarocks", 1, true) ~= nil,
    true,
    "filter-list shows every project before filtering"
  )
  t.eq(
    fh:screen():find("Up/down", 1, true),
    nil,
    "notes pane starts at the top"
  )

  fh:feed("ha")
  fh:step()
  t.eq(
    fh:screen():find("luarocks", 1, true),
    nil,
    "typing filters non-matching projects out"
  )
  t.eq(
    fh:screen():find("harth-native", 1, true) ~= nil,
    true,
    "typing keeps matching projects"
  )

  fh:feed("\27[6~") -- pgdn
  fh:step()
  t.eq(
    fh:screen():find("Up/down", 1, true) ~= nil,
    true,
    "pgdn scrolls the notes pane"
  )

  fh:feed("q")
  fh:step()
  t.eq(fh.program.running, false, "filter-list quits on q")
end
