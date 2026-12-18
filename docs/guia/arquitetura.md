# Arquitetura

O fluxo de um app harth:

```
terminal ──bytes──▶ harth.input ──msgs──▶ update ──model──▶ view
                        ▲                                      │
                        │                                      ▼
                     driver ◀──── bytes ◀── render ◀────── Buffer (células)
```

1. o **driver** lê bytes do terminal;
2. o **parser** de entrada transforma bytes em mensagens (`{type="key"}`,
   `{type="resize"}`, ...);
3. o **update** processa cada mensagem e devolve o novo model (+ comandos);
4. a **view** desenha o model num **Buffer** (grade de células com estilo);
5. o **renderer** compara com o frame anterior e escreve só a diferença de
   volta no terminal pelo driver.

## Módulos

| Módulo | Responsabilidade |
|---|---|
| `harth.program` | o loop: lê, processa, roda comandos/timers, redesenha |
| `harth.input` | parser incremental de teclado (sequências de escape, UTF-8 partido) |
| `harth.key` | comparar mensagens de tecla e extrair texto |
| `harth.msg` / `harth.cmd` | construtores de mensagens e combinadores de comandos |
| `harth.buffer` | grade de células estilizadas (a moeda comum de todo widget) |
| `harth.render` | diff de frames em ANSI |
| `harth.layout` | composição: text, hjoin, vjoin, box, place, wrap, truncate |
| `harth.style` | estilos internados → SGR (truecolor/256/16) |
| `harth.width` | decodificação UTF-8 + largura de exibição |
| `harth.components` | list, viewport, textinput, help |
| `harth.test.harness` | driver falso para testes |
| `harth.drivers.stty` / `harth.drivers.native` | backends de terminal |

## Princípios

- **Zero dependências no núcleo**: C só no driver nativo opcional.
- **Largura de exibição sempre**: nada de `#s` para colunas de tela.
- **O loop é dono do estado**: efeitos entram como comandos.
- **Testável sem terminal**: o harness dirige qualquer app.
