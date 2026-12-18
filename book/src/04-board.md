# O tabuleiro

Toda tela no harth é um **Buffer**: uma grade de células, cada uma com um
caractere e um estilo.

```lua
local board = buffer.new(model.gw, model.gh)
board:set(model.food.x, model.food.y, "●")
for i = #model.snake, 1, -1 do
  local s = model.snake[i]
  board:set(s.x, s.y, i == 1 and "█" or "▓")
end
```

Desenhamos do rabo para a cabeça: assim a cabeça fica por cima se algo se
sobrepuser. `set` é 1-based e recorta nas bordas do buffer sem estourar.

## Compondo a tela

```lua
function app.view(model, size)
  local board = buffer.new(model.gw, model.gh)
  -- ... desenha ...

  local header = layout.text((" snake   score: %d"):format(model.score))
  local box = layout.box{ child = board, border = "rounded" }
  return layout.place(size.w, size.h, layout.vjoin(header, box), "left", "top")
end
```

- `layout.text` transforma texto num Buffer;
- `layout.box` embrulha um Buffer com borda;
- `layout.vjoin` empilha na vertical;
- `layout.place` posiciona o resultado no tamanho da tela.

O `view` completo deste capítulo:

```lua
function app.view(model, size)
  local board = buffer.new(model.gw, model.gh)
  board:set(model.food.x, model.food.y, "●")
  for i = #model.snake, 1, -1 do
    local s = model.snake[i]
    board:set(s.x, s.y, i == 1 and "█" or "▓")
  end
  local header = layout.text((" snake   score: %d"):format(model.score))
  local box = layout.box{ child = board, border = "rounded" }
  return layout.place(size.w, size.h, layout.vjoin(header, box), "left", "top")
end
```

Rode e veja a cobra parada no tabuleiro - ainda sem anda.
