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

Repare que `init` devolve **dois** valores: o model e o comando. O loop guarda
os timers e os reentrega mesmo que o `update` troque o model inteiro - eles
vivem no programa, não no model.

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

Ordem importa: aplica a direção **pendente** primeiro, calcula a nova cabeça
a partir da cabeça atual, insere na frente e remove o rabo. A cobra mantém o
tamanho.

## O que você deve ver

A cobra andando sozinha para a direita, um caractere por tick:

```
 snake   score: 0
╭──────────────────────────────────────────────╮
│                                              │
│                                              │
│                                              │
│                                              │
│        ▓▓█   ●                               │
│                                              │
│                                              │
╰──────────────────────────────────────────────╯
```

## Por dentro

- O driver de leitura espera no máximo 100 ms por bytes; quando o read dá
  timeout, o loop aproveita para checar timers e resize. É por isso que a
  animação funciona mesmo sem você digitar nada.
- Se o terminal ficar travado (ex.: um comando demorado no `update`), o
  timer não dispara em rajada: o `every` reagenda a partir do horário devido
  e pula ticks atrasados.
- A cobra ainda atravessa as paredes: o buffer recorta a escrita fora da
  grade, mas o model continua andando. O capítulo do game over resolve isso.

## Exercícios

- mude `TICK_MS` para 300 e depois 50;
- desenhe a cobra de trás pra frente no tick também (dica: já está);
- adicione uma pausa com a tecla `p` (um `if model.paused then return end` no
  tick).
