# Installation

## Requirements

- Lua 5.4 (the only officially supported runtime)
- A POSIX terminal (Linux/macOS)

## With luarocks

From the repository checkout:

```sh
luarocks make harth-scm-1.rockspec
```

The native driver is a separate, optional rock:

```sh
luarocks make native/harth-native-scm-1.rockspec
```

## Without installing

Point `package.path` at the repo root:

```lua
package.path = "./?.lua;./?/init.lua;" .. package.path
local harth = require("harth")
```

## First program

```lua
local harth = require("harth")

local app = {
  init = function() return {} end,
  update = function(m, model)
    if m.type == "key" and m.name == "q" then return model, harth.cmd.quit() end
    return model
  end,
  view = function(model, size)
    return harth.layout.place(size.w, size.h, harth.layout.text("hello!"), "center", "middle")
  end,
  driver = harth.drivers.stty.new(),
}

harth.program.new(app):run()
```

## Teal

harth ships `harth.d.tl` with the rock, so Teal projects get types for
`require("harth")` automatically. See the repository README for details.
