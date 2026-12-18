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
      text: Guide
      link: /en/guide/
    - theme: alt
      text: Tutorial
      link: /en/tutorial/
    - theme: alt
      text: Examples
      link: /en/examples/

features:
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="4" width="20" height="16" rx="3"/><path d="M7 9l3 3-3 3"/><path d="M13 15h5"/></svg>'
    title: Pure Lua, zero dependencies
    details: Elm loop, cell buffer, layout and components - all in Lua 5.4 you can read.
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="8" y="3" width="13" height="13" rx="2"/><path d="M4 8v11a2 2 0 0 0 2 2h11"/></svg>'
    title: Diff renderer
    details: Only the bytes that changed reach the terminal. No flicker, no wasted redraws.
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.5 2.5L16 9.5"/></svg>'
    title: Genuinely testable
    details: harth ships a harness - a fake driver that lets you send keys, control the clock and read the screen as text, with no terminal.
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M9 2v5"/><path d="M15 2v5"/><path d="M6 7h12v4a6 6 0 0 1-12 0z"/><path d="M12 17v5"/></svg>'
    title: Pluggable driver
    details: Pure-Lua stty by default; a native POSIX C driver is optional (harth-native).
---

## In use

Real captures of the repo's example apps (the apps' own strings are in Portuguese):

<div class="split">
<div class="split-visual">

<ShotGallery :items='[
  {"label": "counter", "src": "/screenshots/counter.png"},
  {"label": "filter-list", "src": "/screenshots/filter-list.png"},
  {"label": "tasks", "src": "/screenshots/tasks.png"},
  {"label": "snake", "src": "/screenshots/snake.png"}
]' />

</div>
<div class="split-text">

- **counter** - the minimal app: model, update and view.
- **filter-list** - list with a typed filter, viewport and detail pane.
- **tasks** - a complete app: text input, confirmation, help and file persistence.
- **snake** - the tutorial game: timers, collision and game over.

Each one exports its program as a spec, so tests can drive the apps
through the harness - that is what `tests/unit/examples_spec.lua` does.

</div>
</div>

## A simple interface

<div class="split">
<div class="split-text">

**What it does:** opens a box with a counter - `+` and `-` change the number and `q` quits.

Under the hood:

- `harth.program.new{...}` builds the loop and `:run()` drives the terminal: alternate screen, raw mode, and guaranteed restore on exit (errors included).
- `init` returns the initial model, here `{ n = 0 }` - the model is just your table.
- `update` receives every message (`{ type = "key", name = "+" }`, resize, timer...) and mutates the model.
- `view` builds the Buffer: `ui.text` makes lines, `ui.vjoin` stacks them, `ui.box` adds a border and padding, and `ui.place` centers it in the terminal size.
- `cmd.quit()` queues the shutdown; the loop stops after that message goes through `update`.

**Anatomy of a harth interface**

- **Model** - the app state, your table.
- **Msg** - events: key, resize, timer or your own messages.
- **update(msg, model)** - the only function that changes the state.
- **view(model, size) → Buffer** - draws the state; `text`/`vjoin`/`box`/`place` compose and `style` sets colors.
- **Driver** - reads and writes the terminal; the loop (`program`) wires it all.

```
keyboard → driver → input → Msg → update → Model → view → Buffer → render (diff) → driver → terminal
```

</div>
<div class="split-code">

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
      child = ui.vjoin(
        ui.text("counter: " .. model.n),
        ui.text("+/- changes · q quits")
      ),
      border = "rounded",
      padding = 1,
    }
    return ui.place(size.w, size.h, body, "center", "middle")
  end,
  driver = harth.drivers.stty.new(),
}):run()
```

</div>
</div>

## Comparison with other Lua TUI libs

<div class="lib-compare">
<table>
  <thead>
    <tr><th>Lib</th><th>Base</th><th>Model</th><th>Highlights</th><th>Headless testing</th></tr>
  </thead>
  <tbody>
    <tr class="own">
      <td><strong>harth</strong></td>
      <td>pure Lua 5.4</td>
      <td>Elm loop (model / update / view)</td>
      <td>cell diff renderer, components (list, viewport, textinput, help), optional native C driver, Teal</td>
      <td><span class="badge yes">✓ harness</span></td>
    </tr>
    <tr>
      <td><strong>LTUI</strong></td>
      <td>ncurses</td>
      <td>widget and menu tree</td>
      <td>rich widgets (menus, dialogs), used by xmake</td>
      <td><span class="badge muted">—</span></td>
    </tr>
    <tr>
      <td><strong>lua-curses</strong></td>
      <td>ncurses</td>
      <td>low level</td>
      <td>full control, you draw with curses</td>
      <td><span class="badge muted">—</span></td>
    </tr>
    <tr>
      <td><strong>terminal.lua</strong></td>
      <td>pure Lua</td>
      <td>minimalist</td>
      <td>no dependencies, terminal primitives</td>
      <td><span class="badge muted">—</span></td>
    </tr>
    <tr>
      <td><strong>lua-tui</strong></td>
      <td>pure Lua</td>
      <td>prompt helpers</td>
      <td>headers, prompts, progress bars</td>
      <td><span class="badge muted">—</span></td>
    </tr>
  </tbody>
</table>
</div>

Based on what each project publishes today - corrections welcome. harth is POSIX-first (Windows is on the roadmap).

## License

MIT © 2026 Jorge - the full text is in the repository's `LICENSE`.
