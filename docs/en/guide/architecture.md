# Architecture

How a harth app flows:

```
terminal ──bytes──▶ harth.input ──msgs──▶ update ──model──▶ view
                        ▲                                      │
                        │                                      ▼
                     driver ◀──── bytes ◀── render ◀────── Buffer (cells)
```

1. the **driver** reads bytes from the terminal;
2. the **input parser** turns bytes into messages (`{type="key"}`,
   `{type="resize"}`, ...);
3. **update** handles each message and returns the new model (+ commands);
4. **view** draws the model into a **Buffer** (a grid of styled cells);
5. the **renderer** compares it with the previous frame and writes only the
   difference back through the driver.

## Modules

| Module | Responsibility |
|---|---|
| `harth.program` | the loop: read, dispatch, run commands/timers, repaint |
| `harth.input` | incremental key parser (escape sequences, split UTF-8) |
| `harth.key` | match key messages and extract text |
| `harth.msg` / `harth.cmd` | message constructors and command combinators |
| `harth.buffer` | grid of styled cells (every widget's common currency) |
| `harth.render` | frame diff into ANSI |
| `harth.layout` | composition: text, hjoin, vjoin, box, place, wrap, truncate |
| `harth.style` | interned styles -> SGR (truecolor/256/16) |
| `harth.width` | UTF-8 decoding + display width |
| `harth.components` | list, viewport, textinput, help |
| `harth.test.harness` | fake driver for tests |
| `harth.drivers.stty` / `harth.drivers.native` | terminal backends |

## Principles

- **Zero dependencies in the core**: C only in the optional native driver.
- **Display width always**: never `#s` for screen columns.
- **The loop owns the state**: effects enter as commands.
- **Testable without a terminal**: the harness drives any app.
