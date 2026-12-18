return function(t)
  -- A rockspec assigns globals instead of returning a table, so run it in a
  -- scratch environment and read the fields from there.
  local rockspec = {}
  assert(loadfile("harth-scm-1.rockspec", "t", rockspec))()
  local modules = rockspec.build.modules
  local p = assert(io.popen("find harth -name '*.lua' | sort"))
  for path in p:lines() do
    local mod = path:gsub("%.lua$", ""):gsub("/", ".")
    -- harth/init.lua is the `harth` module itself, not a `harth.init` one.
    mod = mod:gsub("%.init$", "")
    t.eq(modules[mod] ~= nil, true, "module listed in rockspec: " .. mod)
  end
  p:close()

  local harth = require("harth")
  for _, name in ipairs({ "program", "cmd", "msg", "key", "keymap", "width", "buffer", "layout", "style", "ui", "components", "test", "drivers" }) do
    t.eq(harth[name] ~= nil, true, "public API: " .. name)
  end
end
