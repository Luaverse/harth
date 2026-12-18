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

Capturas reais dos apps de exemplo do repo:

<div class="shot-grid">
  <figure><img src="/screenshots/counter.svg" alt="counter"><figcaption>counter - o app mínimo</figcaption></figure>
  <figure><img src="/screenshots/filter-list.svg" alt="filter-list"><figcaption>filter-list - lista, filtro e viewport</figcaption></figure>
  <figure><img src="/screenshots/tasks.svg" alt="tasks"><figcaption>tasks - app completo com persistência</figcaption></figure>
  <figure><img src="/screenshots/snake.svg" alt="snake"><figcaption>snake - o jogo do tutorial</figcaption></figure>
</div>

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

| Lib | Base | Modelo | Diff | Testes |
|---|---|---|---|---|
| **harth** | Lua 5.4 puro | loop Elm + componentes | ✅ células | ✅ harness |
| LTUI | ncurses | widgets/menus | via ncurses | – |
| lua-curses | ncurses | baixo nível | via ncurses | – |
| terminal.lua | Lua puro | minimalista | – | – |
| lua-tui | Lua puro | helpers de prompt | – | – |

Legenda: ✅ embutido · via ncurses = o backend cuida · – não documentado. Baseado no que cada projeto publica hoje - correções bem-vindas. O harth é POSIX primeiro (Windows está no roadmap).

## Licença

MIT © 2026 Jorge - o texto completo está no `LICENSE` do repositório.
