# Entrada: input, key, keymap

## `harth.input`

- `input.new() -> Parser`
- `Parser:feed(bytes) -> {Msg}` - consome o que completar uma tecla; o resto fica guardado.
- `Parser:flush() -> {Msg}` - no timeout: ESC sozinho vira `esc`, sequência incompleta vira `unknown`.

Msg de tecla: `{ type = "key", name = string, seq = string }`.

## `harth.key`

- `key.matches(msg, spec) -> boolean` - `spec` como `"ctrl+c"`, `"up"`, `"enter"`.
- `key.text(msg) -> string?` - texto imprimível (`"space"` → `" "`).

## `harth.keymap`

- `keymap.new(bindings) -> Keymap` - `bindings = { { keys = { "up", "k" }, help = "subir", action? = fn }, ... }`.
- `Keymap:match(msg) -> binding?`
- `Keymap:short_help() -> string` - `"up/k subir • q sair"`.
- campo `bindings`.
