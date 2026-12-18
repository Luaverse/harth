# API

Reference for the public modules. Everything is reachable through
`require("harth")`:

```lua
local harth = require("harth")
```

| Field | Module |
|---|---|
| `harth.program` | Elm loop |
| `harth.cmd` / `harth.msg` | commands and messages |
| `harth.buffer` | cell grid |
| `harth.layout` | composition |
| `harth.style` | ANSI styles |
| `harth.width` | display width / UTF-8 |
| `harth.input` / `harth.key` / `harth.keymap` | input |
| `harth.components` | list, viewport, textinput, help |
| `harth.test.harness` | test harness |
| `harth.drivers.stty` | default driver |
| `harth.ui` | layout + style together for view code |

> `harth.render` and `harth.input` are internals of the loop, but `input` is
> also exported because it is useful in tooling. The native driver
> (`harth.drivers.native`) is not loaded by `require("harth")`: it needs the
> `harth-native` rock.

## Teal

The rock installs `harth.d.tl`; Teal projects get types for
`require("harth")` automatically. Only the aggregate module is declared -
and Teal has no optional parameters, so pass `nil` for optional ones
(`harth.layout.text("x", nil)`).
