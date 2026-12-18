## Instalando o harth

A partir do checkout do repositório:

```sh
luarocks make harth-scm-1.rockspec
```

Ou simplesmente rode os exemplos a partir da raiz do repo, onde o
`package.path` padrão (`./?.lua`) já encontra o módulo.

Confira:

```sh
lua -e 'print(require("harth") ~= nil)'
```

(Rode dentro da raiz do repo se não instalou via luarocks.)

## O primeiro programa

Crie `hello.lua`:

```lua
local harth = require("harth")
local layout = harth.layout

local app = {}

function app.init()
  return {}
end

function app.update(m, model)
  if m.type == "key" and m.name == "q" then
    return model, harth.cmd.quit()
  end
  return model
end

function app.view(model, size)
  return layout.place(size.w, size.h, layout.text("hello, harth"), "center", "middle")
end

app.driver = harth.drivers.stty.new()

harth.program.new(app):run()
```

Rode com `lua hello.lua`: a tela fica com "hello, harth" centralizado, e
`q` sai.

O que aconteceu: `harth.program.new(app)` monta o loop; `:run()` liga o
terminal (tela alternativa, modo raw), chama `init`, desenha `view` e fica
lendo o teclado até alguém pedir `cmd.quit()`. Ao sair, o terminal é
restaurado.
