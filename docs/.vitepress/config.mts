import { defineConfig } from "vitepress"

const ptSidebar = {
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
        { text: "Roadmap", link: "/guia/roadmap" },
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
}

const enSidebar = {
  "/en/guide/": [
    {
      text: "Guide",
      items: [
        { text: "What harth is", link: "/en/guide/" },
        { text: "Installation", link: "/en/guide/installation" },
        { text: "Architecture", link: "/en/guide/architecture" },
        { text: "The Elm loop", link: "/en/guide/elm-loop" },
        { text: "Rendering", link: "/en/guide/rendering" },
        { text: "Layout and style", link: "/en/guide/layout" },
        { text: "Input", link: "/en/guide/input" },
        { text: "Drivers", link: "/en/guide/drivers" },
        { text: "Testing", link: "/en/guide/testing" },
        { text: "Roadmap", link: "/en/guide/roadmap" },
      ],
    },
  ],
  "/en/api/": [
    {
      text: "API",
      items: [
        { text: "Overview", link: "/en/api/" },
        { text: "Core (program, cmd, msg)", link: "/en/api/core" },
        { text: "Drawing (buffer, layout, style, width)", link: "/en/api/drawing" },
        { text: "Input (input, key, keymap)", link: "/en/api/input" },
        { text: "Components", link: "/en/api/components" },
        { text: "Testing and drivers", link: "/en/api/testing-drivers" },
      ],
    },
  ],
  "/en/examples/": [
    {
      text: "Examples",
      items: [
        { text: "Overview", link: "/en/examples/" },
        { text: "counter", link: "/en/examples/counter" },
        { text: "filter-list", link: "/en/examples/filter-list" },
        { text: "tasks", link: "/en/examples/tasks" },
        { text: "snake", link: "/en/examples/snake" },
      ],
    },
  ],
  "/en/tutorial/": [
    {
      text: "Tutorial: a mini game",
      items: [
        { text: "Introduction", link: "/en/tutorial/" },
        { text: "Installing and the first program", link: "/en/tutorial/setup" },
        { text: "The Elm loop", link: "/en/tutorial/loop" },
        { text: "The board", link: "/en/tutorial/board" },
        { text: "Keyboard and directions", link: "/en/tutorial/keyboard" },
        { text: "Time: the snake moves", link: "/en/tutorial/time" },
        { text: "Food, growth and style", link: "/en/tutorial/food" },
        { text: "Game over and restart", link: "/en/tutorial/game-over" },
        { text: "Testing without a terminal", link: "/en/tutorial/testing" },
        { text: "The complete game", link: "/en/tutorial/final" },
      ],
    },
  ],
}

// Where the site is mounted. "/" for local dev and preview; the GitHub Pages
// workflow sets DOCS_BASE="/harth/" because the project site lives under
// https://luaverse.github.io/harth/.
const base = process.env.DOCS_BASE || "/"

export default defineConfig({
  base,
  title: "harth",
  description: "A zero-dependency terminal UI framework in Lua",
  head: [["meta", { name: "theme-color", content: "#2e7d32" }]],
  locales: {
    root: { label: "Português", lang: "pt-BR" },
    en: { label: "English", lang: "en" },
  },
  themeConfig: {
    logo: "/logo.svg",
    footer: { message: "harth · MIT License", copyright: "© 2026 Jorge" },
    search: { provider: "local" },
    sidebar: Object.assign({}, ptSidebar, enSidebar),
    returnToTopLabel: "Voltar ao topo",
    sidebarMenuLabel: "Menu",
    darkModeSwitchLabel: "Tema",
    langMenuLabel: "Idioma",
    locales: {
      root: {
        nav: [
          { text: "Guia", link: "/guia/" },
          { text: "API", link: "/api/" },
          { text: "Exemplos", link: "/exemplos/" },
          { text: "Tutorial", link: "/tutorial/" },
        ],
        outline: { label: "Nesta página", level: [2, 3] },
        docFooter: { prev: "Anterior", next: "Próximo" },
      },
      en: {
        nav: [
          { text: "Guide", link: "/en/guide/" },
          { text: "API", link: "/en/api/" },
          { text: "Examples", link: "/en/examples/" },
          { text: "Tutorial", link: "/en/tutorial/" },
        ],
        outline: { label: "On this page", level: [2, 3] },
        docFooter: { prev: "Previous", next: "Next" },
      },
    },
  },
})
