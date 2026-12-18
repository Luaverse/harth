## Installing harth

From the repository checkout:

```sh
luarocks make harth-scm-1.rockspec
```

Or just run the examples from the repo root, where the default
`package.path` (`./?.lua`) already finds the module.

Check it:

```sh
lua -e 'print(require("harth") ~= nil)'
```

## The first program

Create `hello.lua`:

```lua
local harth = require("harth")
local layout = harth.layout

local app = {}

function app.init()
  return {}
end

function app.update(m, model)
  if m.type == "key" and m.name == "q" then
    return model, harth.cmd.quit()
  end
  return model
end

function app.view(model, size)
  return layout.place(size.w, size.h, layout.text("hello, harth"), "center", "middle")
end

app.driver = harth.drivers.stty.new()

harth.program.new(app):run()
```

Run it with `lua hello.lua` and quit with `q`.

## What you should see

The terminal clears, the text appears centered, and leaving with `q` brings
the previous screen back:

```
                  hello, harth
```

## Under the hood

`harth.program.new(app)` builds the loop; `:run()` does, in order:

1. enters the **alternate screen** (the terminal keeps what was there and
   restores it on exit) and hides the cursor;
2. puts the terminal in **raw mode** - keys arrive byte by byte, with no
   waiting for Enter and no echo;
3. calls `init` and keeps running `update`/`view` until someone asks for
   `cmd.quit()`;
4. restores everything - including when an error happens midway.

That is why your `update` receives each key as a message
(`{type = "key", name = "q"}`) instead of reading `io.stdin` by hand.

## Exercises

- change the text and align it right (`"right"` instead of `"center"`);
- show a counter that goes up on every `+` key (store it in `model.n`).
