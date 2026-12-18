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

local _ = harth.width.string
local _ = harth.width.char
local _ = harth.width.utf8_decode
local _ = harth.width.utf8_encode
local _ = harth.buffer.new
local _ = harth.layout.text
local _ = harth.layout.hjoin
local _ = harth.layout.vjoin
local _ = harth.layout.box
local _ = harth.layout.place
local _ = harth.layout.wrap
local _ = harth.layout.truncate
local _ = harth.style.define
local _ = harth.style.sgr
local _ = harth.style.none
local _ = harth.style.reset
local _ = harth.ui.text
local _ = harth.ui.box
local _ = harth.ui.define
local _ = harth.keymap.new
local _ = harth.components.list.new
local _ = harth.components.viewport.new
local _ = harth.components.textinput.new
local _ = harth.components.help.new
local _ = harth.test.harness.new
local _ = harth.drivers.stty.new

local _ = harth.style.set_profile
local _ = harth.style.profile
local _ = harth.ui.hjoin
local _ = harth.ui.vjoin
local _ = harth.ui.place
local _ = harth.ui.wrap
local _ = harth.ui.truncate
local _ = harth.ui.sgr
local _ = harth.ui.none
local _ = harth.ui.reset
