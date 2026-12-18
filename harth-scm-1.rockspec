package = "harth"
version = "scm-1"
-- Placeholder: the repository is local-only for now, so there is no remote to
-- point at. Set the real URL when the project is published.
source = { url = "git+https://gitlab.com/jorgeluisrezende/harth.git" }
description = {
  summary = "A Lua-native terminal UI framework",
  detailed = [[
    harth is a zero-dependency terminal UI framework for Lua 5.4: a styled
    cell buffer, layout composition, an Elm-style program loop with timers
    and resize handling, reusable components (list, viewport, textinput,
    help), a headless test harness and a pure-Lua stty driver.
  ]],
  license = "MIT",
}
dependencies = { "lua >= 5.4" }
build = {
  type = "builtin",
  -- Type declarations ship with the rock; Teal finds them next to the modules.
  install = {
    lua = { "harth.d.tl" },
  },
  modules = {
    harth = "harth/init.lua",
    ["harth.buffer"] = "harth/buffer.lua",
    ["harth.cmd"] = "harth/cmd.lua",
    ["harth.components.help"] = "harth/components/help.lua",
    ["harth.components.list"] = "harth/components/list.lua",
    ["harth.components.textinput"] = "harth/components/textinput.lua",
    ["harth.components.viewport"] = "harth/components/viewport.lua",
    ["harth.drivers.native"] = "harth/drivers/native.lua",
    ["harth.drivers.stty"] = "harth/drivers/stty.lua",
    ["harth.input"] = "harth/input.lua",
    ["harth.key"] = "harth/key.lua",
    ["harth.keymap"] = "harth/keymap.lua",
    ["harth.layout"] = "harth/layout.lua",
    ["harth.msg"] = "harth/msg.lua",
    ["harth.program"] = "harth/program.lua",
    ["harth.render"] = "harth/render.lua",
    ["harth.style"] = "harth/style.lua",
    ["harth.test.harness"] = "harth/test/harness.lua",
    ["harth.width"] = "harth/width.lua",
  },
}
