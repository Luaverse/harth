-- harth.msg: constructors for the message tables components and programs exchange.
-- Zero-dependency, Lua 5.4.

local msg = {}

function msg.key(name)
  return { type = "key", name = name }
end

function msg.resize(w, h)
  return { type = "resize", w = w, h = h }
end

function msg.quit()
  return { type = "quit" }
end

return msg
