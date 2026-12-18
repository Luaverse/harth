# Testing and drivers

## `harth.test.harness`

- `harness.new(spec) -> Harness` - a program spec plus optional `width`/`height` (80x24). The spec's `driver` is ignored.

Methods:

- `Harness:feed(bytes)`, `Harness:key(name)`
- `Harness:resize(w, h)`, `Harness:tick(ms)`, `Harness:step(n?)`
- `Harness:screen() -> string`, `Harness:expect(expected)`
- `Harness:write_log() -> string`
- field `Harness.program` - access to the `Program` (and its `model`).

## `harth.drivers.stty`

- `stty.new(opts?) -> Driver` - `opts = { exec?, stdin?, stdout? }` injectable for tests.

## `harth.drivers.native` (rock `harth-native`)

- `native.new(opts?) -> Driver` - wraps the C module `harth_native` (`opts.native` injectable in tests); loads it only when used.
- C module: `harth_native.{rawmode, read, size, now_ms}`.

## Driver contract

```lua
-- read(timeout_ms) -> string  -- "" on timeout
--                  -> nil     -- EOF
-- write(s)
-- size() -> w, h
-- rawmode(on)
-- now_ms() -> number         -- optional
```
