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
    details: A built-in headless harness - send keys, control the clock and assert the screen as text.
  - title: Pluggable driver
    details: Pure-Lua stty by default; a native POSIX C driver is optional (harth-native).
---

## In use

Real captures (harness output, not mockups):

**tasks** - the complete example app: filterable list, input, detail pane and persistence:

```
 harth tasks   1/3 done
╭────────────────────────────────────────────────────────────────────╮
│[x] buy coffee                                                      │
│[ ] write harth docs                                                │
│[ ] publish v0.1                                                    │
│                                                                    │
│                                                                    │
│                                                                    │
│                                                                    │
│                                                                    │
╰────────────────────────────────────────────────────────────────────╯
╭────────────────────────────────────────────────────────────────────╮
│Title: publish v0.1                                                 │
│Status: pending                                                     │
│Position: 3 of 3                                                    │
│Total: 3 task(s)                                                    │
╰────────────────────────────────────────────────────────────────────╯

a add • space/enter toggle • d delete • tab detail • ? help • q quit
 done: buy coffee
```

**snake** - the tutorial game:

```
 snake   score: 0
╭──────────────────────────────────────────────────────╮
│●                                                     │
│                                                      │
│                                                      │
│                                                      │
│           ▓▓█                                        │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
╰──────────────────────────────────────────────────────╯
 ←↑↓→/hjkl move · enter restart · q quit
```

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

| | harth | LTUI | lua-curses | terminal.lua | lua-tui |
|---|---|---|---|---|---|
| Dependency | none | ncurses (lua-curses) | ncurses | pure Lua | pure Lua |
| Model | Elm loop (model/update/view) | widget/menu tree | you draw with curses | minimalist UI | prompt helpers |
| Diff renderer | yes (cells) | via ncurses | via ncurses | not documented | no |
| Components | list, viewport, textinput, help | rich widgets (menus, dialogs) | none | basic | headers, prompts, progress |
| Headless testing | built-in harness | not documented | not documented | not documented | not documented |
| Optional native driver | harth-native (C) | C underneath | C | no | no |
| Docs | guide + API + examples + tutorial | not documented | not documented | not documented | not documented |
| Platform | POSIX (Windows on the roadmap) | cross-platform | cross-platform | cross-platform | cross-platform |

Based on what each project publishes today - corrections are welcome.
