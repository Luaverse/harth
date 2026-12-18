local width = require("harth.width")

return function(t)
  t.eq(width.string("abc"), 3, "ascii")
  t.eq(width.string(""), 0, "empty")
  t.eq(width.string("ç"), 1, "latin-1 supplement")
  t.eq(width.string("漢字"), 4, "CJK wide")
  t.eq(width.string("e\204\129"), 1, "combining acute has zero width")
  t.eq(width.string("😀"), 2, "emoji wide")
  t.eq(width.string("\240\159\145\169\226\128\141\240\159\154\128"), 4, "ZWJ is zero width (documented simplification: widths sum)")

  local cp, nxt = width.utf8_decode("aç", 2)
  t.eq(cp, 231, "decode ç")
  t.eq(nxt, 4, "next index after 2-byte char")
  t.eq(width.utf8_decode("\204", 1), nil, "incomplete sequence")

  t.eq(width.utf8_encode(231), "ç", "encode")

  local long = string.rep("漢", 100)
  t.eq(width.string(long), 200, "wide sum")
end
