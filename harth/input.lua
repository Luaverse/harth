-- harth.input: incremental terminal input parser.
-- Zero-dependency, Lua 5.4.
--
-- A Parser keeps a byte buffer between reads, so multi-byte UTF-8 characters
-- and escape sequences split across reads are reassembled before being
-- emitted. feed() returns every complete token it can parse; flush() resolves
-- an incomplete tail after a read timeout.

local input = {}
local Parser = {}
Parser.__index = Parser

function input.new()
  return setmetatable({ buf = "" }, Parser)
end

-- UTF-8 decoding, kept inline so input has no dependencies.

local function cont(b)
  return b ~= nil and b >= 0x80 and b <= 0xBF
end

-- Decode one UTF-8 sequence at byte i.
-- Returns codepoint, next index on success; nil, "incomplete" when more
-- bytes are needed; nil, "invalid" when the bytes cannot form a sequence.
local function utf8_at(s, i)
  local b1 = s:byte(i)
  if b1 == nil then return nil, "incomplete" end
  if b1 < 0x80 then return b1, i + 1 end

  local need
  if b1 >= 0xC2 and b1 <= 0xDF then
    need = 2
  elseif b1 >= 0xE0 and b1 <= 0xEF then
    need = 3
  elseif b1 >= 0xF0 and b1 <= 0xF4 then
    need = 4
  else
    return nil, "invalid"
  end

  for k = 1, need - 1 do
    local b = s:byte(i + k)
    if b == nil then return nil, "incomplete" end
    local ok
    if k == 1 then
      if b1 == 0xE0 then
        ok = b >= 0xA0 and b <= 0xBF -- overlong
      elseif b1 == 0xED then
        ok = b >= 0x80 and b <= 0x9F -- surrogates
      elseif b1 == 0xF0 then
        ok = b >= 0x90 and b <= 0xBF -- overlong
      elseif b1 == 0xF4 then
        ok = b >= 0x80 and b <= 0x8F -- above U+10FFFF
      else
        ok = cont(b)
      end
    else
      ok = cont(b)
    end
    if not ok then return nil, "invalid" end
  end

  local cp
  if need == 2 then
    cp = (b1 - 0xC0) * 0x40 + (s:byte(i + 1) - 0x80)
  elseif need == 3 then
    cp = (b1 - 0xE0) * 0x1000 + (s:byte(i + 1) - 0x80) * 0x40 + (s:byte(i + 2) - 0x80)
  else
    cp = (b1 - 0xF0) * 0x40000 + (s:byte(i + 1) - 0x80) * 0x1000
      + (s:byte(i + 2) - 0x80) * 0x40 + (s:byte(i + 3) - 0x80)
  end
  return cp, i + need
end

-- Key names.

local CSI_LETTER = {
  A = "up", B = "down", C = "right", D = "left",
  H = "home", F = "end", Z = "shift+tab",
}

local CSI_TILDE = {
  ["1"] = "home", ["2"] = "insert", ["3"] = "delete", ["4"] = "end",
  ["5"] = "pgup", ["6"] = "pgdn", ["7"] = "home", ["8"] = "end",
}

local CTRL_PUNCT = { "\\", "]", "^", "_" } -- bytes 28..31

local function control_name(b)
  if b == 0 then return "ctrl+space" end
  if b == 8 or b == 127 then return "backspace" end
  if b == 9 then return "tab" end
  if b == 10 or b == 13 then return "enter" end
  if b >= 1 and b <= 26 then return "ctrl+" .. string.char(b + 96) end
  if b >= 28 and b <= 31 then return "ctrl+" .. CTRL_PUNCT[b - 27] end
  return "unknown"
end

local function key_msg(name, seq)
  return { type = "key", name = name, seq = seq }
end

local function csi_name(final, params)
  local ch = string.char(final)
  if ch == "~" then return CSI_TILDE[params] or "unknown" end
  return CSI_LETTER[ch] or "unknown"
end

-- Escape sequences starting at byte i.
local function parse_escape(s, i)
  local b = s:byte(i + 1)
  if b == nil then return nil end -- lone ESC: wait for more bytes or flush

  if b == 0x5B then -- CSI: ESC [ params... final
    local j = i + 2
    while true do
      local f = s:byte(j)
      if f == nil then return nil end -- no final byte yet
      if f >= 0x40 and f <= 0x7E then
        return key_msg(csi_name(f, s:sub(i + 2, j - 1)), s:sub(i, j)), j + 1
      end
      j = j + 1
    end
  end

  if b == 0x4F then -- SS3: ESC O + one byte
    local f = s:byte(i + 2)
    if f == nil then return nil end
    return key_msg(CSI_LETTER[string.char(f)] or "unknown", s:sub(i, i + 2)), i + 3
  end

  if b >= 0x20 and b <= 0x7E then -- alt + printable ASCII
    return key_msg("alt+" .. string.char(b), s:sub(i, i + 1)), i + 2
  end

  if b >= 0xC2 then -- alt + multi-byte printable character
    local cp, nxt = utf8_at(s, i + 1)
    if not cp then
      if nxt == "incomplete" then return nil end
      return key_msg("unknown", s:sub(i, i)), i + 1
    end
    return key_msg("alt+" .. s:sub(i + 1, nxt - 1), s:sub(i, nxt - 1)), nxt
  end

  -- ESC followed by a byte that cannot extend any sequence: the ESC stands alone.
  return key_msg("unknown", s:sub(i, i)), i + 1
end

-- Parse one token at byte i.
-- Returns msg, next index; or nil when the bytes at i are an incomplete
-- sequence that a later feed may complete.
local function parse_one(s, i)
  local b = s:byte(i)
  if b == 27 then
    return parse_escape(s, i)
  elseif b < 0x20 or b == 0x7F then
    return key_msg(control_name(b), s:sub(i, i)), i + 1
  end

  local cp, nxt = utf8_at(s, i)
  if not cp then
    if nxt == "incomplete" then return nil end
    return key_msg("unknown", s:sub(i, i)), i + 1
  end
  local seq = s:sub(i, nxt - 1)
  return key_msg(cp == 0x20 and "space" or seq, seq), nxt
end

function Parser:feed(bytes)
  self.buf = self.buf .. bytes
  local s = self.buf
  local msgs = {}
  local i = 1
  while i <= #s do
    local msg, nxt = parse_one(s, i)
    if not msg then break end -- keep the incomplete tail for the next feed
    msgs[#msgs + 1] = msg
    i = nxt
  end
  self.buf = s:sub(i)
  return msgs
end

-- Resolve an incomplete tail after a read timeout: a lone ESC becomes "esc",
-- anything else "unknown". A buffer holding a complete token is left alone.
function Parser:flush()
  if self.buf == "" then return {} end
  if parse_one(self.buf, 1) ~= nil then return {} end
  local seq = self.buf
  self.buf = ""
  return { key_msg(seq == "\27" and "esc" or "unknown", seq) }
end

return input
