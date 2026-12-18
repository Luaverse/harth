-- harth.cmd: combinators for commands.
-- A Cmd is a function(ctx) run for its effects on ctx:
--   ctx.after(ms, msg), ctx.every(ms, msg), ctx.quit()
-- Zero-dependency, Lua 5.4.

local cmd = {}

function cmd.quit()
  return function(ctx)
    ctx.quit()
  end
end

function cmd.tick(ms, msg_factory)
  msg_factory = msg_factory or function() return { type = "tick" } end
  return function(ctx)
    ctx.after(ms, msg_factory())
  end
end

function cmd.every(ms, msg_factory)
  return function(ctx)
    ctx.every(ms, msg_factory())
  end
end

function cmd.batch(...)
  local cmds = { ... }
  return function(ctx)
    for _, c in ipairs(cmds) do
      c(ctx)
    end
  end
end

function cmd.run(fn)
  return function()
    return fn()
  end
end

return cmd
