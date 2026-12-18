# Layout and style

## Layout

Functions that compose Buffers into Buffers:

```lua
local layout = harth.layout

layout.text("abc\n漢字")                     -- text -> Buffer (max width)
layout.hjoin(left, right)                     -- side by side
layout.vjoin(top, bottom)                     -- stacked
layout.box{ child = b, border = "rounded", padding = 1 }
layout.place(80, 24, b, "center", "middle")   -- position within a screen size
layout.wrap(b, 20)                            -- wrap by width (never splits a wide char)
layout.truncate(b, 20)                        -- cut to width
```

`layout.box` accepts `border = "rounded" | "normal" | "none"`, `padding`
(a number or `{top, right, bottom, left}`), `width`/`height` and a
`style_id` for the border.

## Style

```lua
local S = harth.style

local title = S.define{ bold = true, fg = "#9ece6a" }
local alert = S.define{ fg = "#f7768e", underline = true }
local plain = S.none
```

`define` interns the style and returns an integer id - compare ids (cheap)
instead of tables. Attributes: `bold`, `dim`, `italic`, `underline`,
`blink`, `reverse`, `strikethrough`; colors `fg`/`bg` as `"#rrggbb"` or a
0-255 index.

The color profile is detected from the terminal (`truecolor`, `256` or
`16`) and can be forced with `S.set_profile("256")` - handy in tests.

## `harth.ui`

For view code, `harth.ui` merges layout and style into one table:

```lua
local ui = harth.ui
return ui.place(size.w, size.h, ui.text("hi", ui.define{ bold = true }), "center", "middle")
```
