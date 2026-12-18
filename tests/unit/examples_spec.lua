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

  -- tasks: a complete app - add, toggle, filter, delete with confirmation,
  -- persistence and quit
  local tasks = require("examples.tasks")
  t.eq(type(tasks), "table", "tasks example is a program spec")

  local storage = os.tmpname() .. "-tasks.tsv"
  tasks.storage = storage

  local th = harness.new(sized(tasks, 60, 24))
  th:step()
  t.eq(th:screen():find("harth tasks", 1, true) ~= nil, true, "tasks header shows")
  t.eq(th:screen():find("0/0", 1, true) ~= nil, true, "tasks counter starts empty")

  th:feed("a")
  th:step()
  th:feed("comprar pao")
  th:step()
  th:feed("\r")
  th:step()
  t.eq(th:screen():find("comprar pao", 1, true) ~= nil, true, "added task appears")
  t.eq(th:screen():find("0/1", 1, true) ~= nil, true, "counter counts one task")

  th:feed(" ")
  th:step()
  t.eq(th:screen():find("[x] comprar pao", 1, true) ~= nil, true, "space toggles done")
  t.eq(th:screen():find("1/1", 1, true) ~= nil, true, "counter counts one done")

  local f = assert(io.open(storage, "r"))
  local saved = f:read("a")
  f:close()
  t.eq(saved, "1\tcomprar pao\n", "task persisted to disk")

  th:feed("zzz")
  th:step()
  t.eq(th:screen():find("[x] comprar pao", 1, true), nil, "filter hides non-matching tasks")
  th:feed("\127\127\127")
  th:step()
  t.eq(th:screen():find("[x] comprar pao", 1, true) ~= nil, true, "backspaces clear the filter")

  th:feed("d")
  th:step()
  t.eq(th:screen():find("(y/n)", 1, true) ~= nil, true, "delete asks for confirmation")
  th:feed("n")
  th:step()
  t.eq(th:screen():find("[x] comprar pao", 1, true) ~= nil, true, "n keeps the task")
  th:feed("d")
  th:step()
  th:feed("y")
  th:step()
  t.eq(th:screen():find("[x] comprar pao", 1, true), nil, "y deletes the task")

  th:feed("q")
  th:step()
  t.eq(th.program.running, false, "tasks quits on q")
  os.remove(storage)

  -- snake: the tutorial game - movement, eating, game over, restart, quit
  local snake = require("examples.snake")
  t.eq(type(snake), "table", "snake example is a program spec")
  snake.random = function(n) return 1 end

  local sh = harness.new(sized(snake, 40, 16))
  sh:step()
  t.eq(sh:screen():find("score: 0", 1, true) ~= nil, true, "snake score starts at 0")
  local head = { x = sh.program.model.snake[1].x, y = sh.program.model.snake[1].y }

  sh:tick(120)
  t.eq(sh.program.model.snake[1].x, head.x + 1, "snake moves right on a tick")

  local m = sh.program.model
  m.food = { x = m.snake[1].x + 1, y = m.snake[1].y }
  local len = #m.snake
  sh:tick(120)
  t.eq(sh.program.model.score, 1, "eating scores")
  t.eq(#sh.program.model.snake, len + 1, "eating grows")

  local wall = sh.program.model.gw
  sh.program.model.snake = { { x = wall, y = 1 } }
  sh.program.model.dir = { x = 1, y = 0 }
  sh:tick(120)
  t.eq(sh.program.model.over, true, "hitting the wall ends the game")
  t.eq(sh:screen():find("GAME OVER", 1, true) ~= nil, true, "game over shows")

  sh:key("enter")
  sh:step()
  t.eq(sh.program.model.over, false, "enter restarts")
  t.eq(sh.program.model.score, 0, "restart resets score")

  sh:feed("q")
  sh:step()
  t.eq(sh.program.running, false, "snake quits on q")
end
