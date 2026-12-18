local program = require("harth.program")
local layout = require("harth.layout")
local msg = require("harth.msg")
local cmd = require("harth.cmd")

local function fake_driver(size)
  local d = {
    input = {},
    written = {},
    rawmode_calls = {},
    clock = 0,
    term_size = size or { 20, 3 },
  }
  function d:read(timeout)
    if #self.input > 0 then return table.remove(self.input, 1) end
    self.clock = self.clock + timeout
    if self.eof then return nil end
    return ""
  end
  function d:write(s) self.written[#self.written + 1] = s end
  function d:size() return self.term_size[1], self.term_size[2] end
  function d:rawmode(on) self.rawmode_calls[#self.rawmode_calls + 1] = on end
  function d:now_ms() return self.clock end
  return d
end

local function counter_spec(driver, opts)
  opts = opts or {}
  return {
    driver = driver,
    init = function() return { n = 0 } end,
    update = function(m, model)
      if m.type == "key" and m.name == "+" then model.n = model.n + 1 end
      if m.type == "quit" or (m.type == "key" and m.name == "q") then return model, cmd.quit() end
      if opts.on_update then opts.on_update(m) end
      return model
    end,
    view = function(model, size)
      return layout.text(("n=%d"):format(model.n))
    end,
  }
end

return function(t)
  -- initial render + alt screen setup
  local d = fake_driver()
  local p = program.new(counter_spec(d))
  t.eq(p:step(), true, "step runs")
  local first = table.concat(d.written)
  t.eq(first:find("\27[?1049h", 1, true) ~= nil, true, "enters alt screen")
  t.eq(first:find("\27[?25l", 1, true) ~= nil, true, "hides cursor")
  t.eq(first:find("n=0", 1, true) ~= nil, true, "renders initial view")
  t.eq(d.rawmode_calls[1], true, "raw mode on")

  -- key dispatch
  d.input[1] = "+"
  p:step()
  local after_key = table.concat(d.written)
  t.eq(after_key:sub(#first + 1), "\27[1;3H1", "key updates model via cell diff")

  -- quit restores the terminal
  d.input[1] = "q"
  p:step()
  local last = table.concat(d.written)
  t.eq(last:find("\27[?25h", 1, true) ~= nil, true, "shows cursor on exit")
  t.eq(last:find("\27[?1049l", 1, true) ~= nil, true, "leaves alt screen")
  t.eq(d.rawmode_calls[#d.rawmode_calls], false, "raw mode off")

  -- timer delivery
  local d2 = fake_driver()
  local fired = 0
  local p2 = program.new({
    driver = d2,
    init = function() return {}, cmd.tick(100) end,
    update = function(m) if m.type == "tick" then fired = fired + 1 end return {} end,
    view = function() return layout.text("x") end,
  })
  p2:step() -- runs init cmd, no time yet
  t.eq(fired, 0, "timer not fired yet")
  for _ = 1, 3 do p2:step() end -- reads advance the clock by 100ms each
  t.eq(fired, 1, "timer fired after 100ms")

  -- resize delivered (Review Focus #3)
  local d3 = fake_driver()
  local got_resize
  local p3 = program.new({
    driver = d3,
    init = function() return {} end,
    update = function(m) if m.type == "resize" then got_resize = { m.w, m.h } end return {} end,
    view = function() return layout.text("x") end,
  })
  p3:step()
  d3.term_size = { 40, 10 }
  p3:step()
  t.eq(got_resize[1], 40, "resize width delivered")
  t.eq(got_resize[2], 10, "resize height delivered")

  -- EOF quits (Review Focus #5)
  local d4 = fake_driver()
  d4.eof = true
  local p4 = program.new(counter_spec(d4))
  p4:step()
  t.eq(p4:step(), false, "EOF ends the program")

  -- crash restores the terminal and rethrows (Review Focus #2)
  local d5 = fake_driver()
  local p5 = program.new({
    driver = d5,
    init = function() return {} end,
    update = function() error("boom") end,
    view = function() return layout.text("x") end,
  })
  d5.input[1] = "x"
  local ok, err = pcall(function() p5:run() end)
  t.eq(ok, false, "error propagates")
  t.eq(tostring(err):find("boom", 1, true) ~= nil, true, "original error kept")
  t.eq(d5.rawmode_calls[#d5.rawmode_calls], false, "raw mode restored after crash")

  -- unchanged frames emit no paint bytes
  local d6 = fake_driver()
  local p6 = program.new(counter_spec(d6))
  p6:step()
  local n_written = #d6.written
  p6:step() -- no input, no change
  t.eq(#d6.written, n_written, "unchanged frame writes nothing")

  -- shrinking the view buffer must clear and repaint, not diff (final review
  -- #1). The write log is checked because the headless screen() only sees the
  -- virtual terminal, which would hide stale cells anyway.
  local d7 = fake_driver()
  local p7 = program.new({
    driver = d7,
    init = function() return { n = 10 } end,
    update = function(m, model)
      if m.type == "key" and m.name == "-" then model.n = model.n - 1 end
      return model
    end,
    view = function(model) return layout.text("n=" .. model.n) end,
  })
  p7:step()
  local painted7 = #d7.written
  d7.input[1] = "-"
  p7:step()
  local repaint7 = d7.written[painted7 + 1] or ""
  t.eq(repaint7:sub(1, 4), "\27[2J", "width shrink clears the screen")
  t.eq(repaint7:find("\27[1;1Hn=9", 1, true) ~= nil, true, "width shrink repaints every cell")

  -- the same for a height shrink: the dropped row must disappear
  local d8 = fake_driver()
  local p8 = program.new({
    driver = d8,
    init = function() return { lines = { "a", "b" } } end,
    update = function(m, model) if m.type == "key" then model.lines = { "a" } end return model end,
    view = function(model)
      local parts = {}
      for _, line in ipairs(model.lines) do parts[#parts + 1] = layout.text(line) end
      return layout.vjoin(table.unpack(parts))
    end,
  })
  p8:step()
  local painted8 = #d8.written
  d8.input[1] = "x"
  p8:step()
  local repaint8 = d8.written[painted8 + 1]
  t.eq(repaint8 and repaint8:sub(1, 4), "\27[2J", "height shrink clears the screen")

  -- reusing one buffer in view silently freezes the UI, so it must raise
  -- (final review #2)
  local d9 = fake_driver()
  local cached = layout.text("cached")
  local p9 = program.new({
    driver = d9,
    init = function() return {} end,
    update = function() return {} end,
    view = function() return cached end,
  })
  p9:step()
  d9.input[1] = "x"
  local ok9, err9 = pcall(function() p9:step() end)
  t.eq(ok9, false, "reused view buffer raises")
  t.eq(tostring(err9):find("fresh Buffer", 1, true) ~= nil, true, "error explains the fresh-buffer contract")
end
