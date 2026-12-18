-- harth.key: matching and text extraction for key messages.
-- Zero-dependency, Lua 5.4.

local key = {}

function key.matches(msg, spec)
  return type(msg) == "table" and msg.type == "key" and msg.name == spec
end

-- True when name is exactly one printable UTF-8 character.
local function single_char(name)
  local n = #name
  local b1 = name:byte(1)
  if n == 1 then
    return b1 >= 0x20 and b1 ~= 0x7F
  elseif n == 2 then
    return b1 >= 0xC2 and b1 <= 0xDF
      and name:byte(2) >= 0x80 and name:byte(2) <= 0xBF
  elseif n == 3 then
    return b1 >= 0xE0 and b1 <= 0xEF
      and name:byte(2) >= 0x80 and name:byte(2) <= 0xBF
      and name:byte(3) >= 0x80 and name:byte(3) <= 0xBF
  elseif n == 4 then
    return b1 >= 0xF0 and b1 <= 0xF4
      and name:byte(2) >= 0x80 and name:byte(2) <= 0xBF
      and name:byte(3) >= 0x80 and name:byte(3) <= 0xBF
      and name:byte(4) >= 0x80 and name:byte(4) <= 0xBF
  end
  return false
end

function key.text(msg)
  if type(msg) ~= "table" or msg.type ~= "key" then return nil end
  if msg.name == "space" then return " " end
  if single_char(msg.name) then return msg.name end
  return nil
end

return key
