# The complete game and next steps

The final code of this tutorial is `examples/snake.lua` in the repository -
checkpoint 6, with the real driver and the guard that lets tests `require`
it:

```sh
lua examples/snake.lua
```

Controls: arrows or `hjkl`, `enter` restarts, `q` quits.

## What you built

- a complete harth app: `init`/`update`/`view` with its own model;
- keyboard input with a sequence parser;
- animation with timers (`cmd.every`);
- drawing with buffer, layout, borders and interned styles;
- collisions, game over and restart;
- interface tests without a terminal.

## Exercises

- **Persistent high score**: save the best score to a file (preferably as a
  command, not inside `update` - see `examples/tasks.lua`).
- **Tail collision**: the tail leaves its cell on the same tick; allow moving
  there when not eating.
- **Levels**: every 5 foods, decrease `TICK_MS`.
- **Better colors**: different head styles per direction.
- **Pause**: `p` freezes the game.
- **Teal port**: harth publishes `harth.d.tl`; try `tl check` on your port
  (the Teal example only exists for the counter so far).

## Next steps with harth

- read the [Guide](/en/guide/) for the module overview;
- see `examples/tasks.lua`: a complete app with list, filter, input, viewport
  and persistence;
- the [API](/en/api/) has the reference for every function;
- the harness makes it easy to drive any app from tests - start with yours.

Have fun.
