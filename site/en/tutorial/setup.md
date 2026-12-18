## Installing harth

From the repository checkout:

```sh
luarocks make harth-scm-1.rockspec
```

Or just run the examples from the repo root, where the default
`package.path` (`./?.lua`) already finds the module.

Check it:

```sh
lua -e 'print(require("harth") ~= nil)'
```

(Run from the repo root if you did not install it with luarocks.)

## The first program

Create `hello.lua`:

```lua
local harth = require("harth")
local layout = harth.layout

local app = {}

function app.init()
  return {}
end

function app.update(m, model)
  if m.type == "key" and m.name == "q" then
    return model, harth.cmd.quit()
  end
  return model
end

function app.view(model, size)
  return layout.place(size.w, size.h, layout.text("hello, harth"), "center", "middle")
end

app.driver = harth.drivers.stty.new()

harth.program.new(app):run()
```

Run it with `lua hello.lua`: "hello, harth" is centered on screen, and `q`
quits.

What happened: `harth.program.new(app)` builds the loop; `:run()` sets the
terminal up (alternate screen, raw mode), calls `init`, draws `view` and
keeps reading the keyboard until someone asks for `cmd.quit()`. On exit the
terminal is restored.
