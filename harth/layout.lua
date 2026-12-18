-- harth.layout: composition toolkit for buffers.
-- Zero-dependency, Lua 5.4.
--
-- Every function takes and returns harth.buffer Buffers, so blocks compose:
-- text -> box -> place, or hjoin/vjoin around wrapped and truncated pieces.
-- Display widths always come from harth.width, never from byte counts.

local buffer = require("harth.buffer")
local width = require("harth.width")
local style = require("harth.style")

local layout = {}

local function check_block(block, name)
  assert(
    type(block) == "table" and type(block.w) == "number"
      and type(block.h) == "number" and type(block.rows) == "table",
    (name or "block") .. " must be a harth.buffer Buffer"
  )
  return block
end

local function check_size(n, name)
  local v = type(n) == "number" and math.tointeger(n) or nil
  assert(v and v >= 0, name .. " must be a non-negative integer")
  return v
end

-- Copy the cells of `src` onto `dst` with its top-left corner at (dx, dy),
-- clipped to the destination and to the optional rectangle
-- (cx0, cy0, cx1, cy1). Whole characters only: a wide char is copied only
-- when both of its cells fit, so the destination stays a valid grid.
local function blit(dst, src, dx, dy, cx0, cy0, cx1, cy1)
  cx0, cy0 = cx0 or 1, cy0 or 1
  cx1, cy1 = math.min(cx1 or dst.w, dst.w), math.min(cy1 or dst.h, dst.h)
  for sy = 1, src.h do
    local ty = dy + sy - 1
    if ty >= cy0 and ty <= cy1 then
      local srow, drow = src.rows[sy], dst.rows[ty]
      local sx = 1
      while sx <= src.w do
        local cell = srow[sx]
        if cell.ch == "" then
          sx = sx + 1 -- continuation cell, already covered by its lead
        else
          local cw = width.string(cell.ch)
          if cw < 1 then cw = 1 end
          local tx = dx + sx - 1
          if tx >= cx0 and tx + cw - 1 <= cx1 then
            drow[tx] = { ch = cell.ch, style = cell.style }
            for k = 1, cw - 1 do
              drow[tx + k] = { ch = "", style = cell.style }
            end
          end
          sx = sx + cw
        end
      end
    end
  end
  return dst
end

-- One line per "\n"-separated line of `str`, sized to the widest line.
function layout.text(str, style_id)
  assert(type(str) == "string", "layout.text expects a string")
  local lines = {}
  for line in (str .. "\n"):gmatch("(.-)\n") do
    lines[#lines + 1] = line
  end
  local w = 0
  for i = 1, #lines do
    local lw = width.string(lines[i])
    if lw > w then w = lw end
  end
  local out = buffer.new(w, #lines)
  for y = 1, #lines do
    out:set(1, y, lines[y], style_id)
  end
  return out
end

-- Blocks side by side: height is the tallest block, shorter blocks sit at
-- the top and their missing cells stay blank.
function layout.hjoin(...)
  local blocks = table.pack(...)
  local w, h = 0, 0
  for i = 1, blocks.n do
    local b = check_block(blocks[i], "hjoin block " .. i)
    w, h = w + b.w, math.max(h, b.h)
  end
  local out = buffer.new(w, h)
  local x = 1
  for i = 1, blocks.n do
    blit(out, blocks[i], x, 1)
    x = x + blocks[i].w
  end
  return out
end

-- Blocks stacked: width is the widest block, narrower blocks sit at the
-- left and their missing cells stay blank.
function layout.vjoin(...)
  local blocks = table.pack(...)
  local w, h = 0, 0
  for i = 1, blocks.n do
    local b = check_block(blocks[i], "vjoin block " .. i)
    w, h = math.max(w, b.w), h + b.h
  end
  local out = buffer.new(w, h)
  local y = 1
  for i = 1, blocks.n do
    blit(out, blocks[i], 1, y)
    y = y + blocks[i].h
  end
  return out
end

local BORDERS = {
  normal = { tl = "┌", tr = "┐", bl = "└", br = "┘", h = "─", v = "│" },
  rounded = { tl = "╭", tr = "╮", bl = "╰", br = "╯", h = "─", v = "│" },
}

local function padding_of(padding)
  if padding == nil then
    return { top = 0, right = 0, bottom = 0, left = 0 }
  end
  if type(padding) == "number" then
    local p = check_size(padding, "padding")
    return { top = p, right = p, bottom = p, left = p }
  end
  assert(type(padding) == "table", "padding must be a number or a table")
  return {
    top = check_size(padding.top or 0, "padding.top"),
    right = check_size(padding.right or 0, "padding.right"),
    bottom = check_size(padding.bottom or 0, "padding.bottom"),
    left = check_size(padding.left or 0, "padding.left"),
  }
end

-- A framed block. The child is placed top-left inside the padding and
-- clipped to the inner area; `width`/`height` set the outer size but never
-- shrink below the content. `style_id` styles the border.
function layout.box(opts)
  assert(type(opts) == "table", "layout.box expects an options table")
  local child = opts.child and check_block(opts.child, "box child") or nil
  local border = opts.border or "none"
  assert(border == "none" or BORDERS[border], "unknown box border: " .. tostring(border))
  local style_id = opts.style_id or style.none
  local pad = padding_of(opts.padding)
  local bn = border == "none" and 0 or 1

  local content_w = (child and child.w or 0) + pad.left + pad.right
  local content_h = (child and child.h or 0) + pad.top + pad.bottom
  local w = math.max(content_w + 2 * bn, check_size(opts.width or 0, "box width"))
  local h = math.max(content_h + 2 * bn, check_size(opts.height or 0, "box height"))

  local out = buffer.new(w, h)
  if bn == 1 then
    local b = BORDERS[border]
    for x = 2, w - 1 do
      out:set(x, 1, b.h, style_id)
      out:set(x, h, b.h, style_id)
    end
    for y = 2, h - 1 do
      out:set(1, y, b.v, style_id)
      out:set(w, y, b.v, style_id)
    end
    out:set(1, 1, b.tl, style_id)
    out:set(w, 1, b.tr, style_id)
    out:set(1, h, b.bl, style_id)
    out:set(w, h, b.br, style_id)
  end
  if child then
    blit(out, child, bn + pad.left + 1, bn + pad.top + 1, bn + 1, bn + 1, w - bn, h - bn)
  end
  return out
end

-- Put `block` in a w x h blank block, aligned on each axis.
function layout.place(w, h, block, halign, valign)
  w, h = check_size(w, "place width"), check_size(h, "place height")
  check_block(block, "place block")
  halign, valign = halign or "left", valign or "top"
  assert(
    halign == "left" or halign == "center" or halign == "right",
    "unknown halign: " .. tostring(halign)
  )
  assert(
    valign == "top" or valign == "middle" or valign == "bottom",
    "unknown valign: " .. tostring(valign)
  )

  local x = 1
  if halign == "center" then
    x = (w - block.w) // 2 + 1
  elseif halign == "right" then
    x = w - block.w + 1
  end
  local y = 1
  if valign == "middle" then
    y = (h - block.h) // 2 + 1
  elseif valign == "bottom" then
    y = h - block.h + 1
  end
  return blit(buffer.new(w, h), block, x, y)
end

-- Char-wrap every row of `block` to at most `cols` display columns. A wide
-- char moves whole to the next line rather than being split; a char wider
-- than `cols` still gets a line of its own, so the result can exceed `cols`
-- only when a single char cannot fit.
function layout.wrap(block, cols)
  check_block(block, "wrap block")
  cols = check_size(cols, "wrap width")

  local lines = {} -- each { cells = { {ch, style}, ... }, w = display width }
  for y = 1, block.h do
    local srow = block.rows[y]
    local line, line_w = {}, 0
    local x = 1
    while x <= block.w do
      local cell = srow[x]
      if cell.ch == "" then
        x = x + 1
      else
        local cw = width.string(cell.ch)
        if cw < 1 then cw = 1 end
        if line_w > 0 and line_w + cw > cols then
          lines[#lines + 1] = { cells = line, w = line_w }
          line, line_w = {}, 0
        end
        line[#line + 1] = { ch = cell.ch, style = cell.style }
        line_w = line_w + cw
        x = x + cw
      end
    end
    lines[#lines + 1] = { cells = line, w = line_w }
  end

  local out_w = 0
  for i = 1, #lines do
    if lines[i].w > out_w then out_w = lines[i].w end
  end
  local out = buffer.new(out_w, #lines)
  for i = 1, #lines do
    local x = 1
    for _, cell in ipairs(lines[i].cells) do
      out:set(x, i, cell.ch, cell.style)
      x = x + width.string(cell.ch)
    end
  end
  return out
end

-- Plain cut to `cols` columns, no ellipsis: a prefix that keeps a wide char
-- only when both of its cells fit.
function layout.truncate(block, cols)
  check_block(block, "truncate block")
  cols = check_size(cols, "truncate width")
  return blit(buffer.new(math.min(block.w, cols), block.h), block, 1, 1)
end

return layout
