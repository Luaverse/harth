package.path = "./?.lua;./?/init.lua;" .. package.path
local helpers = require("tests.helpers")

local files = {}
local p = assert(io.popen("find tests/unit -maxdepth 1 -name '*_spec.lua' | sort"))
for line in p:lines() do files[#files + 1] = line end
p:close()

local passed, failed = 0, 0
for _, file in ipairs(files) do
  local chunk = assert(loadfile(file))
  local spec = chunk()
  local ok, err = pcall(spec, helpers)
  if ok then
    passed = passed + 1
    io.write("ok   ", file, "\n")
  else
    failed = failed + 1
    io.write("FAIL ", file, "\n", tostring(err), "\n")
  end
end
io.write(("%d passed, %d failed\n"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
