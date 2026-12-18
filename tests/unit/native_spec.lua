local native = require("harth.drivers.native")

return function(t)
  -- the C module is required lazily: loading the wrapper needs no native rock
  t.eq(package.loaded["harth_native"], nil, "harth_native is required lazily")

  local calls = {}
  local fake = {
    rawmode = function(on) calls[#calls + 1] = "rawmode:" .. tostring(on) end,
    read = function(timeout) calls[#calls + 1] = "read:" .. timeout return "x" end,
    size = function() return 80, 24 end,
    now_ms = function() return 1234 end,
  }
  local d = native.new{ native = fake }
  d:rawmode(true)
  t.eq(d:read(50), "x", "read delegates")
  local w, h = d:size()
  t.eq(w, 80, "size w")
  t.eq(h, 24, "size h")
  t.eq(d:now_ms(), 1234, "monotonic clock")
  t.eq(table.concat(calls, ","), "rawmode:true,read:50", "delegation order")

  -- functions the native table lacks fall back to harth.drivers.stty
  local real_in, real_out = io.stdin, io.stdout
  local ok, err = pcall(function()
    local written = {}
    io.stdin = { read = function() return "" end }
    io.stdout = { write = function(_, s) written[#written + 1] = s end, flush = function() end }
    local partial = native.new{ native = {} }
    partial:write("hi")
    t.eq(table.concat(written), "hi", "write falls back to stty")
    t.eq(partial:read(10), "", "read falls back to stty")
    t.eq(partial.now_ms, nil, "no clock without a native now_ms")
  end)
  io.stdin, io.stdout = real_in, real_out
  if not ok then error(err, 0) end
end
