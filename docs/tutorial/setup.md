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

Rode com `lua hello.lua` e saia com `q`.

## O que você deve ver

O terminal limpa, o texto aparece centralizado e, ao sair com `q`, a tela
anterior volta:

```
                  hello, harth
```

## Por dentro

`harth.program.new(app)` monta o loop; `:run()` faz, em ordem:

1. entra na **tela alternativa** (o terminal guarda o que estava lá e o
   restaura ao sair) e esconde o cursor;
2. coloca o terminal em **modo raw** - as teclas chegam byte a byte, sem
   esperar Enter e sem eco;
3. chama `init` e fica rodando `update`/`view` até alguém pedir
   `cmd.quit()`;
4. restaura tudo - inclusive quando um erro acontece no meio.

Por isso seu `update` recebe cada tecla como uma mensagem
(`{type = "key", name = "q"}`) em vez de ler `io.stdin` na mão.

## Exercícios

- troque o texto e alinhe à direita (`"right"` em vez de `"center"`);
- mostre um contador que sobe a cada tecla `+` (guarde em `model.n`).
