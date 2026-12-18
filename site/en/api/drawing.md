# Drawing: buffer, layout, style, width

## `harth.buffer`

- `buffer.new(w, h) -> Buffer` - fields `w`, `h`, `rows` (`rows[y][x] = { ch, style }`).

Methods:

- `Buffer:set(x, y, text, style_id)` - write text (width-aware, clips).
- `Buffer:fill(x, y, w, h, ch, style_id)`
- `Buffer:row(y) -> string` - the row as ANSI.
- `Buffer:resize(w, h)`, `Buffer:clone()`, `Buffer:equal(other)`
- `Buffer:text() -> string` - plain-text dump (rows right-trimmed).

## `harth.layout`

All take/return `Buffer`:

- `layout.text(str, style_id?)`
- `layout.hjoin(...)`, `layout.vjoin(...)`
- `layout.box{ child?, width?, height?, border?, padding?, style_id? }` - `border`: `"rounded" | "normal" | "none"`.
- `layout.place(w, h, block, halign?, valign?)` - `"left"|"center"|"right"`, `"top"|"middle"|"bottom"`.
- `layout.wrap(block, width)`, `layout.truncate(block, width)`

## `harth.style`

- `style.none` - id 0.
- `style.define(spec) -> id` - interned; `spec`: `fg`/`bg` (`"#rrggbb"` or 0-255) plus `bold`, `dim`, `italic`, `underline`, `blink`, `reverse`, `strikethrough`.
- `style.sgr(id, profile?) -> string`, `style.reset -> "\27[0m"`.
- `style.set_profile(p)` / `style.profile()` - `"truecolor" | "256" | "16"`.

## `harth.width`

- `width.string(s) -> columns`
- `width.char(cp) -> columns` (0, 1 or 2)
- `width.utf8_decode(s, i) -> cp, next_i?` (nil if invalid/incomplete)
- `width.utf8_encode(cp) -> string`

## `harth.ui`

`harth.ui` = every `layout` function + `style` (for view code):

```lua
harth.ui.text("x", harth.ui.define{ bold = true })
```
