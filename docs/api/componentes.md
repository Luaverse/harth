# Componentes

Todos vivem em `harth.components` e seguem o mesmo padrão: `new(opts)`
devolve um componente com `:update(msg, state)` (muta e devolve o state, mais
um flag `handled`) e `:view(state) -> Buffer`.

## `harth.components.list`

```lua
local l = harth.components.list.new{
  items = { ... },
  delegate = function(item, index, selected) return "texto" or buffer end,
  filter = function(items, text) return filtered end, -- opcional
  width = 40, height = 10,
}
local state = { filter = "", cursor = 1, offset = 0 }
state, handled, event = l:update(msg, state)  -- event = {type="choose", item, index} no enter
local buf = l:view(state)
```

Teclas: `up/k`, `down/j`, `pgup`, `pgdn`, `enter` (choose), texto estende o filtro, `backspace` encurta. A seleção é desenhada em reverse.

## `harth.components.viewport`

```lua
local vp = harth.components.viewport.new{ width = 40, height = 10 }
local state = { y = 1, content = buffer }
state, handled = vp:update(msg, state)  -- up/k, down/j, pgup, pgdn, home, end
local buf = vp:view(state)
```

## `harth.components.textinput`

```lua
local ti = harth.components.textinput.new{ placeholder = "busca", width = 30 }
local state = { value = "", cursor = 1 }  -- cursor em bytes, sempre em fronteira UTF-8
state, handled = ti:update(msg, state)
local buf = ti:view(state)
```

Teclas: texto imprimível, `backspace`, `delete`, `left`, `right`, `home`, `end`.

## `harth.components.help`

```lua
local h = harth.components.help.new(bindings)
local curto = h:view(width)  -- uma linha: "a add • space toggle ..."
local cheio = h:full(width)  -- um binding por linha
```
