# Testes

O harth foi feito para ser testado sem terminal. O harness é um driver falso
onde você controla a entrada e o relógio, e lê a tela como texto.

```lua
local harness = require("harth.test.harness")

local h = harness.new({
  width = 40,  -- opcional (padrão 80)
  height = 12, -- opcional (padrão 24)
  init = function() return { n = 0 } end,
  update = function(m, model)
    if m.type == "key" and m.name == "+" then model.n = model.n + 1 end
    return model
  end,
  view = function(model) return harth.layout.text("n=" .. model.n) end,
})

h:step()          -- processa um passo do loop
h:feed("+")       -- bytes crus
h:key("enter")    -- atalho para uma tecla nomeada
h:tick(120)       -- avança o relógio virtual e roda um passo
h:resize(50, 20)  -- redimensiona o terminal falso
h:screen()        -- a tela como texto
h:expect("n=1")   -- asserta a tela
h:write_log()     -- tudo que foi escrito no terminal
h.program.model   -- o model para inspeção
```

## A suíte do harth

```sh
lua tests/run.lua
```

Cada `tests/unit/*_spec.lua` devolve `function(t)` e usa
`t.eq(actual, expected, name)`. Sem framework externo. Um exemplo de teste de
UI no repo: `tests/unit/examples_spec.lua` dirige os apps de exemplo -
inclusive o Snake - mandando teclas e conferindo a tela.
