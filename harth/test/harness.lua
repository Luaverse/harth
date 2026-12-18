-- harth.test.harness: headless harness for driving a program in tests.
-- Zero-dependency, Lua 5.4.
--
-- harness.new(spec) takes a normal harth.program spec plus optional
-- `width` (default 80) and `height` (default 24), and supplies its own fake
-- driver: input comes from feed()/key(), the size from resize(), and time
-- from tick(). The spec's own `driver` is ignored.
--
-- The harness wraps the spec's `view` to keep the last rendered Buffer, so
-- screen() can return it as plain text without re-rendering.

local program = require("harth.program")

local harness = {}
local Harness = {}
Harness.__index = Harness

-- A driver that never touches a terminal: reads only from the queued input,
-- records everything written, and lets the harness move the clock by hand.
local function fake_driver(w, h)
  local d = {
    input = {},
    written = {},
    rawmode_calls = {},
    clock = 0,
    term_size = { w, h },
  }
  function d:read(timeout)
    if #self.input > 0 then return table.remove(self.input, 1) end
    self.clock = self.clock + timeout
    return ""
  end
  function d:write(s) self.written[#self.written + 1] = s end
  function d:size() return self.term_size[1], self.term_size[2] end
  function d:rawmode(on) self.rawmode_calls[#self.rawmode_calls + 1] = on end
  function d:now_ms() return self.clock end
  return d
end

function harness.new(spec)
  assert(type(spec) == "table", "harness.new expects a spec table")
  local driver = fake_driver(spec.width or 80, spec.height or 24)
  local self = setmetatable({ driver = driver, frame = nil }, Harness)
  self.program = program.new{
    init = spec.init,
    update = spec.update,
    view = function(model, size)
      self.frame = spec.view(model, size)
      return self.frame
    end,
    driver = driver,
  }
  return self
end

-- Queue raw input bytes for the next read.
function Harness:feed(bytes)
  assert(type(bytes) == "string", "feed expects a string")
  self.driver.input[#self.driver.input + 1] = bytes
end

-- Bytes for the named keys the harness knows how to encode.
local KEY_BYTES = {
  enter = "\r",
  tab = "\t",
  esc = "\27",
  backspace = "\127",
  up = "\27[A",
  down = "\27[B",
  right = "\27[C",
  left = "\27[D",
}

-- Feed the bytes for a key name. Besides the named keys, ctrl+<letter> sends
-- the matching control byte and any single character is sent as-is.
function Harness:key(name)
  assert(type(name) == "string", "key expects a string")
  local bytes = KEY_BYTES[name]
  if not bytes then
    local letter = name:match("^ctrl%+([a-z])$")
    if letter then
      bytes = string.char(letter:byte() - 96)
    elseif utf8.len(name) == 1 then
      bytes = name
    else
      error("unknown key name: " .. name, 2)
    end
  end
  self:feed(bytes)
end

-- Change the terminal size the fake driver reports.
function Harness:resize(w, h)
  self.driver.term_size = { w, h }
end

-- Advance the virtual clock by ms, then run one loop iteration.
function Harness:tick(ms)
  self.driver.clock = self.driver.clock + ms
  self:step()
end

-- Run n loop iterations (default 1).
function Harness:step(n)
  for _ = 1, n or 1 do self.program:step() end
end

-- Plain text of the last rendered frame, right-trimmed per line.
function Harness:screen()
  if not self.frame then return "" end
  return self.frame:text()
end

-- Assert the screen equals expected, showing both when it does not.
function Harness:expect(expected)
  local actual = self:screen()
  if actual ~= expected then
    error(("expect failed\n  expected: %q\n  got:      %q"):format(expected, actual), 2)
  end
end

-- Everything the fake driver has written so far, as one string.
function Harness:write_log()
  return table.concat(self.driver.written)
end

return harness
