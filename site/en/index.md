---
layout: home

hero:
  name: harth
  text: Native TUI in Lua
  tagline: A terminal framework in pure Lua 5.4, zero dependencies, made to be read and hacked.
  image:
    src: /logo.svg
    alt: harth
  actions:
    - theme: brand
      text: Get started
      link: /en/guide/
    - theme: alt
      text: "Tutorial: a mini game"
      link: /en/tutorial/

features:
  - title: Pure Lua, zero dependencies
    details: Elm loop, cell buffer, layout and components - all in Lua 5.4 you can read.
  - title: Diff renderer
    details: Only the bytes that changed reach the terminal. No flicker, no wasted redraws.
  - title: Genuinely testable
    details: harth ships a harness - a fake driver that lets you send keys, control the clock and read the screen as text, with no terminal.
  - title: Pluggable driver
    details: Pure-Lua stty by default; a native POSIX C driver is optional (harth-native).
---

## In use

Real captures of the repo's example apps (the apps' own strings are in Portuguese):

<div class="shot-grid">
  <figure><img src="/screenshots/counter.svg" alt="counter"><figcaption>counter - the minimal app</figcaption></figure>
  <figure><img src="/screenshots/filter-list.svg" alt="filter-list"><figcaption>filter-list - list, filter and viewport</figcaption></figure>
  <figure><img src="/screenshots/tasks.svg" alt="tasks"><figcaption>tasks - a complete app with persistence</figcaption></figure>
  <figure><img src="/screenshots/snake.svg" alt="snake"><figcaption>snake - the tutorial game</figcaption></figure>
</div>

## A simple interface

A counter in a box, centered, in ~20 lines:

```lua
local harth = require("harth")
local ui = harth.ui

harth.program.new({
  init = function() return { n = 0 } end,
  update = function(m, model)
    if m.type ~= "key" then return model end
    if m.name == "+" then model.n = model.n + 1 end
    if m.name == "-" then model.n = model.n - 1 end
    if m.name == "q" then return model, harth.cmd.quit() end
    return model
  end,
  view = function(model, size)
    local body = ui.box{
      child = ui.vjoin(ui.text("counter: " .. model.n), ui.text("+/- changes · q quits")),
      border = "rounded",
      padding = 1,
    }
    return ui.place(size.w, size.h, body, "center", "middle")
  end,
  driver = harth.drivers.stty.new(),
}):run()
```

What each piece does:

- `program.new` builds the loop: `init` creates the model, `update` reacts to keys, `view` draws;
- `ui.box` wraps a Buffer with a border and padding; `ui.vjoin` stacks lines; `ui.place` centers it on screen;
- `cmd.quit()` stops the program and the terminal is restored.

## Comparison with other Lua TUI libs

| Lib | Base | Model | Diff | Testing |
|---|---|---|---|---|
| **harth** | pure Lua 5.4 | Elm loop + components | ✅ cells | ✅ harness |
| LTUI | ncurses | widgets/menus | via ncurses | – |
| lua-curses | ncurses | low level | via ncurses | – |
| terminal.lua | pure Lua | minimalist | – | – |
| lua-tui | pure Lua | prompt helpers | – | – |

Legend: ✅ built in · via ncurses = the backend handles it · – not documented. Based on what each project publishes today - corrections welcome. harth is POSIX-first (Windows is on the roadmap).

## License

MIT © 2026 Jorge - the full text is in the repository's `LICENSE`.
