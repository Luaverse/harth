-- harth.components.textinput: a single-line text input.
-- Zero-dependency, Lua 5.4.
--
-- A TextInput is { width, placeholder } (width is mutable). It edits
-- state = { value = string, cursor = integer } in place, where cursor is a
-- 1-based byte index in 1 .. #value + 1 that always sits on a UTF-8 boundary,
-- and renders a width x 1 buffer with the cursor cell reversed and the
-- visible window scrolled so the cursor stays on screen.

local buffer = require("harth.buffer")
local key = require("harth.key")
local style = require("harth.style")
local width = require("harth.width")

local textinput = {}
local TextInput = {}
TextInput.__index = TextInput

local CURSOR = style.define{ reverse = true }
local PLACEHOLDER = style.define{ dim = true }
local PLACEHOLDER_CURSOR = style.define{ dim = true, reverse = true }

local function size(v, name)
  local n = type(v) == "number" and math.tointeger(v) or nil
  assert(n and n >= 0, name .. " must be a non-negative integer")
  return n
end

function textinput.new(opts)
  opts = opts or {}
  return setmetatable({
    width = size(opts.width or 0, "textinput width"),
    placeholder = opts.placeholder,
  }, TextInput)
end

-- Byte index of the character start before `i` (i itself must be a boundary).
local function prev_boundary(s, i)
  local p = 1
  while p < i do
    local _, nxt = width.utf8_decode(s, p)
    if not nxt or nxt >= i then return p end
    p = nxt
  end
  return i
end

-- Byte index just past the character starting at `i`, clamped to #s + 1.
local function next_boundary(s, i)
  if i > #s then return #s + 1 end
  local _, nxt = width.utf8_decode(s, i)
  return math.min(nxt or (i + 1), #s + 1)
end

-- Smallest character boundary `start` such that the cursor column relative to
-- it fits inside a window of `cols` columns (0-based, so always < cols).
local function window_start(value, cursor, cols)
  if cols <= 0 then return cursor end
  local start = 1
  local col = width.string(value:sub(1, cursor - 1))
  while col >= cols and start < cursor do
    local _, nxt = width.utf8_decode(value, start)
    if not nxt then nxt = start + 1 end
    col = col - width.string(value:sub(start, nxt - 1))
    start = nxt
  end
  return start
end

function TextInput:update(msg, state)
  local value, cursor = state.value, state.cursor
  local name
  if type(msg) == "table" and msg.type == "key" then name = msg.name end

  if name == "backspace" then
    if cursor > 1 then
      local prev = prev_boundary(value, cursor)
      state.value = value:sub(1, prev - 1) .. value:sub(cursor)
      state.cursor = prev
    end
    return state, true
  elseif name == "delete" then
    if cursor <= #value then
      state.value = value:sub(1, cursor - 1) .. value:sub(next_boundary(value, cursor))
    end
    return state, true
  elseif name == "left" then
    state.cursor = prev_boundary(value, cursor)
    return state, true
  elseif name == "right" then
    state.cursor = next_boundary(value, cursor)
    return state, true
  elseif name == "home" then
    state.cursor = 1
    return state, true
  elseif name == "end" then
    state.cursor = #value + 1
    return state, true
  end

  local text = key.text(msg)
  if text then
    state.value = value:sub(1, cursor - 1) .. text .. value:sub(cursor)
    state.cursor = cursor + #text
    return state, true
  end
  return state, false
end

function TextInput:view(state)
  local out = buffer.new(self.width, 1)
  local cols = self.width
  if cols <= 0 then return out end

  local value = state.value or ""
  local cursor = math.max(1, math.min(state.cursor or 1, #value + 1))

  if value == "" then
    if self.placeholder then
      out:set(1, 1, self.placeholder, PLACEHOLDER)
      out.rows[1][1].style = PLACEHOLDER_CURSOR
    else
      out.rows[1][1].style = CURSOR
    end
    return out
  end

  local start = window_start(value, cursor, cols)
  local x, i = 1, start
  while i <= #value and x <= cols do
    local cp, nxt = width.utf8_decode(value, i)
    local ch
    if cp then
      ch = value:sub(i, nxt - 1)
      i = nxt
    else
      ch = value:sub(i, i) -- invalid byte: rendered as-is, one column
      i = i + 1
    end
    local cw = width.string(ch)
    if cw < 1 then cw = 1 end
    if x + cw - 1 <= cols then
      out:set(x, 1, ch)
    end
    x = x + cw
  end

  local cx = width.string(value:sub(start, cursor - 1)) + 1
  if cx <= cols then
    local cell = out.rows[1][cx]
    if cell.ch == "" then
      cell.ch = " " -- cursor on a wide char's trailing half: show a plain cell
    end
    cell.style = CURSOR
  end
  return out
end

return textinput
