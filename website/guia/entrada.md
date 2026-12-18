# Entrada

## Do byte à mensagem

O parser é incremental: ele guarda o que ainda não forma uma tecla completa.
Uma seta chega como três bytes (`\27[A`), um caractere acentuado como dois -
e qualquer um pode ser partido entre duas leituras do terminal.

```lua
local parser = harth.input.new()
local msgs = parser:feed("\27")     -- {} (incompleto, guardado)
msgs = parser:feed("[A")            -- { { type = "key", name = "up" } }
```

Quando a leitura dá timeout, o programa chama `parser:flush()`: um ESC
sozinho vira a tecla `esc`.

## Nomes das teclas

- imprimíveis: o próprio caractere (`"a"`, `"é"`, `"漢"`), espaço = `"space"`;
- `"enter"`, `"tab"`, `"shift+tab"`, `"backspace"`, `"esc"`;
- `"up"`, `"down"`, `"left"`, `"right"`, `"home"`, `"end"`, `"insert"`,
  `"delete"`, `"pgup"`, `"pgdn"`;
- `"ctrl+a"`…`"ctrl+z"`, `"alt+x"`, `"unknown"` (sequência não reconhecida,
  consumida sem quebrar).

## Casando teclas

```lua
harth.key.matches(m, "ctrl+c")   -- boolean
harth.key.text(m)               -- "a", " ", nil para teclas especiais
```

## Keymap

```lua
local km = harth.keymap.new({
  { keys = { "up", "k" }, help = "subir" },
  { keys = { "q" }, help = "sair" },
})
km:match(harth.msg.key("k"))    -- a binding de "subir"
km:short_help()                -- "up/k subir • q sair"
```

O componente `help` renderiza esses bindings numa linha de ajuda.
