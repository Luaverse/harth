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
    details: Harness headless embutido - mande teclas, controle o relógio e asserta a tela como texto.
  - title: Driver plugável
    details: stty puro em Lua por padrão; um driver POSIX nativo em C é opcional (harth-native).
---

## Em uso

Capturas reais (saída do harness, não mockups):

**tasks** - o app de exemplo completo: lista com filtro, input, painel de detalhe e persistência:

```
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

**snake** - o jogo do tutorial:

```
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

| | harth | LTUI | lua-curses | terminal.lua | lua-tui |
|---|---|---|---|---|---|
| Dependência | nenhuma | ncurses (lua-curses) | ncurses | Lua puro | Lua puro |
| Modelo | loop Elm (model/update/view) | árvore de widgets/menus | você desenha com curses | UI minimalista | helpers de prompt |
| Renderer com diff | sim (células) | via ncurses | via ncurses | não documentado | não |
| Componentes | list, viewport, textinput, help | widgets ricos (menus, diálogos) | nenhum | básico | headers, prompts, progress |
| Teste headless | harness embutido | não documentado | não documentado | não documentado | não documentado |
| Driver nativo opcional | harth-native (C) | é C por baixo | é C | não | não |
| Docs | guia + API + exemplos + tutorial | não documentado | não documentado | não documentado | não documentado |
| Plataforma | POSIX (Windows no roadmap) | multiplataforma | multiplataforma | multiplataforma | multiplataforma |

Baseado no que cada projeto publica hoje - correções são bem-vindas.
