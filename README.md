<p align="center">
  <img src="website/public/logo.svg" alt="harth logo" width="110">
</p>

<h1 align="center">harth</h1>

<p align="center">
  A Lua-native terminal UI framework. Zero dependencies, pure Lua 5.4, POSIX terminals.
</p>

harth gives you a styled cell buffer, composable layout, an Elm-style program
loop with timers and resize handling, reusable components and a headless test
harness. Nothing to compile, no curses.

<p align="center">
  <img src="website/public/screenshots/tasks.png" alt="the tasks example running" width="640">
</p>

## Status

v0.1, complete: pure-Lua core, components, headless harness, Teal type
declarations, documentation site (PT/EN) and tutorial. The optional native
driver ships as a separate rock (`harth-native`, built from `native/`).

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

## Examples

Four runnable examples in `examples/`, from minimal to complete:

| Example | What it shows |
|---|---|
| `counter.lua` | the minimum: model, update, view |
| `filter-list.lua` | list with filter, viewport and detail pane |
| `tasks.lua` | a complete app: input, confirmation, help, file persistence |
| `snake.lua` | the tutorial game: timers, collision, game over |

Run any of them with `lua examples/<name>.lua`; each also exports its program
spec so tests can drive it headless. `examples/teal/counter.tl` is the Teal
version of the counter.

## Documentation

The docs site source lives in `website/` (VitePress), in Portuguese (root) and English
(`/en/`): guide, API reference, examples and the tutorial.

```sh
cd website
npm install
npm run docs:dev    # local server
npm run docs:build  # static build in website/.vitepress/dist
```

The build defaults to `base = "/"` (set `DOCS_BASE` when the site is served
from a subpath, e.g. `DOCS_BASE=/harth/` for a project page).

The built site is committed to `docs/`, which is the folder GitHub Pages
serves (Settings → Pages → deploy from branch `main`, folder `/docs`) at
`https://luaverse.github.io/harth/`. Because the site lives under a subpath,
the Pages build must set the base; after changing the docs source, rebuild
and copy:

```sh
cd website && npm run docs:build:pages && cd ..
rm -rf docs && cp -r website/.vitepress/dist docs && touch docs/.nojekyll
```

## Using from Teal

harth ships type declarations for the aggregate module: `harth.d.tl` is
installed next to the Lua modules, so a Teal project with the rock on its
path gets types for `require("harth")` automatically.

```teal
local harth = require("harth")

local spec: harth.Spec<Model> = { ... }
```

Check the Teal example with `tl check examples/teal/counter.tl`.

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
except `harth.render` (internal) and the optional native driver, plus
`harth.ui` (layout functions + style) for view code.

## Testing

```sh
lua tests/run.lua
```

Every `tests/unit/*_spec.lua` file is picked up; each returns
`function(t)` and asserts with `t.eq(actual, expected, name)`.

CI runs on GitHub Actions: `.github/workflows/tests.yml` runs the suite on
every pull request and on pushes to `main`; `.github/workflows/pages.yml`
builds the docs and deploys them to GitHub Pages
(https://luaverse.github.io/harth/). The Teal checks
(`tl check harth.d.tl tests/teal/surface.tl examples/teal/counter.tl`) run
locally for now.

## Roadmap

- Per-module Teal declarations (sub-module requires).
- LuaJIT support.
- Windows terminals.
- Mouse and paste events.
- Performance work on large buffers.
- More components (table, spinner, progress, textarea).

The docs site's [Roadmap](website/guia/roadmap.md) page carries the same list in
more detail.

## License

MIT © 2026 Jorge - see [LICENSE](LICENSE).
