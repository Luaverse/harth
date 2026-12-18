# Layout e estilo

## Layout

Funções que compõem Buffers em Buffers:

```lua
local layout = harth.layout

layout.text("abc\n漢字")                     -- texto -> Buffer (largura máxima)
layout.hjoin(left, right)                     -- lado a lado
layout.vjoin(top, bottom)                     -- empilhado
layout.box{ child = b, border = "rounded", padding = 1 }
layout.place(80, 24, b, "center", "middle")   -- posiciona no tamanho da tela
layout.wrap(b, 20)                            -- quebra por largura (nunca parte um wide char)
layout.truncate(b, 20)                        -- corta na largura
```

`layout.box` aceita `border = "rounded" | "normal" | "none"`, `padding`
(número ou `{top, right, bottom, left}`), `width`/`height` e `style_id`
para a borda.

## Estilo

```lua
local S = harth.style

local title = S.define{ bold = true, fg = "#9ece6a" }
local alert = S.define{ fg = "#f7768e", underline = true }
local plain = S.none
```

`define` interna o estilo e devolve um id inteiro - compare ids (barato) em
vez de tabelas. Atributos: `bold`, `dim`, `italic`, `underline`, `blink`,
`reverse`, `strikethrough`; cores `fg`/`bg` como `"#rrggbb"` ou índice 0-255.

O perfil de cor é detectado do terminal (`truecolor`, `256` ou `16`) e pode
ser forçado com `S.set_profile("256")` - útil em testes.

## `harth.ui`

Para o código de view, `harth.ui` junta layout e estilo numa tabela só:

```lua
local ui = harth.ui
return ui.place(size.w, size.h, ui.text("oi", ui.define{ bold = true }), "center", "middle")
```
