import { defineConfig } from "vitepress"

export default defineConfig({
  lang: "pt-BR",
  title: "harth",
  description: "Framework de TUI nativo em Lua, sem dependências",
  head: [["meta", { name: "theme-color", content: "#2e7d32" }]],
  themeConfig: {
    nav: [
      { text: "Guia", link: "/guia/" },
      { text: "API", link: "/api/" },
      { text: "Exemplos", link: "/exemplos/" },
      { text: "Tutorial", link: "/tutorial/" },
    ],
    sidebar: {
      "/guia/": [
        {
          text: "Guia",
          items: [
            { text: "O que é o harth", link: "/guia/" },
            { text: "Instalação", link: "/guia/instalacao" },
            { text: "Arquitetura", link: "/guia/arquitetura" },
            { text: "O loop Elm", link: "/guia/loop-elm" },
            { text: "Renderização", link: "/guia/renderizacao" },
            { text: "Layout e estilo", link: "/guia/layout" },
            { text: "Entrada", link: "/guia/entrada" },
            { text: "Drivers", link: "/guia/drivers" },
            { text: "Testes", link: "/guia/testes" },
          ],
        },
      ],
      "/api/": [
        {
          text: "API",
          items: [
            { text: "Visão geral", link: "/api/" },
            { text: "Núcleo (program, cmd, msg)", link: "/api/nucleo" },
            { text: "Desenho (buffer, layout, style, width)", link: "/api/desenho" },
            { text: "Entrada (input, key, keymap)", link: "/api/entrada" },
            { text: "Componentes", link: "/api/componentes" },
            { text: "Testes e drivers", link: "/api/testes-drivers" },
          ],
        },
      ],
      "/exemplos/": [
        {
          text: "Exemplos",
          items: [
            { text: "Visão geral", link: "/exemplos/" },
            { text: "counter", link: "/exemplos/counter" },
            { text: "filter-list", link: "/exemplos/filter-list" },
            { text: "tasks", link: "/exemplos/tasks" },
            { text: "snake", link: "/exemplos/snake" },
          ],
        },
      ],
      "/tutorial/": [
        {
          text: "Tutorial: um mini jogo",
          items: [
            { text: "Introdução", link: "/tutorial/" },
            { text: "Instalando e o primeiro programa", link: "/tutorial/setup" },
            { text: "O loop Elm", link: "/tutorial/loop" },
            { text: "O tabuleiro", link: "/tutorial/tabuleiro" },
            { text: "Teclado e direções", link: "/tutorial/teclado" },
            { text: "Tempo: a cobra anda", link: "/tutorial/tempo" },
            { text: "Comida, crescimento e estilo", link: "/tutorial/comida" },
            { text: "Game over e reinício", link: "/tutorial/game-over" },
            { text: "Testando sem terminal", link: "/tutorial/testes" },
            { text: "O jogo completo", link: "/tutorial/final" },
          ],
        },
      ],
    },
    search: { provider: "local" },
    outline: { label: "Nesta página", level: [2, 3] },
    docFooter: { prev: "Anterior", next: "Próximo" },
    returnToTopLabel: "Voltar ao topo",
    sidebarMenuLabel: "Menu",
    darkModeSwitchLabel: "Tema",
    langMenuLabel: "Idioma",
  },
})
