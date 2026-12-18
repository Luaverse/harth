# API

Referência dos módulos públicos. Tudo é alcançável por `require("harth")`:

```lua
local harth = require("harth")
```

| Campo | Módulo |
|---|---|
| `harth.program` | loop Elm |
| `harth.cmd` / `harth.msg` | comandos e mensagens |
| `harth.buffer` | grade de células |
| `harth.layout` | composição |
| `harth.style` | estilos ANSI |
| `harth.width` | largura de exibição / UTF-8 |
| `harth.input` / `harth.key` / `harth.keymap` | entrada |
| `harth.components` | list, viewport, textinput, help |
| `harth.test.harness` | harness de teste |
| `harth.drivers.stty` | driver padrão |
| `harth.ui` | layout + style juntos para view |

> `harth.render` e `harth.input` são internos do loop, mas `input` também é
> exportado por ser útil em ferramentas. O driver nativo (`harth.drivers.native`)
> não é carregado por `require("harth")`: requer o rock `harth-native`.

## Teal

O rock instala `harth.d.tl`; projetos Teal recebem os tipos de
`require("harth")` automaticamente. Só o módulo agregado é declarado - e Teal
não tem parâmetros opcionais, então passe `nil` nos opcionais
(`harth.layout.text("x", nil)`).
