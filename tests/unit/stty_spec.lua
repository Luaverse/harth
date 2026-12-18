local stty = require("harth.drivers.stty")

return function(t)
  local commands, output = {}, {}
  local last_written
  local driver = stty.new{
    exec = function(cmd)
      commands[#commands + 1] = cmd
      return output[cmd] or ""
    end,
    stdin = { read = function() return "" end },
    stdout = { write = function(_, s) last_written = s end, flush = function() end },
  }

  output["stty -g"] = "saved:settings"
  driver:rawmode(true)
  t.eq(commands[1], "stty -g", "captures current settings")
  t.eq(commands[2], "stty raw -echo min 0 time 1", "applies raw + timeout reads")

  driver:rawmode(false)
  t.eq(commands[3], "stty saved:settings", "restores saved settings")

  output["stty size"] = "24 80"
  local w, h = driver:size()
  t.eq(w, 80, "cols")
  t.eq(h, 24, "rows")
  local calls = #commands
  driver:size()
  t.eq(#commands, calls, "size is cached")

  driver:write("hi")
  t.eq(last_written, "hi", "writes to stdout")

  local eof = stty.new{ exec = function() return "" end, stdin = { read = function() return nil end } }
  t.eq(eof:read(100), nil, "EOF surfaces as nil")

  local idle = stty.new{ exec = function() return "" end, stdin = { read = function() return "" end } }
  t.eq(idle:read(100), "", "timeout surfaces as empty string")

  -- saved settings are trimmed before being reused as a command
  local trimmed = {}
  local padded = stty.new{ exec = function(cmd)
    trimmed[#trimmed + 1] = cmd
    if cmd == "stty -g" then return "  saved:settings\n" end
    return ""
  end }
  padded:rawmode(true)
  padded:rawmode(false)
  t.eq(trimmed[#trimmed], "stty saved:settings", "saved settings trimmed")

  -- restoring without a capture is a no-op
  local untouched = {}
  local fresh = stty.new{ exec = function(cmd) untouched[#untouched + 1] = cmd return "" end }
  fresh:rawmode(false)
  t.eq(#untouched, 0, "no restore without saved settings")

  -- the size cache refreshes after ten calls
  local sizes = 0
  local sized = stty.new{
    exec = function(cmd)
      if cmd == "stty size" then sizes = sizes + 1 return "24 80" end
      return ""
    end,
    stdin = { read = function() return "" end },
  }
  for _ = 1, 10 do sized:size() end
  t.eq(sizes, 1, "one stty size for ten calls")
  sized:size()
  t.eq(sizes, 2, "refresh after ten calls")

  -- regression (real terminal): io.stdin:read returns nil both on the 100ms
  -- timeout and on EOF. On a tty, nil must be a timeout ("") or the program
  -- quits on its first idle read; off a tty it stays EOF (nil).
  local tty = stty.new{
    exec = function(cmd)
      if cmd == "stty -g" then return "saved:settings" end
      return ""
    end,
    stdin = { read = function() return nil end },
  }
  tty:rawmode(true)
  t.eq(tty:read(100), "", "nil on a tty is a timeout, not EOF")

  local pipe = stty.new{ exec = function() return "" end, stdin = { read = function() return nil end } }
  pipe:rawmode(true)
  t.eq(pipe:read(100), nil, "nil without a tty is EOF")

  -- regression: a zero-sized terminal falls back like the native driver
  local zero = stty.new{ exec = function(cmd)
    if cmd == "stty size" then return "0 0" end
    return ""
  end }
  local zw, zh = zero:size()
  t.eq(zw, 80, "zero cols fall back to 80")
  t.eq(zh, 24, "zero rows fall back to 24")
end
