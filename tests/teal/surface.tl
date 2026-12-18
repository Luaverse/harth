-- Touches every public name of the harth module. tl check proves each name
-- is declared in harth.d.tl; the runtime drift test proves the reverse.
local harth = require("harth")

local _ = harth.program.new
local _ = harth.cmd.quit
local _ = harth.cmd.batch
local _ = harth.cmd.tick
local _ = harth.cmd.every
local _ = harth.cmd.run
local _ = harth.msg.key
local _ = harth.msg.resize
local _ = harth.msg.quit
local _ = harth.key.matches
local _ = harth.key.text
