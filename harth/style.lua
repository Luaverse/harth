-- harth.style: interned styles and SGR rendering.
-- Zero-dependency, Lua 5.4.
--
-- A style is a small table of attributes (bold, dim, ...) plus optional fg/bg
-- colors. `define` interns each canonical spec to an integer id so buffers can
-- store one number per cell; `sgr` turns an id into an escape sequence for a
-- given color profile (truecolor, 256-color or 16-color).

local style = {}

style.none = 0
style.reset = "\27[0m"

-- Attribute render order is part of the SGR contract.
local ATTR_ORDER = { "bold", "dim", "italic", "blink", "underline", "reverse", "strikethrough" }
local ATTR_CODE = { bold = 1, dim = 2, italic = 3, blink = 5, underline = 4, reverse = 7, strikethrough = 9 }

-- Classic VGA / Linux console RGB values for the 16 ANSI colors.
local ANSI16 = {
  { 0x00, 0x00, 0x00 }, -- 0 black
  { 0xAA, 0x00, 0x00 }, -- 1 red
  { 0x00, 0xAA, 0x00 }, -- 2 green
  { 0xAA, 0x55, 0x00 }, -- 3 yellow/brown
  { 0x00, 0x00, 0xAA }, -- 4 blue
  { 0xAA, 0x00, 0xAA }, -- 5 magenta
  { 0x00, 0xAA, 0xAA }, -- 6 cyan
  { 0xAA, 0xAA, 0xAA }, -- 7 white
  { 0x55, 0x55, 0x55 }, -- 8 bright black
  { 0xFF, 0x55, 0x55 }, -- 9 bright red
  { 0x55, 0xFF, 0x55 }, -- 10 bright green
  { 0xFF, 0xFF, 0x55 }, -- 11 bright yellow
  { 0x55, 0x55, 0xFF }, -- 12 bright blue
  { 0xFF, 0x55, 0xFF }, -- 13 bright magenta
  { 0x55, 0xFF, 0xFF }, -- 14 bright cyan
  { 0xFF, 0xFF, 0xFF }, -- 15 bright white
}

-- The 6 levels of the xterm 256-color cube.
local CUBE = { 0, 95, 135, 175, 215, 255 }

local PROFILES = { truecolor = true, ["256"] = true, ["16"] = true }

local function dist2(r1, g1, b1, r2, g2, b2)
  local dr, dg, db = r1 - r2, g1 - g2, b1 - b2
  return dr * dr + dg * dg + db * db
end

-- RGB of an xterm 256-color index.
local function xterm_rgb(index)
  if index < 16 then
    local c = ANSI16[index + 1]
    return c[1], c[2], c[3]
  elseif index < 232 then
    local n = index - 16
    return CUBE[n // 36 + 1], CUBE[(n % 36) // 6 + 1], CUBE[n % 6 + 1]
  else
    local v = 8 + (index - 232) * 10
    return v, v, v
  end
end

-- Accept "#rrggbb" or an xterm 256-color index; return r, g, b.
local function parse_color(value)
  if type(value) == "number" then
    if value % 1 ~= 0 or value < 0 or value > 255 then
      error("style color index must be an integer 0-255: " .. tostring(value), 3)
    end
    return xterm_rgb(value)
  end
  if type(value) == "string" then
    local hex = value:match("^#(%x%x%x%x%x%x)$")
    if hex then
      return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
    end
  end
  error("style color must be '#rrggbb' or an index 0-255: " .. tostring(value), 3)
end

local function nearest_level(v)
  local best, best_d = 1, math.huge
  for i = 1, #CUBE do
    local d = math.abs(v - CUBE[i])
    if d < best_d then best, best_d = i, d end
  end
  return best - 1
end

-- Nearest xterm 256-color index: cube color or gray ramp, whichever is closer.
local function nearest256(r, g, b)
  local ri, gi, bi = nearest_level(r), nearest_level(g), nearest_level(b)
  local cube_d = dist2(r, g, b, CUBE[ri + 1], CUBE[gi + 1], CUBE[bi + 1])
  local avg = (r + g + b + 1) // 3
  local step = math.max(0, math.min(23, (avg - 8 + 5) // 10))
  local gray = 8 + step * 10
  if dist2(r, g, b, gray, gray, gray) < cube_d then
    return 232 + step
  end
  return 16 + 36 * ri + 6 * gi + bi
end

-- Nearest of the 16 ANSI colors (0-15).
local function nearest16(r, g, b)
  local best, best_d = 0, math.huge
  for i = 0, 15 do
    local c = ANSI16[i + 1]
    local d = dist2(r, g, b, c[1], c[2], c[3])
    if d < best_d then best, best_d = i, d end
  end
  return best
end

-- One color parameter: `base` introduces the sequence (38 fg / 48 bg),
-- `base16` is the matching 30/40 offset for the 16-color profile.
local function color_code(c, profile, base, base16)
  local r, g, b = c[1], c[2], c[3]
  if profile == "truecolor" then
    return ("%d;2;%d;%d;%d"):format(base, r, g, b)
  elseif profile == "256" then
    return ("%d;5;%d"):format(base, nearest256(r, g, b))
  else
    local i = nearest16(r, g, b)
    if i < 8 then
      return tostring(base16 + i)
    end
    return tostring(base16 + 60 + i - 8)
  end
end

-- Canonical form of a spec: fixed field order, colors as {r, g, b} triples,
-- only attributes that are actually set.
local function normalize(spec)
  local norm = {}
  if spec.fg ~= nil then norm.fg = { parse_color(spec.fg) } end
  if spec.bg ~= nil then norm.bg = { parse_color(spec.bg) } end
  for _, name in ipairs(ATTR_ORDER) do
    if spec[name] then norm[name] = true end
  end
  return norm
end

local function key_of(norm)
  local parts = {}
  if norm.fg then parts[#parts + 1] = "fg:" .. table.concat(norm.fg, ",") end
  if norm.bg then parts[#parts + 1] = "bg:" .. table.concat(norm.bg, ",") end
  for _, name in ipairs(ATTR_ORDER) do
    if norm[name] then parts[#parts + 1] = name end
  end
  return table.concat(parts, ";")
end

local registry = { [""] = style.none }
local specs = { [style.none] = {} }
local next_id = 1

-- Intern a spec (a table with fg/bg and boolean attributes) and return its id.
function style.define(spec)
  assert(spec == nil or type(spec) == "table", "style.define expects a table")
  local norm = normalize(spec or {})
  local key = key_of(norm)
  local id = registry[key]
  if id ~= nil then return id end
  id = next_id
  next_id = next_id + 1
  registry[key] = id
  specs[id] = norm
  return id
end

local active_profile

local function detect_profile()
  local colorterm = (os.getenv("COLORTERM") or ""):lower()
  local term = (os.getenv("TERM") or ""):lower()
  if colorterm:find("truecolor", 1, true) or colorterm:find("24bit", 1, true) then
    return "truecolor"
  end
  if term:find("truecolor", 1, true) or term:find("direct", 1, true) then
    return "truecolor"
  end
  if term:find("256color", 1, true) then
    return "256"
  end
  return "16"
end

-- Force the active color profile ("truecolor" | "256" | "16").
function style.set_profile(profile)
  assert(PROFILES[profile], "unknown color profile: " .. tostring(profile))
  active_profile = profile
end

-- Active color profile; detected from COLORTERM/TERM on first use.
function style.profile()
  if active_profile == nil then
    active_profile = detect_profile()
  end
  return active_profile
end

-- SGR escape sequence for a style id; "" for none. `profile` overrides the
-- active color profile for this call.
function style.sgr(id, profile)
  if id == nil then id = style.none end
  local norm = specs[id]
  if norm == nil then
    error("unknown style id: " .. tostring(id), 2)
  end
  profile = profile or style.profile()
  assert(PROFILES[profile], "unknown color profile: " .. tostring(profile))

  local codes = {}
  for _, name in ipairs(ATTR_ORDER) do
    if norm[name] then codes[#codes + 1] = tostring(ATTR_CODE[name]) end
  end
  if norm.fg then codes[#codes + 1] = color_code(norm.fg, profile, 38, 30) end
  if norm.bg then codes[#codes + 1] = color_code(norm.bg, profile, 48, 40) end
  if #codes == 0 then return "" end
  return "\27[" .. table.concat(codes, ";") .. "m"
end

return style
