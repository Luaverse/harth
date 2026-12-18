# Components

All live under `harth.components` and follow the same pattern: `new(opts)`
returns a component with `:update(msg, state)` (mutates and returns the
state, plus a `handled` flag) and `:view(state) -> Buffer`.

## `harth.components.list`

```lua
local l = harth.components.list.new{
  items = { ... },
  delegate = function(item, index, selected) return "text" or buffer end,
  filter = function(items, text) return filtered end, -- optional
  width = 40, height = 10,
}
local state = { filter = "", cursor = 1, offset = 0 }
state, handled, event = l:update(msg, state)  -- event = {type="choose", item, index} on enter
local buf = l:view(state)
```

Keys: `up/k`, `down/j`, `pgup`, `pgdn`, `enter` (choose), text extends the
filter, `backspace` shortens it. The selection is drawn reversed.

## `harth.components.viewport`

```lua
local vp = harth.components.viewport.new{ width = 40, height = 10 }
local state = { y = 1, content = buffer }
state, handled = vp:update(msg, state)  -- up/k, down/j, pgup, pgdn, home, end
local buf = vp:view(state)
```

## `harth.components.textinput`

```lua
local ti = harth.components.textinput.new{ placeholder = "search", width = 30 }
local state = { value = "", cursor = 1 }  -- cursor in bytes, always on a UTF-8 boundary
state, handled = ti:update(msg, state)
local buf = ti:view(state)
```

Keys: printable text, `backspace`, `delete`, `left`, `right`, `home`, `end`.

## `harth.components.help`

```lua
local h = harth.components.help.new(bindings)
local short = h:view(width)  -- one line: "a add • space toggle ..."
local full = h:full(width)   -- one binding per line
```
