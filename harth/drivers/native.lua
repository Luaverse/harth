-- harth.drivers.native: wrapper around the optional harth-native C module.
-- Zero-dependency, Lua 5.4.
--
-- The C module `harth_native` (rock `harth-native`) is required lazily inside
-- new(), so the pure core loads and its tests run without the native rock
-- installed. opts.native injects a table for tests. Functions the native table
-- does not provide (notably write) fall back to harth.drivers.stty.

local stty = require("harth.drivers.stty")

local native = {}
local Driver = {}
Driver.__index = Driver

function native.new(opts)
  opts = opts or {}
  local n = opts.native or require("harth_native")
  local driver = setmetatable({ native = n }, Driver)
  -- now_ms is optional in the driver contract: expose it only when the native
  -- module has a clock, so harth.program can fall back to its virtual clock.
  if n.now_ms then
    driver.now_ms = function() return n.now_ms() end
  end
  return driver
end

-- The stty driver used for anything the native module does not implement.
function Driver:fallback()
  if not self.stty then self.stty = stty.new() end
  return self.stty
end

function Driver:rawmode(on)
  if self.native.rawmode then return self.native.rawmode(on) end
  return self:fallback():rawmode(on)
end

function Driver:read(timeout_ms)
  if self.native.read then return self.native.read(timeout_ms) end
  return self:fallback():read(timeout_ms)
end

function Driver:size()
  if self.native.size then return self.native.size() end
  return self:fallback():size()
end

function Driver:write(s)
  if self.native.write then return self.native.write(s) end
  return self:fallback():write(s)
end

return native
