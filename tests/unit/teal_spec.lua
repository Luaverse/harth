local harth = require("harth")

-- Returns the names of `surface` that `decl_text` never mentions as a whole
-- word. The declaration is Teal, not Lua, so it is compared as text.
local function check(decl_text, surface)
  local missing = {}
  for _, name in ipairs(surface) do
    if not decl_text:find("%f[%w]" .. name .. "%f[%W]") then
      missing[#missing + 1] = name
    end
  end
  return missing
end

local function surface_of(tbl)
  local names = {}
  for name in pairs(tbl) do
    names[#names + 1] = name
  end
  table.sort(names)
  return names
end

return function(t)
  -- the checker catches a name the declaration does not mention
  local fake = "local record harth\n  program: any\nend\nreturn harth\n"
  local missing = check(fake, { "program", "cmd" })
  t.eq(#missing, 1, "one missing name")
  t.eq(missing[1], "cmd", "the missing name is cmd")

  -- the real declaration covers the real runtime surface
  local f = assert(io.open("harth.d.tl", "r"))
  local decl = f:read("a")
  f:close()
  local top = check(decl, surface_of(harth))
  t.eq(#top, 0, "every top-level export is declared" .. (top[1] and (": " .. table.concat(top, ", ")) or ""))
  for _, section in ipairs({ "components", "test", "drivers" }) do
    local names = check(decl, surface_of(harth[section]))
    t.eq(#names, 0, section .. " exports declared" .. (names[1] and (": " .. table.concat(names, ", ")) or ""))
  end
end
