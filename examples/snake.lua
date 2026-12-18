-- examples/snake: the mini game built in the tutorial.
-- Arrows or hjkl steer, enter restarts after game over, q quits.
--
-- Requiring this file returns the program spec; `snake.random` is the
-- random source used to place food (tests pin it).

local harth = require("harth")

local layout = harth.layout
local key = harth.key
local buffer = harth.buffer
local width = harth.width

local snake = {}

snake.random = math.random -- injectable so tests can pin the food cell

local TICK_MS = 120

local S = {
  head = harth.style.define{ fg = "#9ece6a", bold = true },
  body = harth.style.define{ fg = "#73daca" },
  food = harth.style.define{ fg = "#f7768e", bold = true },
  border = harth.style.define{ fg = "#565f89" },
  hud = harth.style.define{ bold = true },
  over = harth.style.define{ fg = "#f7768e", bold = true },
  help = harth.style.define{ dim = true },
}

local DIRECTIONS = {
  up = { x = 0, y = -1 },
  down = { x = 0, y = 1 },
  left = { x = -1, y = 0 },
  right = { x = 1, y = 0 },
  k = { x = 0, y = -1 },
  j = { x = 0, y = 1 },
  h = { x = -1, y = 0 },
  l = { x = 1, y = 0 },
}

local function place_food(model)
  local taken = {}
  local stride = model.gw + 2
  for _, s in ipairs(model.snake) do taken[s.y * stride + s.x] = true end
  local free = {}
  for y = 1, model.gh do
    for x = 1, model.gw do
      if not taken[y * stride + x] then free[#free + 1] = { x = x, y = y } end
    end
  end
  if #free == 0 then
    model.food = nil
    return
  end
  model.food = free[snake.random(#free)]
end

local function reset(model)
  local cx = math.max(3, math.floor(model.gw / 2))
  local cy = math.max(2, math.floor(model.gh / 2))
  model.snake = {
    { x = cx, y = cy },
    { x = cx - 1, y = cy },
    { x = cx - 2, y = cy },
  }
  model.dir = { x = 1, y = 0 }
  model.pending = nil
  model.score = 0
  model.over = false
  place_food(model)
end

function snake.init()
  local model = { gw = 20, gh = 10 }
  reset(model)
  return model, harth.cmd.every(TICK_MS, function()
    return { type = "tick" }
  end)
end

function snake.update(m, model)
  if m.type == "resize" then
    model.gw = math.max(1, m.w - 2)
    model.gh = math.max(1, m.h - 4)
    if not model.food or model.food.x > model.gw or model.food.y > model.gh then
      place_food(model)
    end
    return model
  end

  if m.type == "key" then
    if key.matches(m, "q") then
      return model, harth.cmd.quit()
    end
    if key.matches(m, "enter") and model.over then
      reset(model)
      return model
    end
    local d = DIRECTIONS[m.name]
    local base = model.pending or model.dir
    if d and not (d.x == -base.x and d.y == -base.y) then
      model.pending = d
    end
    return model
  end

  if m.type == "tick" and not model.over then
    if model.pending then
      model.dir = model.pending
      model.pending = nil
    end
    local head = model.snake[1]
    local nx, ny = head.x + model.dir.x, head.y + model.dir.y
    if nx < 1 or nx > model.gw or ny < 1 or ny > model.gh then
      model.over = true
      return model
    end
    for _, s in ipairs(model.snake) do
      if s.x == nx and s.y == ny then
        model.over = true
        return model
      end
    end
    table.insert(model.snake, 1, { x = nx, y = ny })
    if model.food and model.food.x == nx and model.food.y == ny then
      model.score = model.score + 1
      place_food(model)
    else
      table.remove(model.snake)
    end
  end
  return model
end

function snake.view(model, size)
  local w, h = size.w, size.h

  local board = buffer.new(model.gw, model.gh)
  if model.food then
    board:set(model.food.x, model.food.y, "●", S.food)
  end
  for i = #model.snake, 1, -1 do
    local s = model.snake[i]
    board:set(s.x, s.y, i == 1 and "█" or "▓", i == 1 and S.head or S.body)
  end
  if model.over then
    local text = (" GAME OVER  score: %d "):format(model.score)
    local x = math.max(1, math.floor((model.gw - width.string(text)) / 2) + 1)
    local y = math.max(1, math.floor(model.gh / 2))
    board:set(x, y, text, S.over)
  end

  local header = layout.text((" snake   score: %d"):format(model.score), S.hud)
  local help = layout.text(" ←↑↓→/hjkl mover · enter reiniciar · q sair", S.help)
  local board_box = layout.box{ child = board, border = "rounded", style_id = S.border }
  return layout.place(w, h, layout.vjoin(header, board_box, help), "left", "top")
end

snake.driver = harth.drivers.stty.new()

if arg and arg[0] and arg[0]:match("snake%.lua$") then
  harth.program.new(snake):run()
end

return snake
