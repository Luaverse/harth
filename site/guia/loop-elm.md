# O loop Elm

Um app harth é um trio de funções:

- `init()` devolve o **model** (o estado, uma tabela qualquer) e,
  opcionalmente, um **comando**;
- `update(msg, model)` recebe uma **mensagem** e devolve o novo model (e
  talvez um comando);
- `view(model, size)` devolve um **Buffer** - a tela.

```lua
local app = {
  init = function()
    return { n = 0 }
  end,
  update = function(m, model)
    if m.type == "key" and m.name == "+" then model.n = model.n + 1 end
    if m.type == "key" and m.name == "q" then return model, harth.cmd.quit() end
    return model
  end,
  view = function(model, size)
    return harth.layout.text("n = " .. model.n)
  end,
  driver = harth.drivers.stty.new(),
}
```

## Mensagens

As mensagens do núcleo têm `type`:

```lua
{ type = "key", name = "j" }        -- tecla
{ type = "resize", w = 80, h = 24 } -- terminal redimensionado
{ type = "quit" }                  -- encerrar
```

Mensagens próprias são qualquer valor que o seu `update` saiba tratar - é
assim que timers e resultados de I/O voltam ao loop.

## Comandos

Comandos são efeitos executados pelo loop:

```lua
harth.cmd.quit()            -- encerra o programa
harth.cmd.tick(500)          -- entrega {type="tick"} daqui a 500ms
harth.cmd.every(120, fn)     -- entrega fn() a cada 120ms
harth.cmd.batch(a, b)        -- roda vários
harth.cmd.run(fn)            -- roda fn() e entrega o retorno como msg
```

## Ciclo de vida

- `program.new(spec)` roda `init` na hora.
- O primeiro `step()` liga o terminal (raw mode, tela alternativa).
- Ao sair (quit, EOF ou erro), o terminal é restaurado - mesmo quando o
  `update` ou a `view` levantam erro.
- `program.new(spec):run()` é o `while step() do end`; nos testes use o
  [harness](/guia/testes) que chama `step` por você.
