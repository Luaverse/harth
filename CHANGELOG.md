# Changelog

All notable changes to harth are documented here.
The format follows Keep a Changelog; versions follow SemVer.

## Unreleased (v0.1)

### Added

- `harth.width`: UTF-8 decoding and display width.
- `harth.style`: interned styles and SGR rendering (truecolor, 256, 16 colors).
- `harth.buffer`: styled cell grid with clipping and wide-character handling.
- `harth.render`: frame diffing into ANSI output.
- `harth.layout`: text, hjoin, vjoin, box, place, wrap, truncate.
- `harth.input`: incremental key parser.
- `harth.key` and `harth.keymap`: key matching and bindings with help text.
- `harth.msg` and `harth.cmd`: message constructors and command combinators.
- `harth.program`: Elm loop with timers, resize handling and terminal restore.
- Components: `list` (filter + pagination), `viewport`, `textinput`, `help`.
- `harth.test.harness`: headless driver for tests.
- `harth.drivers.stty`: pure-Lua terminal driver.
- `harth.drivers.native`: Lua wrapper around the optional `harth_native` C module.
- `native/harth_native.c` and its rockspec: the optional `harth-native` POSIX
  driver (raw mode, poll-based read, window size, monotonic clock).
- `harth/init.lua`: the public API table (`harth.*`, `harth.ui`, `harth.components.*`).
- Examples: `examples/counter.lua`, `examples/filter-list.lua`.
- README, GitLab CI and LuaRocks packaging metadata.

### Notes

- Name check (2026-12-18): `luarocks search harth` returns no rock and a web
  search finds no Lua project named harth, so the name appears to be free.
- The rockspec `source.url` stays a placeholder until the project has a
  public remote.
