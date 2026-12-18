# Roadmap

What exists and what is planned. Nothing here has a deadline - the order is the intent.

## Done (v0.1)

- Pure-Lua core: Elm loop, cell buffer, diff renderer, layout, styles, input parser.
- Components: filterable and paginated list, viewport, textinput, help/keymap.
- Headless test harness.
- Drivers: `stty` (pure Lua) and native POSIX in C (`harth-native`).
- Teal type declarations (`harth.d.tl`).
- Examples (counter, filter-list, tasks, snake) and this docs site in PT/EN.
- Tutorial: a mini game (Snake) from scratch.

## Next

- **Per-module Teal declarations** (`harth.buffer.d.tl`, ...) for `require("harth.<module>")`.
- **LuaJIT** - compatibility and, with it, a driver to run embedded in Neovim.
- **Windows** - console driver in C in `harth-native`.
- **Mouse and bracketed paste** in the input parser.
- **Performance** - profile the renderer/buffer before any optimization.
- **More components** - table, spinner, progress, textarea.
- **Publishing** - GitLab remote and a real rockspec url.
- **macOS** - verify the native driver build (only Linux has been validated).

## Documentation

- One page per module with complete examples (the API is grouped by area today).
- More tutorials: a full app, a different game, Teal.
- Contribution guide and public changelog.
- Deployed site (GitLab Pages).

## Ideas

- A static site generator in Lua (for docs and tutorials) - on-brand for the Lua community.
- A project dashboard in Lua built with harth.
