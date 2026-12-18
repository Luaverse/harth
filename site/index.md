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
      text: Guia
      link: /guia/
    - theme: alt
      text: Tutorial
      link: /tutorial/
    - theme: alt
      text: Exemplos
      link: /exemplos/

features:
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="4" width="20" height="16" rx="3"/><path d="M7 9l3 3-3 3"/><path d="M13 15h5"/></svg>'
    title: Lua puro, zero dependências
    details: Loop Elm, buffer de células, layout e componentes - tudo em Lua 5.4 que se lê.
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="8" y="3" width="13" height="13" rx="2"/><path d="M4 8v11a2 2 0 0 0 2 2h11"/></svg>'
    title: Renderer com diff
    details: Só os bytes que mudaram vão para o terminal. Sem flicker, sem redesenho desnecessário.
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M8 12.5l2.5 2.5L16 9.5"/></svg>'
    title: Testável de verdade
    details: O harth inclui um harness - um driver falso que deixa você mandar teclas, controlar o relógio e ler a tela como texto, sem terminal.
  - icon: '<svg xmlns="http://www.w3.org/2000/svg" width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><path d="M9 2v5"/><path d="M15 2v5"/><path d="M6 7h12v4a6 6 0 0 1-12 0z"/><path d="M12 17v5"/></svg>'
    title: Driver plugável
    details: stty puro em Lua por padrão; um driver POSIX nativo em C é opcional (harth-native).
---

## Em uso

Capturas reais dos apps de exemplo do repositório:

<div class="split">
<div class="split-visual">

<ShotGallery :items='[
  {"label": "counter", "src": "/screenshots/counter.png"},
  {"label": "filter-list", "src": "/screenshots/filter-list.png"},
  {"label": "tasks", "src": "/screenshots/tasks.png"},
  {"label": "snake", "src": "/screenshots/snake.png"}
]' />

</div>
<div class="split-text">

- **counter** - o app mínimo: model, update e view.
- **filter-list** - lista com filtro digitado, viewport e painel de detalhe.
- **tasks** - um app completo: input de texto, confirmação, ajuda e persistência em arquivo.
- **snake** - o jogo do tutorial: timers, colisão e game over.

Cada um exporta o seu programa como spec, então os testes dirigem os apps
pelo harness - é o que `tests/unit/examples_spec.lua` faz.

</div>
</div>

## Uma interface simples

<div class="split">
<div class="split-text">

**O que ele faz:** abre uma caixa com um contador - `+` e `-` mudam o número e `q` encerra.

Por dentro:

- `harth.program.new{...}` monta o loop e `:run()` liga o terminal: tela alternativa, modo raw e restauração garantida na saída (até em erro).
- `init` devolve o model inicial, aqui `{ n = 0 }` - o model é só uma tabela sua.
- `update` recebe cada mensagem (`{ type = "key", name = "+" }`, resize, timer...) e muta o model.
- `view` monta o Buffer: `ui.text` cria as linhas, `ui.vjoin` empilha, `ui.box` põe borda e padding, e `ui.place` centraliza no tamanho do terminal.
- `cmd.quit()` enfileira o encerramento; o loop para depois que essa mensagem passa pelo `update`.

**Anatomia de uma interface harth**

- **Model** - o estado do app, uma tabela sua.
- **Msg** - eventos: tecla, resize, timer ou mensagens suas.
- **update(msg, model)** - a única função que muda o estado.
- **view(model, size) → Buffer** - desenha o estado; `text`/`vjoin`/`box`/`place` compõem e `style` define cores.
- **Driver** - lê e escreve no terminal; o loop (`program`) liga tudo.

```
teclado → driver → input → Msg → update → Model → view → Buffer → render (diff) → driver → terminal
```

</div>
<div class="split-code">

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
      child = ui.vjoin(
        ui.text("contador: " .. model.n),
        ui.text("+/- muda · q sai")
      ),
      border = "rounded",
      padding = 1,
    }
    return ui.place(size.w, size.h, body, "center", "middle")
  end,
  driver = harth.drivers.stty.new(),
}):run()
```

</div>
</div>

## Comparação com outras libs de TUI em Lua

<div class="lib-compare">
<table>
  <thead>
    <tr><th>Lib</th><th>Base</th><th>Modelo</th><th>Diferenciais</th><th>Teste headless</th></tr>
  </thead>
  <tbody>
    <tr class="own">
      <td><strong>harth</strong></td>
      <td>Lua 5.4 puro</td>
      <td>loop Elm (model / update / view)</td>
      <td>diff de células, componentes (list, viewport, textinput, help), driver nativo em C opcional, Teal</td>
      <td><span class="badge yes">✓ harness</span></td>
    </tr>
    <tr>
      <td><strong>LTUI</strong></td>
      <td>ncurses</td>
      <td>árvore de widgets e menus</td>
      <td>widgets ricos (menus, diálogos), usado pelo xmake</td>
      <td><span class="badge muted">—</span></td>
    </tr>
    <tr>
      <td><strong>lua-curses</strong></td>
      <td>ncurses</td>
      <td>baixo nível</td>
      <td>controle total, você desenha com curses</td>
      <td><span class="badge muted">—</span></td>
    </tr>
    <tr>
      <td><strong>terminal.lua</strong></td>
      <td>Lua puro</td>
      <td>minimalista</td>
      <td>sem dependências, primitivas de terminal</td>
      <td><span class="badge muted">—</span></td>
    </tr>
    <tr>
      <td><strong>lua-tui</strong></td>
      <td>Lua puro</td>
      <td>helpers de prompt</td>
      <td>headers, prompts, progress bars</td>
      <td><span class="badge muted">—</span></td>
    </tr>
  </tbody>
</table>
</div>

Baseado no que cada projeto publica hoje - correções são bem-vindas. O harth é POSIX primeiro (Windows está no roadmap).

## Licença

MIT © 2026 Jorge - o texto completo está no `LICENSE` do repositório.
