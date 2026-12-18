# Teclado e direções

O parser de entrada transforma bytes em mensagens de tecla:
`{type = "key", name = "j"}`, `name = "up"` para setas, `"enter"`, `"ctrl+c"`...

```lua
harth.key.matches(m, "q")   -- compara
harth.key.text(m)          -- texto imprimível ("a", " "), nil para setas
```

O parser é **incremental**: uma seta chega como três bytes (`\27[A`) que podem
ser partidos entre duas leituras do terminal. Ele guarda o pedaço incompleto
e só emite a tecla quando ela está completa - você não precisa lidar com
isso.

## Mapeando teclas em direções

```lua
local DIRECTIONS = {
  up = { x = 0, y = -1 },
  down = { x = 0, y = 1 },
  left = { x = -1, y = 0 },
  right = { x = 1, y = 0 },
  k = { x = 0, y = -1 },
  j = { x = 0, y = 1 },
  h = { x = -1, y = 0 },
  l = { x = 1, y = 0 },
}
```

## Aplicando no update

```lua
elseif m.type == "key" then
  if key.matches(m, "q") then
    return model, harth.cmd.quit()
  end
  local d = DIRECTIONS[m.name]
  local base = model.pending or model.dir
  if d and not (d.x == -base.x and d.y == -base.y) then
    model.pending = d
  end
```

Duas regras:

1. a direção pedida fica em `pending` e só vale no próximo tick - assim um
   tap rápido não faz a cobra se morder;
2. não pode inverter 180°: a comparação é com a última direção pedida
   (`pending`) ou com a atual (`dir`), nunca só com `dir` - senão `↑` e `↓`
   seguidos no mesmo tick passariam.

## O que você deve ver

Nada muda na tela ainda - a cobra só vai andar no próximo capítulo. Mas o
model já registra o pedido. No harness:

```lua
h:feed("j"); h:step()
h.program.model.pending   -- { x = 0, y = 1 }
```

## Exercícios

- ligue `w/a/s/d` também;
- mostre a direção atual no cabeçalho (`dir.x, dir.y`).
