# tasks

![tasks](/screenshots/tasks.svg)

A complete task manager - the template for a real app: filterable list, text
input, detail pane in a viewport, confirmation modal, help and file
persistence.

```sh
lua examples/tasks.lua
```

Keys: `a` adds, `space` toggles, `d` deletes (with `y/n`), typing filters,
`tab` switches to the detail pane, `?` help, `q` quits. Tasks are stored in
`$XDG_DATA_HOME/harth/tasks.tsv`.

<<< ../../../examples/tasks.lua
