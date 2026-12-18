# O tabuleiro

Toda tela no harth é um **Buffer**: uma grade de células, cada uma com um
caractere e um estilo (id de cor/atributo).

```lua
local board = buffer.new(model.gw, model.gh)
board:set(model.food.x, model.food.y, "●")
for i = #model.snake, 1, -1 do
  local s = model.snake[i]
  board:set(s.x, s.y, i == 1 and "█" or "▓")
end
```

Por que desenhar do rabo para a cabeça? Porque `set` sobrescreve: desenhando
na ordem inversa, a cabeça é a última a ser escrita e fica por cima se algo
se sobrepuser.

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

## O que você deve ver

```
 snake   score: 0
╭──────────────────────────────────────────────╮
│                                              │
│                                              │
│                                              │
│                                              │
│       ▓▓█    ●                               │
│                                              │
│                                              │
│                                              │
│                                              │
│                                              │
╰──────────────────────────────────────────────╯
```

## Por dentro

- `buffer.new(gw, gh)` cria uma grade de células vazias (espaço, estilo 0).
- `set(x, y, texto, estilo)` é 1-based, avança pela **largura de exibição**
  de cada caractere e recorta nas bordas - sem erro se você escrever fora.
- Caracteres largos (CJK, emoji) ocupam duas células: `harth.width` decide a
  largura e o buffer marca a segunda célula como continuação. Por isso
  acento, japonês e emoji não desalinham o resto da grade.
- O `resize` do capítulo anterior existe justamente para o tabuleiro caber
  na tela: `gw = w - 2` (as bordas).

## Exercícios

- troque `▓` por `o` e veja a diferença de largura;
- desenhe uma borda dupla no tabuleiro (`border = "normal"`);
- pinte a comida de vermelho com `harth.style.define{ fg = "#f7768e" }`
  (o capítulo da comida faz isso).
