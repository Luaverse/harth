local style = require("harth.style")

return function(t)
  style.set_profile("truecolor")
  local a = style.define({ fg = "#ff0000", bold = true })
  local b = style.define({ bold = true, fg = "#ff0000" })
  t.eq(a, b, "same spec interns to same id")
  t.eq(a ~= style.none, true, "not none")
  t.eq(style.sgr(a), "\27[1;38;2;255;0;0m", "truecolor SGR")
  t.eq(style.sgr(style.none), "", "none renders nothing")

  style.set_profile("256")
  t.eq(style.sgr(a), "\27[1;38;5;196m", "256-color fallback")

  style.set_profile("16")
  t.eq(style.sgr(a), "\27[1;31m", "16-color fallback")

  t.eq(style.reset, "\27[0m", "reset")

  style.set_profile("truecolor")
  t.eq(style.define({}), style.none, "empty spec is none")

  local c = style.define({ fg = 196, bg = "#00ff00" })
  t.eq(style.sgr(c), "\27[38;2;255;0;0;48;2;0;255;0m", "index fg expands, truecolor bg")

  local d = style.define({ underline = true, blink = true, bold = true })
  t.eq(style.sgr(d), "\27[1;5;4m", "attribute order: bold, blink, underline")

  t.eq(style.sgr(a, "16"), "\27[1;31m", "profile argument overrides active profile")

  local bright = style.define({ fg = "#ffffff" })
  t.eq(style.sgr(bright, "16"), "\27[97m", "bright white uses bright code")

  local gray = style.define({ fg = "#808080" })
  t.eq(style.sgr(gray, "256"), "\27[38;5;244m", "gray ramp in 256")

  style.set_profile("truecolor")
  t.eq(style.profile(), "truecolor", "profile reports active profile")
end
