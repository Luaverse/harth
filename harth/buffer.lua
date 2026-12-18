-- harth.buffer: a fixed grid of styled cells.
-- Zero-dependency, Lua 5.4.
--
-- A Buffer is { w, h, rows } where rows[y][x] is a cell
-- { ch = string, style = integer }. Coordinates are 1-based. A wide
-- character occupies two cells: the leading cell holds the character and
-- the next one is a continuation with ch = "" so every cell still maps to
-- exactly one terminal column.

local width = require("harth.width")
local style = require("harth.style")

local buffer = {}
local Buffer = {}
Buffer.__index = Buffer

local function dimension(v, name)
  local n = type(v) == "number" and math.tointeger(v) or nil
  assert(n and n >= 0, "buffer " .. name .. " must be a non-negative integer")
  return n
end

local function empty_cell()
  return { ch = " ", style = style.none }
end

local function empty_row(w)
  local row = {}
  for x = 1, w do row[x] = empty_cell() end
  return row
end

function buffer.new(w, h)
  w, h = dimension(w, "width"), dimension(h, "height")
  local rows = {}
  for y = 1, h do rows[y] = empty_row(w) end
  return setmetatable({ w = w, h = h, rows = rows }, Buffer)
end

-- Write text at (x, y), advancing by display width. Bytes outside the grid are
-- clipped, control characters are dropped, zero-width codepoints join the
-- previous cell and a wide char that would straddle the right edge is skipped.
function Buffer:set(x, y, text, style_id)
  if y < 1 or y > self.h then return self end
  style_id = style_id or style.none
  local row = self.rows[y]
  local col = x
  local i = 1
  while i <= #text do
    local cp, nxt = width.utf8_decode(text, i)
    local ch, cw
    if cp then
      ch = text:sub(i, nxt - 1)
      i = nxt
      if cp < 0x20 or (cp >= 0x7F and cp <= 0x9F) then
        cw = nil -- control char: ignored
      else
        cw = width.char(cp)
      end
    else
      ch = text:sub(i, i) -- invalid sequence: one column, raw byte
      i = i + 1
      cw = 1
    end

    if cw == 0 then
      local prev = col - 1
      while prev >= 1 and prev <= self.w and row[prev].ch == "" do
        prev = prev - 1 -- continuation cells belong to the cell before them
      end
      if prev >= 1 and prev <= self.w then
        row[prev].ch = row[prev].ch .. ch
      end
    elseif cw then
      if col >= 1 and col + cw - 1 <= self.w then
        row[col] = { ch = ch, style = style_id }
        for k = 1, cw - 1 do
          row[col + k] = { ch = "", style = style_id }
        end
      end
      col = col + cw
    end
  end
  return self
end

-- Fill the clipped rectangle with `ch`, tiling wide characters and padding a
-- trailing half cell with a space so the grid stays valid.
function Buffer:fill(x, y, w, h, ch, style_id)
  ch = ch or " "
  if ch == "" then ch = " " end
  style_id = style_id or style.none
  local cw = width.string(ch)
  if cw < 1 then cw = 1 end
  local x0, x1 = math.max(1, x), math.min(self.w, x + w - 1)
  local y0, y1 = math.max(1, y), math.min(self.h, y + h - 1)
  for yy = y0, y1 do
    local row = self.rows[yy]
    local xx = x0
    while xx <= x1 do
      if xx + cw - 1 <= x1 then
        row[xx] = { ch = ch, style = style_id }
        for k = 1, cw - 1 do
          row[xx + k] = { ch = "", style = style_id }
        end
        xx = xx + cw
      else
        row[xx] = { ch = " ", style = style_id }
        xx = xx + 1
      end
    end
  end
  return self
end

-- ANSI string for row y (no newline): the full width, grouped in runs of
-- consecutive equal-style cells. Every styled run is closed with a reset.
function Buffer:row(y)
  local cells = self.rows[y]
  if not cells then return "" end
  local out = {}
  local x = 1
  while x <= self.w do
    local st = cells[x].style
    local run = {}
    while x <= self.w and cells[x].style == st do
      run[#run + 1] = cells[x].ch
      x = x + 1
    end
    local text = table.concat(run)
    if st == style.none then
      out[#out + 1] = text
    else
      out[#out + 1] = style.sgr(st) .. text .. style.reset
    end
  end
  return table.concat(out)
end

-- Resize keeping the top-left content; new cells are blank.
function Buffer:resize(w, h)
  w, h = dimension(w, "width"), dimension(h, "height")
  local rows = {}
  for y = 1, h do
    local old = self.rows[y]
    local row = {}
    for x = 1, w do
      row[x] = old and old[x] or empty_cell()
    end
    rows[y] = row
  end
  self.w, self.h, self.rows = w, h, rows
  return self
end

function Buffer:clone()
  local copy = buffer.new(self.w, self.h)
  for y = 1, self.h do
    local src, dst = self.rows[y], copy.rows[y]
    for x = 1, self.w do
      dst[x].ch = src[x].ch
      dst[x].style = src[x].style
    end
  end
  return copy
end

function Buffer:equal(other)
  if type(other) ~= "table" or other.w ~= self.w or other.h ~= self.h then
    return false
  end
  for y = 1, self.h do
    local a, b = self.rows[y], other.rows[y]
    if not b then return false end
    for x = 1, self.w do
      local ca, cb = a[x], b[x]
      if not cb or ca.ch ~= cb.ch or ca.style ~= cb.style then
        return false
      end
    end
  end
  return true
end

-- Plain text dump: each row right-trimmed and joined by "\n", with trailing
-- blank rows (and their separators) trimmed as well.
function Buffer:text()
  local lines = {}
  for y = 1, self.h do
    local row = self.rows[y]
    local parts = {}
    for x = 1, self.w do parts[x] = row[x].ch end
    lines[y] = table.concat(parts):gsub("%s+$", "")
  end
  return (table.concat(lines, "\n"):gsub("%s+$", ""))
end

return buffer
