# Roadmap

O que já existe e o que está planejado. Nada aqui tem prazo - a ordem é a intenção.

## Feito (v0.1)

- Núcleo em Lua puro: loop Elm, buffer de células, renderer com diff, layout, estilos, parser de entrada.
- Componentes: list com filtro e paginação, viewport, textinput, help/keymap.
- Harness de teste headless.
- Drivers: `stty` (Lua puro) e POSIX nativo em C (`harth-native`).
- Declarações de tipo para Teal (`harth.d.tl`).
- Exemplos (counter, filter-list, tasks, snake) e este site de docs em PT/EN.
- Tutorial: um mini jogo (Snake) do zero.

## Próximo

- **Declarações Teal por módulo** (`harth.buffer.d.tl`, ...) para quem faz `require("harth.<módulo>")`.
- **LuaJIT** - compatibilidade e, com ela, um driver para rodar embutido no Neovim.
- **Windows** - driver de console em C no `harth-native`.
- **Mouse e bracketed paste** no parser de entrada.
- **Performance** - profiling do renderer/buffer antes de qualquer otimização.
- **Mais componentes** - table, spinner, progress, textarea.
- **Publicação** - remote no GitLab e url real nos rockspecs.
- **macOS** - verificar o build do driver nativo (hoje só Linux foi validado).

## Documentação

- Página de cada módulo com exemplos completos (hoje a API é agrupada por área).
- Mais tutoriais: um app completo, um jogo diferente, Teal.
- Guia de contribuição e changelog público.
- Site publicado (GitLab Pages).

## Ideias

- Um gerador de site estático em Lua (para docs e tutoriais) - on-brand para a comunidade Lua.
- Um painel de projetos em Lua usando o harth.
