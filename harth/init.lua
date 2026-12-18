-- harth: the public API surface.
-- Zero-dependency, Lua 5.4.
--
-- Requiring this module loads every shipped module once and exposes it under
-- one table:
--
--   harth.program    the Elm loop
--   harth.cmd        command combinators
--   harth.msg        message constructors
--   harth.key        key matching and text extraction
--   harth.keymap     key bindings with help text
--   harth.width      UTF-8 and display width
--   harth.buffer     the styled cell grid
--   harth.layout     composition toolkit for buffers
--   harth.style      interned styles and SGR rendering
--   harth.ui         layout functions + style, for view code
--   harth.components.{list, viewport, textinput, help}
--   harth.test.harness
--   harth.drivers.stty
--
-- harth.drivers.native is optional (the harth-native rock) and is not loaded
-- here, so the core stays pure Lua.

local harth = {
  program = require("harth.program"),
  cmd = require("harth.cmd"),
  msg = require("harth.msg"),
  key = require("harth.key"),
  keymap = require("harth.keymap"),
  width = require("harth.width"),
  buffer = require("harth.buffer"),
  layout = require("harth.layout"),
  style = require("harth.style"),
  components = {
    list = require("harth.components.list"),
    viewport = require("harth.components.viewport"),
    textinput = require("harth.components.textinput"),
    help = require("harth.components.help"),
  },
  test = {
    harness = require("harth.test.harness"),
  },
  drivers = {
    stty = require("harth.drivers.stty"),
  },
}

-- harth.ui: one namespace for view code, the layout functions plus style.
local ui = {}
for name, value in pairs(harth.layout) do ui[name] = value end
for name, value in pairs(harth.style) do ui[name] = value end
harth.ui = ui

return harth
