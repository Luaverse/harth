# What harth is

harth is a TUI (terminal user interface) framework written in pure Lua 5.4
with no mandatory dependencies. It gives you the pieces of a complete
terminal app:

- an **Elm loop** (`init` / `update` / `view` + commands) with timers and
  resize handling;
- a **cell buffer** of styled cells and a **diff renderer** (only the bytes
  that changed reach the terminal);
- a **layout** toolkit (borders, padding, joins, wrap, truncate) and
  **style** support (ANSI truecolor with 256/16-color fallback);
- ready-made **components**: filterable list, viewport, text input, help;
- a **headless test harness**: send keys, control the clock, assert the
  screen as text;
- pluggable **drivers**: pure-Lua `stty` by default, plus an optional
  native POSIX C driver (`harth-native`).

## Who it is for

People who want to build terminal tools in Lua with pleasure: short,
readable, hackable code - no curses, nothing to compile to get started.

## Where to go next

- [Installation](/en/guide/installation)
- [Architecture](/en/guide/architecture)
- [The Elm loop](/en/guide/elm-loop)
- [Tutorial: a mini game](/en/tutorial/)
