package = "harth-native"
version = "scm-1"
source = { url = "git+https://gitlab.com/jorgeluisrezende/harth.git" }
description = { summary = "Native POSIX terminal driver for harth", license = "MIT" }
dependencies = { "lua >= 5.4" }
build = { type = "builtin", modules = { harth_native = { sources = "native/harth_native.c" } } }
