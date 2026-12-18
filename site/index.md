---
layout: home

hero:
  name: harth
  text: TUI nativa em Lua
  tagline: Um framework de terminal em Lua 5.4 puro, sem dependências, feito para ser lido e hackeado.
  image:
    src: /logo.svg
    alt: harth
  actions:
    - theme: brand
      text: Começar
      link: /guia/
    - theme: alt
      text: "Tutorial: um mini jogo"
      link: /tutorial/

features:
  - title: Lua puro, zero dependências
    details: Loop Elm, buffer de células, layout e componentes - tudo em Lua 5.4 que se lê.
  - title: Renderer com diff
    details: Só os bytes que mudaram vão para o terminal. Sem flicker, sem redesenho desnecessário.
  - title: Testável de verdade
    details: O harth inclui um harness - um driver falso que deixa você mandar teclas, controlar o relógio e ler a tela como texto, sem terminal.
  - title: Driver plugável
    details: stty puro em Lua por padrão; um driver POSIX nativo em C é opcional (harth-native).
---

## Em uso

Capturas reais dos exemplos do repo (saída do harness, não mockups):

::: code-group

```txt [counter]
count: 2




+ increment • - decrement • q quit
```

```txt [filter-list]
ha
harth                       harth is a Lua-native TUI fr
harth-native
harth-docs                  Every widget speaks the same
harth-examples              language: a Buffer of cells.

                            Type to filter the project l
                            Up/down move the selection.
                            PgUp/PgDn scroll this pane.

                            Press q to quit.


up/down select • pgup/pgdn scroll notes • q quit
```

```txt [tasks]
 harth tasks   1/3 feitas
╭────────────────────────────────────────────────────────────────────╮
│[x] comprar cafe                                                    │
│[ ] escrever docs do harth                                          │
│[ ] publicar v0.1                                                   │
│                                                                    │
│                                                                    │
│                                                                    │
│                                                                    │
│                                                                    │
╰────────────────────────────────────────────────────────────────────╯
╭────────────────────────────────────────────────────────────────────╮
│Titulo: publicar v0.1                                               │
│Status: pendente                                                    │
│Posicao: 3 de 3                                                     │
│Total: 3 tarefa(s)                                                  │
╰────────────────────────────────────────────────────────────────────╯

a add • space/enter toggle • d delete • tab detail • ? help • q quit
 feita: comprar cafe
```

```txt [snake]
 snake   score: 0
╭──────────────────────────────────────────────────────╮
│●                                                     │
│                                                      │
│                                                      │
│                                                      │
│           ▓▓█                                        │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
│                                                      │
╰──────────────────────────────────────────────────────╯
 ←↑↓→/hjkl mover · enter reiniciar · q sair
```

:::

## Uma interface simples

Um contador numa caixa, centralizado, em ~20 linhas:

```lua
local harth = require("harth")
local ui = harth.ui

harth.program.new({
  init = function() return { n = 0 } end,
  update = function(m, model)
    if m.type ~= "key" then return model end
    if m.name == "+" then model.n = model.n + 1 end
    if m.name == "-" then model.n = model.n - 1 end
    if m.name == "q" then return model, harth.cmd.quit() end
    return model
  end,
  view = function(model, size)
    local body = ui.box{
      child = ui.vjoin(ui.text("contador: " .. model.n), ui.text("+/- muda · q sai")),
      border = "rounded",
      padding = 1,
    }
    return ui.place(size.w, size.h, body, "center", "middle")
  end,
  driver = harth.drivers.stty.new(),
}):run()
```

O que cada peça faz:

- `program.new` monta o loop: `init` cria o model, `update` reage às teclas, `view` desenha;
- `ui.box` embrulha um Buffer com borda e padding; `ui.vjoin` empilha as linhas; `ui.place` centraliza na tela;
- `cmd.quit()` encerra e o terminal é restaurado.

## Comparação com outras libs de TUI em Lua

| Lib | Dependência | Modelo | Destaques | Teste headless |
|---|---|---|---|---|
| **harth** | nenhuma | loop Elm (model/update/view) | diff renderer de células, componentes (list, viewport, textinput, help), driver nativo opcional em C | harness embutido |
| LTUI | ncurses (lua-curses) | árvore de widgets/menus | widgets ricos (menus, diálogos), usado pelo xmake | não documentado |
| lua-curses | ncurses | você desenha com curses | controle total, baixo nível | não documentado |
| terminal.lua | Lua puro | UI minimalista | sem dependências | não documentado |
| lua-tui | Lua puro | helpers de prompt | headers, prompts, progress bars | não documentado |

Baseado no que cada projeto publica hoje - correções são bem-vindas. O harth é POSIX primeiro (Windows está no roadmap).

## Licença

MIT © 2026 Jorge - o texto completo está no `LICENSE` do repositório.
