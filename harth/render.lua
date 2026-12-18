-- harth.render: turn buffers into minimal ANSI escape streams.
-- Zero-dependency, Lua 5.4.
--
-- `full` paints every cell of a buffer; `diff` emits only the cells that
-- changed between two buffers, moving the cursor and switching SGR styles
-- only when needed. Neither function mutates its arguments, and neither
-- emits a trailing newline.

local style = require("harth.style")

local render = {}

-- Emit the SGR needed to go from `cur` to `target` (both style ids) into
-- `out`; return the new current style.
local function style_change(out, cur, target)
  if target == cur then return cur end
  if target == style.none then
    out[#out + 1] = style.reset
  else
    if cur ~= style.none then out[#out + 1] = style.reset end
    out[#out + 1] = style.sgr(target)
  end
  return target
end

-- Full paint: every row from its first column, every cell in order.
function render.full(buf)
  if buf.w == 0 or buf.h == 0 then return "" end
  local out = {}
  local cur = style.none
  for y = 1, buf.h do
    out[#out + 1] = ("\27[%d;1H"):format(y)
    local row = buf.rows[y]
    for x = 1, buf.w do
      local cell = row[x]
      cur = style_change(out, cur, cell.style)
      if cell.ch ~= "" then out[#out + 1] = cell.ch end
    end
  end
  if cur ~= style.none then out[#out + 1] = style.reset end
  return table.concat(out)
end

-- Are the first w cells of two rows identical? A missing old cell counts as
-- different.
local function row_equal(a, b, w)
  for x = 1, w do
    local ca, cb = a[x], b[x]
    if not ca or ca.ch ~= cb.ch or ca.style ~= cb.style then return false end
  end
  return true
end

-- Minimal paint turning `old` into `new`. A nil `old` paints everything.
-- Cells outside the overlap are treated as changed; shrinking a buffer is
-- the caller's job to handle with a full paint.
function render.diff(old, new)
  if old == nil then return render.full(new) end
  if old:equal(new) then return "" end

  local out = {}
  local cx, cy -- cursor position we know the terminal is at; nil = unknown
  local cur = style.none
  for y = 1, new.h do
    local nrow, orow = new.rows[y], old.rows[y]
    if not (orow and row_equal(orow, nrow, new.w)) then
      for x = 1, new.w do
        local cell = nrow[x]
        local prev = orow and orow[x]
        if prev == nil or prev.ch ~= cell.ch or prev.style ~= cell.style then
          if cx ~= x or cy ~= y then
            out[#out + 1] = ("\27[%d;%dH"):format(y, x)
            cx, cy = x, y
          end
          cur = style_change(out, cur, cell.style)
          if cell.ch ~= "" then out[#out + 1] = cell.ch end -- continuation writes nothing
          cx = cx + 1 -- a wide char already consumed its continuation cell
        end
      end
    end
  end
  if cur ~= style.none then out[#out + 1] = style.reset end
  return table.concat(out)
end

return render
