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
