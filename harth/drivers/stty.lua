-- harth.drivers.stty: the default pure-Lua terminal driver.
-- Zero-dependency, Lua 5.4.
--
-- Talks to the terminal through stty(1): rawmode() saves the current settings
-- and switches to raw input with `min 0 time 1` reads (so a read returns ""
-- after a 100ms timeout instead of blocking), and size() asks stty for the
-- window dimensions. exec, stdin and stdout can be injected for tests.
--
-- io.stdin:read cannot tell the 100ms timeout from EOF: both yield nil. On a
-- tty (known once rawmode captured valid settings) a nil read is therefore
-- reported as a timeout (""); off a tty it stays EOF (nil).

local stty = {}
local Driver = {}
Driver.__index = Driver

local SIZE_CACHE_CALLS = 10
local DEFAULT_W, DEFAULT_H = 80, 24

local function trim(s)
  return (s:match("^%s*(.-)%s*$"))
end

-- Run a command and return everything it printed.
local function run(cmd)
  local f = io.popen(cmd, "r")
  if not f then return "" end
  local out = f:read("a") or ""
  f:close()
  return out
end

function stty.new(opts)
  opts = opts or {}
  return setmetatable({
    exec = opts.exec or run,
    stdin = opts.stdin or io.stdin,
    stdout = opts.stdout or io.stdout,
    saved = nil, -- stty -g output captured by rawmode(true)
    cols = nil,
    rows = nil,
    size_left = 0, -- cached size() calls remaining before refreshing
  }, Driver)
end

-- Switch the terminal to raw mode (saving the previous settings first) or
-- restore the saved settings.
function Driver:rawmode(on)
  if on then
    local saved = trim(self.exec("stty -g") or "")
    if saved ~= "" then
      self.saved = saved
      self.isatty = true -- stty answered: stdin is a terminal
    end
    self.exec("stty raw -echo min 0 time 1")
  elseif self.saved then
    self.exec("stty " .. self.saved)
  end
end

-- Read a chunk of input: "" on timeout (the terminal's `time 1` setting bounds
-- the wait to 100ms), nil on EOF. A nil read on a tty is the timeout, not EOF:
-- io.stdin cannot tell them apart, and quitting on every idle read would kill
-- the program. timeout_ms is accepted for the driver contract but the timeout
-- itself is enforced by stty.
function Driver:read(timeout_ms)
  local data = self.stdin:read(4096)
  if data == nil and self.isatty then return "" end
  return data
end

-- Terminal size as cols, rows. stty is queried once per ten calls.
function Driver:size()
  if self.size_left <= 0 then
    local out = self.exec("stty size") or ""
    local rows, cols = out:match("(%d+)%s+(%d+)")
    cols, rows = tonumber(cols), tonumber(rows)
    self.cols = (cols and cols > 0) and cols or DEFAULT_W
    self.rows = (rows and rows > 0) and rows or DEFAULT_H
    self.size_left = SIZE_CACHE_CALLS
  end
  self.size_left = self.size_left - 1
  return self.cols, self.rows
end

function Driver:write(s)
  self.stdout:write(s)
  self.stdout:flush()
end

return stty
