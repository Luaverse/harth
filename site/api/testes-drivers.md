# Testes e drivers

## `harth.test.harness`

- `harness.new(spec) -> Harness` - um spec de programa + `width`/`height` opcionais (80x24). O `driver` do spec é ignorado.

Métodos:

- `Harness:feed(bytes)`, `Harness:key(name)`
- `Harness:resize(w, h)`, `Harness:tick(ms)`, `Harness:step(n?)`
- `Harness:screen() -> string`, `Harness:expect(expected)`
- `Harness:write_log() -> string`
- campo `Harness.program` - dá acesso ao `Program` (e ao `model`).

## `harth.drivers.stty`

- `stty.new(opts?) -> Driver` - `opts = { exec?, stdin?, stdout? }` injetáveis para teste.

## `harth.drivers.native` (rock `harth-native`)

- `native.new(opts?) -> Driver` - usa o módulo C `harth_native` (`opts.native` injetável em teste); carrega o módulo só na hora.
- Módulo C: `harth_native.{rawmode, read, size, now_ms}`.

## Contrato de driver

```lua
-- read(timeout_ms) -> string  -- "" no timeout
--                  -> nil     -- EOF
-- write(s)
-- size() -> w, h
-- rawmode(on)
-- now_ms() -> number         -- opcional
```
