-- harth.components.viewport: a scrollable window over a buffer.
-- Zero-dependency, Lua 5.4.
--
-- A Viewport is { width, height } (both mutable). It renders the slice of
-- state.content starting at state.y (the first visible row, 1-based),
-- padded to width x height, and scrolls with the usual movement keys.

local buffer = require("harth.buffer")
local key = require("harth.key")
local width = require("harth.width")

local viewport = {}
local Viewport = {}
Viewport.__index = Viewport

local function size(v, name)
  local n = type(v) == "number" and math.tointeger(v) or nil
  assert(n and n >= 0, name .. " must be a non-negative integer")
  return n
end

function viewport.new(opts)
  opts = opts or {}
  return setmetatable({
    width = size(opts.width or 0, "viewport width"),
    height = size(opts.height or 0, "viewport height"),
  }, Viewport)
end

-- Largest valid first visible row: the last window start, never below 1.
local function max_y(self, state)
  local content_h = state.content and state.content.h or 0
  return math.max(1, content_h - self.height + 1)
end

function Viewport:update(msg, state)
  local handled = true
  if key.matches(msg, "up") or key.matches(msg, "k") then
    state.y = state.y - 1
  elseif key.matches(msg, "down") or key.matches(msg, "j") then
    state.y = state.y + 1
  elseif key.matches(msg, "pgup") then
    state.y = state.y - self.height
  elseif key.matches(msg, "pgdn") then
    state.y = state.y + self.height
  elseif key.matches(msg, "home") then
    state.y = 1
  elseif key.matches(msg, "end") then
    state.y = max_y(self, state)
  else
    handled = false
  end
  if handled then
    state.y = math.max(1, math.min(state.y, max_y(self, state)))
  end
  return state, handled
end

-- Crop content rows y .. y+height-1 into a fresh width x height buffer.
-- Rows outside the content stay blank; a wide char is copied only when both
-- of its cells fit, so the result is always a valid grid.
function Viewport:view(state)
  local out = buffer.new(self.width, self.height)
  local content = state.content
  if not content then return out end
  local cols = math.min(self.width, content.w)
  for r = 1, self.height do
    local srow = content.rows[state.y + r - 1]
    if srow then
      local drow = out.rows[r]
      local x = 1
      while x <= cols do
        local cell = srow[x]
        if cell.ch == "" then
          x = x + 1 -- continuation cell, already covered by its lead
        else
          local cw = width.string(cell.ch)
          if cw < 1 then cw = 1 end
          if x + cw - 1 <= cols then
            drow[x] = { ch = cell.ch, style = cell.style }
            for k = 1, cw - 1 do
              drow[x + k] = { ch = "", style = cell.style }
            end
          end
          x = x + cw
        end
      end
    end
  end
  return out
end

return viewport
