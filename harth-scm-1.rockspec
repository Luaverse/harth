package = "harth"
version = "scm-1"
source = { url = "git+https://gitlab.com/jorgeluisrezende/harth.git" } -- adjust to the real remote in Task 16
description = {
  summary = "A Lua-native terminal UI framework",
  license = "MIT",
}
dependencies = { "lua >= 5.4" }
build = { type = "builtin", modules = { harth = "harth/init.lua" } }
