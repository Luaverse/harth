# Rendering

## Buffer: the screen as a cell grid

Everything on screen is a `Buffer`: `w` columns × `h` rows of `{ ch, style }`
cells.

```lua
local buffer = harth.buffer
local b = buffer.new(20, 5)
b:set(1, 1, "hello", harth.style.none)   -- 1-based, clips at the edges
b:fill(1, 3, 20, 1, "-", harth.style.none)
print(b:text())                          -- plain-text dump
```

Wide characters (CJK, emoji) occupy **two cells**: the first holds the
character, the second is a continuation (`ch = ""`). All column math goes
through `harth.width`, so accents, CJK and emoji never misalign.

## Frame diff

The program keeps the last drawn frame and writes only the difference:

```lua
local out = harth.render.diff(old_buffer, new_buffer)
-- only the cursor moves and characters that changed
```

When nothing changed, `diff` returns `""` and nothing is written. Equal rows
are skipped whole; inside a row only changed runs are rewritten with the
minimal SGR escapes.

Two contract rules:

- `view` must return a **fresh** Buffer each frame (the program keeps the
  previous one to diff against; a recycled buffer would freeze the screen);
- when the buffer shrinks, diffing is not enough - the program clears the
  screen and repaints everything.

## Alternate screen

On start the program enters the alternate screen and hides the cursor; on
exit it restores everything. Your app never has to deal with that directly.
