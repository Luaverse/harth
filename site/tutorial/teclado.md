# Teclado e direções

O parser de entrada transforma bytes em mensagens de tecla:
`{type = "key", name = "j"}`, `name = "up"` para setas, `"enter"`, `"ctrl+c"`...
`key.matches(m, "q")` compara.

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
   (`pending`) ou com a atual (`dir`), nunca só com `dir`.

`j`/`k`/`h`/`l` funcionam como as setas. A cobra ainda não se mexe - isso é
o próximo capítulo.
