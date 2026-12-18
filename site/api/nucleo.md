# Núcleo: program, cmd, msg

## `harth.program`

### `program.new(spec) -> Program`

```lua
local p = harth.program.new({
  init = function() return model, cmd end,          -- cmd opcional
  update = function(msg, model) return model, cmd end, -- cmd opcional
  view = function(model, size) return buffer end,   -- size = { w, h }
  driver = driver,                                 -- obrigatório
})
```

`init` roda imediatamente.

### Métodos

- `Program:step() -> boolean` - uma iteração do loop; `false` quando terminou.
- `Program:run()` - `while step() do end`, restaurando o terminal em qualquer saída (erros inclusive, que são relançados).
- `Program:send(msg)` - enfileira uma mensagem vinda de fora.
- `Program:quit()` - enfileira a mensagem de encerramento.

O terminal é preparado no primeiro `step()` (raw mode + tela alternativa) e
restaurado uma única vez ao final.

## `harth.cmd`

Um **Cmd** é `function(ctx) -> Msg | {Msg} | nil`, onde `ctx` é
`{ after(ms, msg), every(ms, msg), quit() }`.

```lua
cmd.quit()          -- encerra
cmd.tick(500)       -- {type="tick"} depois de 500ms
cmd.tick(500, fn)    -- fn() depois de 500ms
cmd.every(120, fn)   -- fn() a cada 120ms
cmd.batch(a, b)      -- roda em ordem
cmd.run(fn)         -- roda fn() e entrega o retorno
```

## `harth.msg`

```lua
msg.key("j")        -- { type = "key", name = "j" }
msg.resize(80, 24)  -- { type = "resize", w = 80, h = 24 }
msg.quit()          -- { type = "quit" }
```
