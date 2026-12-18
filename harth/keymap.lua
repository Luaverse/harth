-- harth.keymap: key bindings with help text.
-- Zero-dependency, Lua 5.4.
--
-- A Keymap is { bindings } where each binding is
-- { keys = { string... }, help = string, action = function? }. match returns
-- the first binding with a key matching the message; short_help renders one
-- "keys help" entry per binding, keys joined by "/" and entries by " • ".

local key = require("harth.key")

local keymap = {}
local Keymap = {}
Keymap.__index = Keymap

function keymap.new(bindings)
  assert(type(bindings) == "table", "keymap.new expects a table of bindings")
  for i = 1, #bindings do
    local binding = bindings[i]
    assert(type(binding) == "table", "binding " .. i .. " must be a table")
    assert(
      type(binding.keys) == "table" and #binding.keys > 0,
      "binding " .. i .. " needs a non-empty keys list"
    )
    assert(type(binding.help) == "string", "binding " .. i .. " needs a help string")
    assert(
      binding.action == nil or type(binding.action) == "function",
      "binding " .. i .. " action must be a function"
    )
  end
  return setmetatable({ bindings = bindings }, Keymap)
end

-- First binding whose keys match the message, or nil.
function Keymap:match(msg)
  for i = 1, #self.bindings do
    local binding = self.bindings[i]
    for j = 1, #binding.keys do
      if key.matches(msg, binding.keys[j]) then
        return binding
      end
    end
  end
  return nil
end

-- One-line summary, e.g. "up/k up • down/j down • q quit".
function Keymap:short_help()
  local parts = {}
  for i = 1, #self.bindings do
    local binding = self.bindings[i]
    parts[i] = table.concat(binding.keys, "/") .. " " .. binding.help
  end
  return table.concat(parts, " • ")
end

return keymap
