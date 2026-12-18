local harth = require("harth")

-- Returns the names of `surface` that `decl_text` never mentions as a whole
-- word. The declaration is Teal, not Lua, so it is compared as text; names are
-- matched bare, so a member declared in one namespace can mask another.
local function check(decl_text, surface)
  local missing = {}
  for _, name in ipairs(surface) do
    if not decl_text:find("%f[%w]" .. name .. "%f[%W]") then
      missing[#missing + 1] = name
    end
  end
  return missing
end

-- Every key of every nested table, i.e. the full member-level surface.
local function surface_of(tbl, names)
  names = names or {}
  for name, value in pairs(tbl) do
    names[#names + 1] = name
    if type(value) == "table" then
      surface_of(value, names)
    end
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

  -- nested members are part of the surface too
  local nested = { program = { new = true }, cmd = { quit = true } }
  local fake_nested = "local record harth\n  record ProgramApi\n    new: any\n  end\n  program: ProgramApi\n  cmd: any\nend\nreturn harth\n"
  local missing_nested = check(fake_nested, surface_of(nested))
  t.eq(#missing_nested, 1, "one missing nested name")
  t.eq(missing_nested[1], "quit", "the missing nested name is quit")

  -- the real declaration covers the real runtime surface
  local f = assert(io.open("harth.d.tl", "r"))
  local decl = f:read("a")
  f:close()
  local names = check(decl, surface_of(harth))
  t.eq(#names, 0, "every export is declared" .. (names[1] and (": " .. table.concat(names, ", ")) or ""))
end
