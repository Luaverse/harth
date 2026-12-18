-- harth.width: strict UTF-8 decoding/encoding and display width.
-- Zero-dependency, Lua 5.4.

local width = {}

-- Sorted, non-overlapping {first, last, columns} ranges.
local WIDE = {
  { 0x1100, 0x115F, 2 }, -- Hangul Jamo initial consonants
  { 0x2E80, 0xA4CF, 2 }, -- CJK radicals, Kangxi, CJK, Yi (0x303F stays wide here)
  { 0xAC00, 0xD7A3, 2 }, -- Hangul syllables
  { 0xF900, 0xFAFF, 2 }, -- CJK compatibility ideographs
  { 0xFE30, 0xFE4F, 2 }, -- CJK compatibility forms
  { 0xFF00, 0xFF60, 2 }, -- Fullwidth forms
  { 0xFFE0, 0xFFE6, 2 }, -- Fullwidth signs
  { 0x1F300, 0x1FAFF, 2 }, -- emoji and pictographs
  { 0x20000, 0x3FFFD, 2 }, -- CJK extensions B+
}

local ZERO = {
  { 0x0300, 0x036F, 0 }, -- combining diacritical marks
  { 0x1AB0, 0x1AFF, 0 }, -- combining marks extended
  { 0x1DC0, 0x1DFF, 0 }, -- combining diacritical marks supplement
  { 0x200B, 0x200F, 0 }, -- zero width space/joiners, LRM/RLM (includes ZWJ 0x200D)
  { 0x2060, 0x2064, 0 }, -- word joiner and invisible operators
  { 0x20D0, 0x20FF, 0 }, -- combining marks for symbols
  { 0xFE00, 0xFE0F, 0 }, -- variation selectors
  { 0xFE20, 0xFE2F, 0 }, -- combining half marks
}

local function lookup(ranges, cp)
  local lo, hi = 1, #ranges
  while lo <= hi do
    local mid = (lo + hi) // 2
    local r = ranges[mid]
    if cp < r[1] then
      hi = mid - 1
    elseif cp > r[2] then
      lo = mid + 1
    else
      return r[3]
    end
  end
  return nil
end

local function cont(b)
  return b ~= nil and b >= 0x80 and b <= 0xBF
end

-- Strict UTF-8 decode at byte index i.
-- Returns codepoint and next index, or nil on invalid/incomplete input.
function width.utf8_decode(s, i)
  local b1 = s:byte(i)
  if b1 == nil then return nil end

  if b1 < 0x80 then
    return b1, i + 1
  end

  local b2, b3, b4

  if b1 >= 0xC2 and b1 <= 0xDF then
    b2 = s:byte(i + 1)
    if not cont(b2) then return nil end
    return (b1 - 0xC0) * 0x40 + (b2 - 0x80), i + 2
  end

  if b1 >= 0xE0 and b1 <= 0xEF then
    b2, b3 = s:byte(i + 1), s:byte(i + 2)
    if not cont(b3) then return nil end
    if b1 == 0xE0 then
      if b2 == nil or b2 < 0xA0 or b2 > 0xBF then return nil end -- overlong
    elseif b1 == 0xED then
      if b2 == nil or b2 < 0x80 or b2 > 0x9F then return nil end -- surrogates
    else
      if not cont(b2) then return nil end
    end
    return (b1 - 0xE0) * 0x1000 + (b2 - 0x80) * 0x40 + (b3 - 0x80), i + 3
  end

  if b1 >= 0xF0 and b1 <= 0xF4 then
    b2, b3, b4 = s:byte(i + 1), s:byte(i + 2), s:byte(i + 3)
    if not cont(b3) or not cont(b4) then return nil end
    if b1 == 0xF0 then
      if b2 == nil or b2 < 0x90 or b2 > 0xBF then return nil end -- overlong
    elseif b1 == 0xF4 then
      if b2 == nil or b2 < 0x80 or b2 > 0x8F then return nil end -- > U+10FFFF
    else
      if not cont(b2) then return nil end
    end
    return (b1 - 0xF0) * 0x40000 + (b2 - 0x80) * 0x1000 + (b3 - 0x80) * 0x40 + (b4 - 0x80), i + 4
  end

  return nil
end

function width.utf8_encode(cp)
  if cp < 0x80 then
    return string.char(cp)
  elseif cp < 0x800 then
    return string.char(0xC0 + cp // 0x40, 0x80 + cp % 0x40)
  elseif cp < 0x10000 then
    return string.char(0xE0 + cp // 0x1000, 0x80 + (cp // 0x40) % 0x40, 0x80 + cp % 0x40)
  else
    return string.char(
      0xF0 + cp // 0x40000,
      0x80 + (cp // 0x1000) % 0x40,
      0x80 + (cp // 0x40) % 0x40,
      0x80 + cp % 0x40
    )
  end
end

-- Display columns for one codepoint: 0, 1 or 2.
function width.char(cp)
  if cp < 0x20 then return 0 end
  local w = lookup(ZERO, cp)
  if w then return w end
  w = lookup(WIDE, cp)
  if w then return w end
  return 1
end

-- Display columns of a whole string; invalid bytes count as width 1.
function width.string(s)
  local cols, i = 0, 1
  while i <= #s do
    local cp, nxt = width.utf8_decode(s, i)
    if cp then
      cols = cols + width.char(cp)
      i = nxt
    else
      cols = cols + 1
      i = i + 1
    end
  end
  return cols
end

return width
