-- harth.components.list: a filterable, paginated list.
-- Zero-dependency, Lua 5.4.
--
-- A List is { items, delegate, filter, width, height } (width and height are
-- mutable). It edits state = { filter = string, cursor = integer, offset = integer }:
-- cursor is the 1-based position in the filtered list and offset is the number
-- of filtered rows scrolled off the top.
--
-- update returns state, handled, event where event is
-- { type = "choose", item, index } on enter (index is the position in the
-- filtered list) or nil. Printable text extends the filter, backspace shortens
-- it, and up/k, down/j, pgup/pgdn move the cursor; j and k win over filtering,
-- so the filter cannot contain those two letters.
--
-- view renders height rows: each visible item goes through the delegate (a
-- string is converted with layout.text), gets clipped to width, and the
-- selected row is drawn reversed (overriding the delegate's styles there,
-- since harth.style ids cannot be combined). Only the first row of a
-- multi-row delegate result is used. Pagination adjusts the offset so the
-- cursor stays inside [offset + 1, offset + height].

local buffer = require("harth.buffer")
local key = require("harth.key")
local layout = require("harth.layout")
local style = require("harth.style")
local width = require("harth.width")

local list = {}
local List = {}
List.__index = List

local REVERSE = style.define{ reverse = true }

local function size(v, name)
  local n = type(v) == "number" and math.tointeger(v) or nil
  assert(n and n >= 0, name .. " must be a non-negative integer")
  return n
end

-- Case-insensitive subsequence match: every codepoint of needle appears in
-- order in hay. Only ASCII letters fold; string.lower leaves UTF-8 bytes alone.
local function subsequence(hay, needle)
  local hi = 1
  local ni = 1
  while ni <= #needle do
    local ncp, nnext = width.utf8_decode(needle, ni)
    if not ncp then ncp, nnext = needle:byte(ni), ni + 1 end
    local found = false
    while hi <= #hay do
      local hcp, hnext = width.utf8_decode(hay, hi)
      if not hcp then hcp, hnext = hay:byte(hi), hi + 1 end
      hi = hnext
      if hcp == ncp then
        found = true
        break
      end
    end
    if not found then return false end
    ni = nnext
  end
  return true
end

local function default_filter(items, text)
  local out = {}
  if text == "" then
    for i = 1, #items do out[i] = items[i] end
    return out
  end
  local needle = text:lower()
  for i = 1, #items do
    local item = items[i]
    if subsequence(tostring(item):lower(), needle) then
      out[#out + 1] = item
    end
  end
  return out
end

local function filtered(self, state)
  local items = self.filter(self.items, state.filter or "")
  assert(type(items) == "table", "list filter must return a table")
  return items
end

-- Drop the last UTF-8 character of s; an invalid trailing byte counts as one.
local function drop_last(s)
  local i, start = 1, 1
  while i <= #s do
    start = i
    local _, nxt = width.utf8_decode(s, i)
    i = nxt or (i + 1)
  end
  return s:sub(1, start - 1)
end

-- Clamp the cursor into 1..n and scroll the offset so the cursor is inside
-- [offset + 1, offset + height]. Returns cursor, offset.
local function window(cursor, offset, n, height)
  if n < 1 then
    cursor = 1
  else
    cursor = math.max(1, math.min(cursor, n))
  end
  if height <= 0 then return cursor, 0 end
  if cursor <= offset then
    offset = cursor - 1
  elseif cursor > offset + height then
    offset = cursor - height
  end
  offset = math.max(0, math.min(offset, math.max(0, n - height)))
  return cursor, offset
end

-- Copy the first row of block onto row y of out, whole characters only.
local function copy_row(out, y, block)
  local srow = block.rows[1]
  local drow = out.rows[y]
  if not srow or not drow then return end
  local x = 1
  while x <= block.w and x <= out.w do
    local cell = srow[x]
    if cell.ch == "" then
      x = x + 1 -- continuation cell, already covered by its lead
    else
      local cw = width.string(cell.ch)
      if cw < 1 then cw = 1 end
      if x + cw - 1 <= out.w then
        drow[x] = { ch = cell.ch, style = cell.style }
        for k = 1, cw - 1 do
          drow[x + k] = { ch = "", style = cell.style }
        end
      end
      x = x + cw
    end
  end
end

function list.new(opts)
  opts = opts or {}
  assert(opts.items == nil or type(opts.items) == "table", "list items must be a table")
  assert(
    opts.delegate == nil or type(opts.delegate) == "function",
    "list delegate must be a function"
  )
  assert(opts.filter == nil or type(opts.filter) == "function", "list filter must be a function")
  return setmetatable({
    items = opts.items or {},
    delegate = opts.delegate or tostring,
    filter = opts.filter or default_filter,
    width = size(opts.width or 0, "list width"),
    height = size(opts.height or 0, "list height"),
  }, List)
end

function List:update(msg, state)
  if key.matches(msg, "enter") then
    local items = filtered(self, state)
    state.cursor, state.offset = window(state.cursor or 1, state.offset or 0, #items, self.height)
    local item = items[state.cursor]
    if item == nil then return state, true end
    return state, true, { type = "choose", item = item, index = state.cursor }
  end

  local cursor = state.cursor or 1
  local page = math.max(1, self.height)
  local moved = true
  if key.matches(msg, "up") or key.matches(msg, "k") then
    cursor = cursor - 1
  elseif key.matches(msg, "down") or key.matches(msg, "j") then
    cursor = cursor + 1
  elseif key.matches(msg, "pgup") then
    cursor = cursor - page
  elseif key.matches(msg, "pgdn") then
    cursor = cursor + page
  else
    moved = false
  end

  if moved then
    local items = filtered(self, state)
    state.cursor, state.offset = window(cursor, state.offset or 0, #items, self.height)
    return state, true
  end

  if key.matches(msg, "backspace") then
    state.filter = drop_last(state.filter or "")
    state.cursor, state.offset = 1, 0
    return state, true
  end

  local text = key.text(msg)
  if text then
    state.filter = (state.filter or "") .. text
    state.cursor, state.offset = 1, 0
    return state, true
  end

  return state, false
end

function List:view(state)
  local out = buffer.new(self.width, self.height)
  local items = filtered(self, state)
  local cursor, offset = window(state.cursor or 1, state.offset or 0, #items, self.height)
  for r = 1, self.height do
    local idx = offset + r
    local item = items[idx]
    if item ~= nil then
      local selected = idx == cursor
      local block = self.delegate(item, idx, selected)
      if type(block) == "string" then
        block = layout.text(block)
      else
        assert(
          type(block) == "table" and type(block.w) == "number" and type(block.rows) == "table",
          "list delegate must return a string or a harth.buffer Buffer"
        )
      end
      copy_row(out, r, block)
      if selected then
        local row = out.rows[r]
        for x = 1, out.w do row[x].style = REVERSE end
      end
    end
  end
  return out
end

return list
