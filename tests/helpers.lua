local t = {}

function t.eq(actual, expected, name)
  if actual ~= expected then
    error(("%s\n  expected: %q\n  got:      %q"):format(name or "eq", tostring(expected), tostring(actual)), 2)
  end
end

return t
