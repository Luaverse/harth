local keymap = require("harth.keymap")
local help = require("harth.components.help")
local msg = require("harth.msg")

return function(t)
  local km = keymap.new{
    { keys = { "up", "k" }, help = "up" },
    { keys = { "down", "j" }, help = "down" },
    { keys = { "q" }, help = "quit" },
  }

  t.eq(km:match(msg.key("k")).help, "up", "matches aliased key")
  t.eq(km:match(msg.key("x")), nil, "no match")
  t.eq(km:short_help(), "up/k up • down/j down • q quit", "short help joins keys and bindings")

  local h = help.new(km.bindings)
  local short = h:view(80):text()
  t.eq(short:find("up/k", 1, true) ~= nil, true, "short help lists keys")

  t.eq(h:full(80).h, 3, "full help one line per binding")
  t.eq(h:full(80):text(), "up/k    up\ndown/j  down\nq       quit", "full help pads keys")
  t.eq(h:view(5).w, 5, "short help truncates to width")

  t.eq(help.new{}:full(80).h, 0, "full help of no bindings is empty")
end
