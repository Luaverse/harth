-- harth.components.help: key binding cheat sheet.
-- Zero-dependency, Lua 5.4.
--
-- A Help wraps a keymap binding list. view renders the one-line short help
-- truncated to width; full renders one line per binding with the key names
-- padded into a column, then the help text, also truncated to width.

local buffer = require("harth.buffer")
local keymap = require("harth.keymap")
local layout = require("harth.layout")
local width = require("harth.width")

local help = {}
local Help = {}
Help.__index = Help

function help.new(bindings)
  return setmetatable({ keymap = keymap.new(bindings) }, Help)
end

-- One-line summary, cut to w columns.
function Help:view(w)
  return layout.truncate(layout.text(self.keymap:short_help()), w)
end

-- One line per binding: padded key names, two spaces, help text.
function Help:full(w)
  local bindings = self.keymap.bindings
  if #bindings == 0 then return layout.truncate(buffer.new(0, 0), w) end
  local keys, keys_w = {}, 0
  for i = 1, #bindings do
    local s = table.concat(bindings[i].keys, "/")
    keys[i] = s
    keys_w = math.max(keys_w, width.string(s))
  end
  local lines = {}
  for i = 1, #bindings do
    local pad = string.rep(" ", keys_w - width.string(keys[i]))
    lines[i] = keys[i] .. pad .. "  " .. bindings[i].help
  end
  return layout.truncate(layout.text(table.concat(lines, "\n")), w)
end

return help
