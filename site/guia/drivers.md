# Drivers

O driver é a única parte do harth que fala com o terminal. O contrato é
duck-typed:

```lua
-- read(timeout_ms) -> string   ("" no timeout)  ou nil no EOF
-- write(s)
-- size() -> w, h
-- rawmode(on)
-- now_ms() -> number           (opcional)
```

## stty (padrão, Lua puro)

```lua
local driver = harth.drivers.stty.new()
```

Usa `stty` para modo raw e timeout de leitura de 100ms (`min 0 time 1`), e
`stty size` para as dimensões (com cache). Como o `io.stdin:read` não
distingue timeout de EOF, em um tty um `nil` é tratado como timeout - é isso
que mantém o app vivo quando você não digita nada.

## nativo (opcional, `harth-native`)

```lua
local driver = harth.drivers.native.new()
```

Um módulo C (`harth_native`) com `termios` + `poll` + `ioctl` + relógio
monotônico: leitura com timeout de verdade, SIGWINCH-friendly e sem shell.
Compile com `luarocks make native/harth-native-scm-1.rockspec`. O núcleo
funciona sem ele - `native.new` só carrega o módulo na hora de usar.

## Escrevendo o seu

Implemente os cinco métodos acima (o `now` é opcional) e passe no spec:

```lua
harth.program.new({ --[[ init/update/view ]] , driver = meu_driver }):run()
```

O [harness](/guia/testes) é exatamente isso: um driver falso.
