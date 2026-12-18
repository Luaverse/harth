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

Real captures from the repo examples (harness output, not mockups):

::: code-group

```txt [counter]
count: 2




+ increment • - decrement • q quit
```

```txt [filter-list]
ha
harth                       harth is a Lua-native TUI fr
harth-native
harth-docs                  Every widget speaks the same
harth-examples              language: a Buffer of cells.

                            Type to filter the project l
                            Up/down move the selection.
                            PgUp/PgDn scroll this pane.

                            Press q to quit.


up/down select • pgup/pgdn scroll notes • q quit
```

```txt [tasks]
 harth tasks   1/3 feitas
╭────────────────────────────────────────────────────────────────────╮
│[x] comprar cafe                                                    │
│[ ] escrever docs do harth                                          │
│[ ] publicar v0.1                                                   │
│                                                                    │
│                                                                    │
│                                                                    │
│                                                                    │
│                                                                    │
╰────────────────────────────────────────────────────────────────────╯
╭────────────────────────────────────────────────────────────────────╮
│Titulo: publicar v0.1                                               │
│Status: pendente                                                    │
│Posicao: 3 de 3                                                     │
│Total: 3 tarefa(s)                                                  │
╰────────────────────────────────────────────────────────────────────╯

a add • space/enter toggle • d delete • tab detail • ? help • q quit
 feita: comprar cafe
```

```txt [snake]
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
 ←↑↓→/hjkl mover · enter reiniciar · q sair
```

:::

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

| Lib | Dependency | Model | Highlights | Headless testing |
|---|---|---|---|---|
| **harth** | none | Elm loop (model/update/view) | cell diff renderer, components (list, viewport, textinput, help), optional native C driver | built-in harness |
| LTUI | ncurses (lua-curses) | widget/menu tree | rich widgets (menus, dialogs), used by xmake | not documented |
| lua-curses | ncurses | you draw with curses | full control, low level | not documented |
| terminal.lua | pure Lua | minimalist UI | no dependencies | not documented |
| lua-tui | pure Lua | prompt helpers | headers, prompts, progress bars | not documented |

Based on what each project publishes today - corrections are welcome. harth is POSIX-first (Windows is on the roadmap).

## License

MIT © 2026 Jorge - the full text is in the repository's `LICENSE`.
