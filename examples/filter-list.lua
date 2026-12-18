-- examples/filter-list: filter a project list and scroll a notes pane.
--
-- Run it interactively with `lua examples/filter-list.lua`. Requiring this
-- file returns the program spec instead of running it, so tests can drive the
-- app headless with harth.test.harness.

local harth = require("harth")

local layout = harth.layout
local help = harth.components.help
local list = harth.components.list
local textinput = harth.components.textinput
local viewport = harth.components.viewport

local PROJECTS = {
  "harth",
  "harth-native",
  "harth-docs",
  "harth-examples",
  "lua",
  "luarocks",
  "luacheck",
  "busted",
  "serpent",
  "lpeg",
}

local NOTES = layout.text(table.concat({
  "harth is a Lua-native TUI framework.",
  "",
  "Every widget speaks the same",
  "language: a Buffer of cells.",
  "",
  "Type to filter the project list.",
  "Up/down move the selection.",
  "PgUp/PgDn scroll this pane.",
  "",
  "Press q to quit.",
}, "\n"))

local projects = list.new{ items = PROJECTS }
local filter_input = textinput.new{ placeholder = "filter projects" }
local notes = viewport.new{}
local help_line = help.new{
  { keys = { "up", "down" }, help = "select" },
  { keys = { "pgup", "pgdn" }, help = "scroll notes" },
  { keys = { "q" }, help = "quit" },
}

local spec = {
  init = function()
    return {
      input = { value = "", cursor = 1 },
      list = { filter = "", cursor = 1, offset = 0 },
      notes = { content = NOTES, y = 1 },
    }
  end,

  update = function(m, model)
    if m.type == "key" and m.name == "q" then
      return model, harth.cmd.quit()
    end
    if m.type ~= "key" then return model end

    if m.name == "pgup" or m.name == "pgdn" then
      notes:update(m, model.notes)
      return model
    end

    local handled
    model.input, handled = filter_input:update(m, model.input)
    if handled then
      model.list.filter = model.input.value
      model.list.cursor, model.list.offset = 1, 0
      return model
    end

    projects:update(m, model.list)
    return model
  end,

  view = function(model, size)
    local w, h = size.w, size.h
    filter_input.width = w

    local body_h = math.max(0, h - 2)
    local list_w = w // 2
    projects.width, projects.height = list_w, body_h
    notes.width, notes.height = w - list_w, body_h

    local frame = layout.vjoin(
      filter_input:view(model.input),
      layout.hjoin(projects:view(model.list), notes:view(model.notes)),
      help_line:view(w)
    )
    return layout.place(w, h, frame, "left", "top")
  end,

  driver = harth.drivers.stty.new(),
}

if arg and arg[0] and arg[0]:match("filter%-list%.lua$") then
  harth.program.new(spec):run()
end

return spec
