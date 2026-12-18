# Drivers

The driver is the only part of harth that talks to the terminal. The
contract is duck-typed:

```lua
-- read(timeout_ms) -> string   ("" on timeout)  or nil on EOF
-- write(s)
-- size() -> w, h
-- rawmode(on)
-- now_ms() -> number           (optional)
```

## stty (default, pure Lua)

```lua
local driver = harth.drivers.stty.new()
```

Uses `stty` for raw mode and a 100ms read timeout (`min 0 time 1`), and
`stty size` for the dimensions (cached). Since `io.stdin:read` cannot tell a
timeout from EOF, on a tty a `nil` is treated as a timeout - that is what
keeps the app alive when you are not typing.

## native (optional, `harth-native`)

```lua
local driver = harth.drivers.native.new()
```

A C module (`harth_native`) built on `termios` + `poll` + `ioctl` + a
monotonic clock: real timeout reads, no shell. Build it with
`luarocks make native/harth-native-scm-1.rockspec`. The core works without
it - `native.new` only loads the module when used.

## Writing your own

Implement the five methods above (`now_ms` is optional) and pass it in the
spec:

```lua
harth.program.new({ --[[ init/update/view ]], driver = my_driver }):run()
```

The [harness](/en/guide/testing) is exactly that: a fake driver.
