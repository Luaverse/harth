# harth

A Lua-native terminal UI framework. Zero dependencies, pure Lua 5.4, POSIX terminals.

harth gives you a styled cell buffer, composable layout, an Elm-style program
loop with timers and resize handling, reusable components and a headless test
harness. Nothing to compile, no curses.

## Status

v0.1. The core is complete, and the optional native driver ships as a separate
rock (`harth-native`, built from `native/`).

## Install

From a checkout (the rock is not published yet):

```sh
luarocks make harth-scm-1.rockspec
```

Or just add the repository root to `package.path`:

```lua
package.path = "./?.lua;./?/init.lua;" .. package.path
local harth = require("harth")
```

## Quickstart

```lua
local harth = require("harth")
local ui = harth.ui

local spec = {
  init = function() return { n = 0 } end,
  update = function(m, model)
    if m.type == "key" and m.name == "+" then model.n = model.n + 1 end
    if m.type == "key" and m.name == "q" then return model, harth.cmd.quit() end
    return model
  end,
  view = function(model, size)
    return ui.place(size.w, size.h, ui.text("count: " .. model.n), "center", "middle")
  end,
  driver = harth.drivers.stty.new(),
}

harth.program.new(spec):run()
```

Three runnable examples live in `examples/`: `counter.lua`, `filter-list.lua`
and `tasks.lua` - a complete small task manager (add, toggle, filter, delete
with confirmation, persistence, detail pane, help) that works as a template
for a real app. Run them with `lua examples/counter.lua`; each also exports
its program spec so tests can drive it headless.

## Using from Teal

harth ships type declarations for the aggregate module: `harth.d.tl` is
installed next to the Lua modules, so a Teal project with the rock on its
path gets types for `require("harth")` automatically.

```teal
local harth = require("harth")

local spec: harth.Spec<Model> = { ... }
```

`examples/teal/counter.tl` is the counter example in Teal; check it with
`tl check examples/teal/counter.tl`.

- Only the aggregate module is declared. `require("harth.buffer")` and other
  sub-module requires are untyped for now.
- Teal has no optional parameters, so pass `nil` for optional arguments:
  `harth.layout.text("x", nil)`, `harth.drivers.stty.new(nil)`.
- Module resolution follows `TL_PATH` (patterns like `LUA_PATH`), e.g.
  `TL_PATH="/path/to/rock/share/lua/5.4/?.lua;/path/to/rock/share/lua/5.4/?/init.lua" tl check app.tl`.

## Architecture

- `harth.width` - UTF-8 decoding and display width.
- `harth.style` - interned styles, rendered to SGR for truecolor, 256 or 16 colors.
- `harth.buffer` - a grid of styled cells, the one currency every widget shares.
- `harth.layout` - text, hjoin, vjoin, box, place, wrap, truncate.
- `harth.render` - frame diffing into ANSI output.
- `harth.input` - incremental key parser (escape sequences and UTF-8 split across reads).
- `harth.key` / `harth.keymap` - key matching, text extraction, bindings with help text.
- `harth.msg` / `harth.cmd` - message constructors and command combinators.
- `harth.program` - the Elm loop: init/update/view, timers, resize, terminal restore.
- `harth.components` - list (filter + pagination), viewport, textinput, help.
- `harth.test.harness` - headless driver for tests.
- `harth.drivers.stty` - the default pure-Lua terminal driver.
- `harth.drivers.native` - optional wrapper around the `harth-native` C module.

The public API is one table: `require("harth")` exposes the modules above
except `harth.render` and `harth.input`, which are internal, plus `harth.ui`
(layout functions + style) for view code.

## Testing

```sh
lua tests/run.lua
```

Every `tests/unit/*_spec.lua` file is picked up; each returns
`function(t)` and asserts with `t.eq(actual, expected, name)`.

CI (`.gitlab-ci.yml`) runs the same command on `lua:5.4`, plus a Teal job
that type-checks `harth.d.tl`, `tests/teal/surface.tl` and
`examples/teal/counter.tl` with the latest Teal from luarocks.

## Roadmap

- Per-module Teal declarations (sub-module requires).
- LuaJIT support.
- Windows terminals.
- Mouse and paste events.
- Performance work on large buffers.
