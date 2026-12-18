# Tempo: a cobra anda

## Timers

O harth não precisa de threads para animar: `cmd.every(ms, fn)` agenda uma
mensagem a cada intervalo. No `init`:

```lua
local TICK_MS = 120

function app.init()
  local model = { --[[ ... o modelo ... ]] }
  return model, harth.cmd.every(TICK_MS, function()
    return { type = "tick" }
  end)
end
```

O comando é executado pelo loop; a cada 120 ms chega um `tick` no `update`.

## Movendo

```lua
elseif m.type == "tick" then
  if model.pending then
    model.dir = model.pending
    model.pending = nil
  end
  local head = model.snake[1]
  table.insert(model.snake, 1, { x = head.x + model.dir.x, y = head.y + model.dir.y })
  table.remove(model.snake)
end
```

A cada tick: aplica a direção pendente, insere a nova cabeça no começo e
remove o rabo. A cobra mantém o tamanho.

Rode: ela anda sozinha na direção atual. Ainda atravessa as paredes e não
cresce - os próximos capítulos cuidam disso.
