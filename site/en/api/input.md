# Input: input, key, keymap

## `harth.input`

- `input.new() -> Parser`
- `Parser:feed(bytes) -> {Msg}` - consumes what completes a key; the rest is kept.
- `Parser:flush() -> {Msg}` - on timeout: a lone ESC becomes `esc`, an incomplete sequence becomes `unknown`.

Key Msg: `{ type = "key", name = string, seq = string }`.

## `harth.key`

- `key.matches(msg, spec) -> boolean` - `spec` like `"ctrl+c"`, `"up"`, `"enter"`.
- `key.text(msg) -> string?` - printable text (`"space"` → `" "`).

## `harth.keymap`

- `keymap.new(bindings) -> Keymap` - `bindings = { { keys = { "up", "k" }, help = "up", action? = fn }, ... }`.
- `Keymap:match(msg) -> binding?`
- `Keymap:short_help() -> string` - `"up/k up • q quit"`.
- field `bindings`.
