# Desenho: buffer, layout, style, width

## `harth.buffer`

- `buffer.new(w, h) -> Buffer` - campos `w`, `h`, `rows` (`rows[y][x] = { ch, style }`).

Métodos:

- `Buffer:set(x, y, text, style_id)` - escreve texto (largura-aware, recorta).
- `Buffer:fill(x, y, w, h, ch, style_id)`
- `Buffer:row(y) -> string` - a linha como ANSI.
- `Buffer:resize(w, h)`, `Buffer:clone()`, `Buffer:equal(other)`
- `Buffer:text() -> string` - dump em texto puro (linhas sem espaços à direita).

## `harth.layout`

Todas recebem/devem devolver `Buffer`:

- `layout.text(str, style_id?)`
- `layout.hjoin(...)`, `layout.vjoin(...)`
- `layout.box{ child?, width?, height?, border?, padding?, style_id? }` - `border`: `"rounded" | "normal" | "none"`.
- `layout.place(w, h, block, halign?, valign?)` - `"left"|"center"|"right"`, `"top"|"middle"|"bottom"`.
- `layout.wrap(block, width)`, `layout.truncate(block, width)`

## `harth.style`

- `style.none` - id 0.
- `style.define(spec) -> id` - internado; `spec`: `fg`/`bg` (`"#rrggbb"` ou 0-255) e `bold`, `dim`, `italic`, `underline`, `blink`, `reverse`, `strikethrough`.
- `style.sgr(id, profile?) -> string`, `style.reset -> "\27[0m"`.
- `style.set_profile(p)` / `style.profile()` - `"truecolor" | "256" | "16"`.

## `harth.width`

- `width.string(s) -> colunas`
- `width.char(cp) -> colunas` (0, 1 ou 2)
- `width.utf8_decode(s, i) -> cp, next_i?` (nil se inválido/incompleto)
- `width.utf8_encode(cp) -> string`

## `harth.ui`

`harth.ui` = todas as funções de `layout` + `style` (para código de view):

```lua
harth.ui.text("x", harth.ui.define{ bold = true })
```
