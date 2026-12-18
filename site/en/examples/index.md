# Examples

Example apps in the repo (`examples/`), from the smallest to the most
complete:

| Example | What it shows |
|---|---|
| [counter](/en/examples/counter) | the minimum: model, update, view |
| [filter-list](/en/examples/filter-list) | list with filter, viewport and detail pane |
| [tasks](/en/examples/tasks) | a complete app: list, input, modal, persistence |
| [snake](/en/examples/snake) | the [tutorial](/en/tutorial/) game: timers, collision, game over |

Each example exports its program as a spec - so the
[harness](/en/guide/testing) can drive it (that is what
`tests/unit/examples_spec.lua` does) - and also runs as a script
(`lua examples/snake.lua`).

There is also `examples/teal/counter.tl`, the Teal version of the counter.
