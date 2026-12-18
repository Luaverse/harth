-- harth.program: the Elm loop tying init, update, view and a driver together.
-- Zero-dependency, Lua 5.4.
--
-- program.new(spec) runs init once and returns a Program. Each Program:step()
-- reads input, dispatches messages, runs commands and due timers, and repaints
-- only when something changed. Program:run() loops step() until the program
-- quits, restoring the terminal even when update or view raises.
--
-- A spec is { init, update, view, driver }:
--   init()             -> model, cmd?
--   update(msg, model) -> model, cmd?
--   view(model, size)  -> Buffer      (size = { w = width, h = height })
--   driver             -> see below
--
-- view must return a fresh Buffer each frame: the program keeps the last one
-- to diff against, so returning a cached table would freeze the UI.
--
-- The driver is duck-typed: read(timeout_ms) -> string ("" on timeout) or nil
-- on EOF; write(s); size() -> w, h; rawmode(on); optional now_ms() -> number.

local input = require("harth.input")
local msg = require("harth.msg")
local render = require("harth.render")

local program = {}
local Program = {}
Program.__index = Program

local ENTER_ALT = "\27[?1049h\27[?25l"
local LEAVE_ALT = "\27[?25h\27[?1049l"
local MAX_WAIT_MS = 100 -- longest a read may block before we poll size/timers

local function push(list, item)
  list[#list + 1] = item
end

local function push_all(list, items)
  for _, item in ipairs(items) do push(list, item) end
end

-- A command may return a message, a list of messages, or nothing.
local function push_cmd_result(list, result)
  if type(result) ~= "table" then return end
  if result.type ~= nil then
    push(list, result)
  else
    push_all(list, result)
  end
end

function program.new(spec)
  assert(type(spec) == "table", "program.new expects a spec table")
  for _, name in ipairs({ "init", "update", "view", "driver" }) do
    assert(spec[name] ~= nil, "program spec is missing " .. name)
  end
  local self = setmetatable({
    driver = spec.driver,
    init = spec.init,
    update = spec.update,
    view = spec.view,
    parser = input.new(),
    inbox = {}, -- messages waiting for update
    cmds = {}, -- commands waiting to run
    timers = {}, -- { due = ms, msg = Msg, every = ms? }
    clock = 0, -- virtual clock, used when the driver has no now_ms
    running = true,
    started = false,
    closed = false,
    dirty = false,
    last = nil, -- last rendered Buffer
    w = nil,
    h = nil,
  }, Program)
  local model, c = self.init()
  self.model = model
  if c then push(self.cmds, c) end
  return self
end

function Program:send(m)
  push(self.inbox, m)
  return self
end

function Program:quit()
  return self:send(msg.quit())
end

function Program:setup()
  if self.started then return end
  self.started = true
  self.driver:rawmode(true)
  self.driver:write(ENTER_ALT)
end

function Program:cleanup()
  if self.closed or not self.started then return end
  self.closed = true
  self.driver:write(LEAVE_ALT)
  self.driver:rawmode(false)
end

-- Current time in ms: the driver's clock when it has one, otherwise a virtual
-- clock advanced by each timed-out read.
function Program:now()
  if self.driver.now_ms then return self.driver:now_ms() end
  return self.clock
end

-- How long the next read may block: 100ms, or less when a timer is nearer.
function Program:wait_ms(now)
  local wait = MAX_WAIT_MS
  for _, timer in ipairs(self.timers) do
    local delay = timer.due - now
    if delay < wait then wait = delay end
  end
  return math.max(0, wait)
end

-- The effect context handed to commands.
function Program:context(now)
  return {
    after = function(ms, m)
      push(self.timers, { due = now + ms, msg = m })
    end,
    every = function(ms, m)
      push(self.timers, { due = now + ms, msg = m, every = ms })
    end,
    quit = function()
      push(self.inbox, msg.quit())
    end,
  }
end

-- Deliver every timer due at `now`: one-shot timers are dropped, repeating
-- ones rescheduled (skipping missed ticks so a long stall cannot burst).
-- Returns how many fired.
function Program:fire_timers(now)
  local fired = 0
  local keep = {}
  for _, timer in ipairs(self.timers) do
    if timer.due <= now then
      push(self.inbox, timer.msg)
      fired = fired + 1
      if timer.every and timer.every > 0 then
        local due = timer.due + timer.every
        if due <= now then due = now + timer.every end
        timer.due = due
        push(keep, timer)
      end
    else
      push(keep, timer)
    end
  end
  self.timers = keep
  return fired
end

-- Deliver messages and run commands until nothing is left for this instant.
-- Stops as soon as a quit message has been delivered to update.
function Program:process(now)
  while self.running do
    if #self.inbox > 0 then
      local m = table.remove(self.inbox, 1)
      self.dirty = true
      local model, c = self.update(m, self.model)
      self.model = model
      if c then push(self.cmds, c) end
      if m.type == "quit" then self.running = false end
    elseif #self.cmds > 0 then
      local c = table.remove(self.cmds, 1)
      push_cmd_result(self.inbox, c(self:context(now)))
    elseif self:fire_timers(now) == 0 then
      break
    end
  end
end

-- Paint the current view. `last` is the buffer on screen; a nil `last` (first
-- frame, or after a resize) makes render.diff produce a full repaint. A
-- buffer smaller than the last one (width or height) cannot be expressed as a
-- diff, so it clears the screen and repaints everything instead.
function Program:render()
  if not (self.dirty or self.last == nil) then return end
  local buf = self.view(self.model, { w = self.w, h = self.h })
  if buf == self.last then
    error("harth.program: view must return a fresh Buffer each frame", 2)
  end
  local out
  if self.last and (buf.w < self.last.w or buf.h < self.last.h) then
    out = "\27[2J" .. render.full(buf)
  else
    out = render.diff(self.last, buf)
  end
  self.last = buf
  self.dirty = false
  if out ~= "" then self.driver:write(out) end
end

-- One loop iteration: read, dispatch, run effects, repaint. Returns false
-- once the program has finished (the terminal is restored before that).
function Program:step()
  if not self.running then
    self:cleanup()
    return false
  end
  self:setup()

  local now = self:now()
  local wait = self:wait_ms(now)
  local bytes = self.driver:read(wait)
  if bytes == "" and not self.driver.now_ms then
    self.clock = self.clock + wait
  end
  now = self:now()

  if bytes == nil then
    push(self.inbox, msg.quit())
  else
    if bytes == "" then push_all(self.inbox, self.parser:flush()) end
    push_all(self.inbox, self.parser:feed(bytes))
  end

  local w, h = self.driver:size()
  if w ~= self.w or h ~= self.h then
    self.w, self.h = w, h
    self.last = nil -- shrinking is not expressible as a diff: repaint all
    push(self.inbox, msg.resize(w, h))
  end

  self:process(now)

  if not self.running then
    self:cleanup()
    return false
  end
  self:render()
  return true
end

-- Loop step() until the program quits. The terminal is restored whether the
-- loop ends normally or update/view raises, and the error is rethrown.
function Program:run()
  local ok, err = pcall(function()
    while self:step() do end
  end)
  self:cleanup()
  if not ok then error(err, 0) end
end

return program
