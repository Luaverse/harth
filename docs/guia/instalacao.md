# Instalação

## Requisitos

- Lua 5.4 (é o único runtime oficialmente suportado)
- Um terminal POSIX (Linux/macOS)

## Via luarocks

A partir do checkout do repositório:

```sh
luarocks make harth-scm-1.rockspec
```

O driver nativo é um rock separado (opcional):

```sh
luarocks make native/harth-native-scm-1.rockspec
```

## Sem instalar

Aponte o `package.path` para a raiz do repo:

```lua
package.path = "./?.lua;./?/init.lua;" .. package.path
local harth = require("harth")
```

## Primeiro programa

```lua
local harth = require("harth")

local app = {
  init = function() return {} end,
  update = function(m, model)
    if m.type == "key" and m.name == "q" then return model, harth.cmd.quit() end
    return model
  end,
  view = function(model, size)
    return harth.layout.place(size.w, size.h, harth.layout.text("olá!"), "center", "middle")
  end,
  driver = harth.drivers.stty.new(),
}

harth.program.new(app):run()
```

## Teal

O harth publica `harth.d.tl` junto com o rock. Projetos Teal recebem tipos
para `require("harth")` automaticamente. Detalhes no
[README](https://gitlab.com/jorgeluisrezende/harth) do repositório.
