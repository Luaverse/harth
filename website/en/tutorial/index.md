# harth: a mini game in Lua

In this book you build, chapter by chapter, a terminal **Snake** in pure Lua
using **harth** - a TUI framework with no dependencies, made to be read and
hacked.

What you will learn:

- harth's Elm loop: `init`, `update`, `view` and commands;
- drawing with styled cells (`buffer`) and composing screens (`layout`);
- reading the keyboard, including arrows and other escape sequences;
- timers with `cmd.every`;
- testing the interface without a terminal, with the harness.

Requirements: Lua 5.4 and a terminal. No external dependencies.

The complete game (this tutorial's reference) lives in `examples/snake.lua`
in the harth repository.
