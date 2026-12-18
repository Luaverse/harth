# Input

## From bytes to messages

The parser is incremental: it keeps whatever does not yet form a complete
key. An arrow arrives as three bytes (`\27[A`), an accented character as
two - and either can be split across two reads from the terminal.

```lua
local parser = harth.input.new()
local msgs = parser:feed("\27")     -- {} (incomplete, kept)
msgs = parser:feed("[A")            -- { { type = "key", name = "up" } }
```

On a read timeout the program calls `parser:flush()`: a lone ESC becomes
the `esc` key.

## Key names

- printable: the character itself (`"a"`, `"é"`, `"漢"`), space is `"space"`;
- `"enter"`, `"tab"`, `"shift+tab"`, `"backspace"`, `"esc"`;
- `"up"`, `"down"`, `"left"`, `"right"`, `"home"`, `"end"`, `"insert"`,
  `"delete"`, `"pgup"`, `"pgdn"`;
- `"ctrl+a"`…`"ctrl+z"`, `"alt+x"`, `"unknown"` (unrecognized sequence,
  consumed without crashing).

## Matching keys

```lua
harth.key.matches(m, "ctrl+c")   -- boolean
harth.key.text(m)               -- "a", " ", nil for special keys
```

## Keymap

```lua
local km = harth.keymap.new({
  { keys = { "up", "k" }, help = "up" },
  { keys = { "q" }, help = "quit" },
})
km:match(harth.msg.key("k"))    -- the "up" binding
km:short_help()                -- "up/k up • q quit"
```

The `help` component renders those bindings as a help line.
