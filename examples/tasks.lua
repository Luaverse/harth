-- examples/tasks: a complete small app built on harth.
-- Keys: a add, space/enter toggle, d delete (then y/n), typing filters,
-- backspace edits the filter, esc clears it, tab switches to the detail
-- pane (j/k scroll it there), ? help, q quit.
--
-- Requiring this file returns the program spec. `tasks.storage` points at
-- the persisted task file (tests override it); the default is
-- $XDG_DATA_HOME/harth/tasks.tsv (or ~/.local/share/harth/tasks.tsv).

local harth = require("harth")

local layout = harth.layout
local key = harth.key
local help_comp = harth.components.help
local list_comp = harth.components.list
local textinput = harth.components.textinput
local viewport = harth.components.viewport

local tasks = {}

local data_home = os.getenv("XDG_DATA_HOME") or ((os.getenv("HOME") or ".") .. "/.local/share")
tasks.storage = data_home .. "/harth/tasks.tsv"

local bindings = {
  { keys = { "a" }, help = "add" },
  { keys = { "space", "enter" }, help = "toggle" },
  { keys = { "d" }, help = "delete" },
  { keys = { "tab" }, help = "detail" },
  { keys = { "?" }, help = "help" },
  { keys = { "q" }, help = "quit" },
}
local help = help_comp.new(bindings)

local S = {
  header = harth.style.define{ bold = true },
  done = harth.style.define{ dim = true, strikethrough = true },
  border = harth.style.define{ fg = "#5f87af" },
  status = harth.style.define{ fg = "#d7af5f" },
  prompt = harth.style.define{ bold = true },
}

local function load(path)
  local out = {}
  local f = io.open(path, "r")
  if not f then return out end
  for line in f:lines() do
    local done, title = line:match("^(%d)\t(.-)$")
    if title then out[#out + 1] = { title = title, done = done == "1" } end
  end
  f:close()
  return out
end

-- The save runs as a harth command, so writing the file is an effect of the
-- loop instead of hidden work inside update.
local function save_cmd(model)
  local path = model.storage
  return harth.cmd.run(function()
    local dir = path:match("^(.*)/[^/]+$")
    if dir then os.execute("mkdir -p '" .. dir .. "'") end
    local f = io.open(path, "w")
    if f then
      for _, task in ipairs(model.tasks) do
        f:write(task.done and "1" or "0", "\t", task.title, "\n")
      end
      f:close()
    end
    return nil
  end)
end

-- Case-insensitive subsequence filter over task titles. The app owns it (and
-- hands it to the list) so it can map the list cursor back to the task.
local function filter(items, text)
  local needle = text:lower()
  local out = {}
  for _, item in ipairs(items) do
    local hay, hi, ni, matched = tostring(item.title):lower(), 1, 1, true
    while ni <= #needle do
      local found = false
      while hi <= #hay do
        if hay:sub(hi, hi) == needle:sub(ni, ni) then
          found = true
          hi = hi + 1
          break
        end
        hi = hi + 1
      end
      if not found then
        matched = false
        break
      end
      ni = ni + 1
    end
    if matched then out[#out + 1] = item end
  end
  return out
end

local function visible(model)
  return filter(model.tasks, model.list_state.filter)
end

local function selected(model)
  return visible(model)[model.list_state.cursor]
end

local function toggle(model)
  local item = selected(model)
  if not item then return false end
  item.done = not item.done
  model.message = (item.done and "feita: " or "reaberta: ") .. item.title
  return true
end

local function detail_lines(model)
  local item = selected(model)
  if not item then return { "nenhuma tarefa selecionada" } end
  local items = visible(model)
  return {
    "Titulo: " .. item.title,
    "Status: " .. (item.done and "feita" or "pendente"),
    "Posicao: " .. model.list_state.cursor .. " de " .. #items,
    "Total: " .. #model.tasks .. " tarefa(s)",
    "Filtro: " .. (model.list_state.filter == "" and "(nenhum)" or model.list_state.filter),
  }
end

function tasks.init()
  local model = {
    tasks = load(tasks.storage),
    storage = tasks.storage,
    mode = "normal", -- normal | adding | confirm
    focus = "list", -- list | detail
    show_help = false,
    message = "",
    draft = { value = "", cursor = 1 },
    list_state = { filter = "", cursor = 1, offset = 0 },
    detail_state = { y = 1, content = layout.text("") },
  }
  model.task_list = list_comp.new{
    items = model.tasks,
    filter = filter,
    delegate = function(item, index, is_selected)
      local style_id = item.done and S.done or harth.style.none
      return layout.text((item.done and "[x] " or "[ ] ") .. item.title, style_id)
    end,
    width = 40,
    height = 10,
  }
  model.add_input = textinput.new{ placeholder = "nova tarefa", width = 40 }
  model.detail = viewport.new{ width = 40, height = 4 }
  return model
end

function tasks.update(m, model)
  if model.mode == "adding" then
    if key.matches(m, "enter") then
      local value = model.draft.value
      model.mode = "normal"
      if value ~= "" then
        table.insert(model.tasks, { title = value, done = false })
        model.message = "adicionada: " .. value
        return model, save_cmd(model)
      end
    elseif key.matches(m, "esc") then
      model.mode = "normal"
    else
      model.add_input:update(m, model.draft)
    end
    return model
  end

  if model.mode == "confirm" then
    if key.matches(m, "y") then
      local item = selected(model)
      for i, task in ipairs(model.tasks) do
        if task == item then
          table.remove(model.tasks, i)
          break
        end
      end
      model.mode = "normal"
      model.message = "removida: " .. (item and item.title or "-")
      return model, save_cmd(model)
    elseif key.matches(m, "n") or key.matches(m, "esc") then
      model.mode = "normal"
    end
    return model
  end

  if model.show_help then
    if key.matches(m, "?") or key.matches(m, "esc") then
      model.show_help = false
    end
    return model
  end

  if key.matches(m, "q") then
    return model, harth.cmd.quit()
  elseif key.matches(m, "?") then
    model.show_help = true
  elseif key.matches(m, "a") then
    model.mode = "adding"
    model.draft = { value = "", cursor = 1 }
  elseif key.matches(m, "space") then
    if toggle(model) then return model, save_cmd(model) end
  elseif key.matches(m, "d") then
    if selected(model) then model.mode = "confirm" end
  elseif key.matches(m, "tab") then
    model.focus = model.focus == "list" and "detail" or "list"
  elseif key.matches(m, "esc") then
    model.list_state.filter = ""
  elseif model.focus == "detail" then
    model.detail:update(m, model.detail_state)
  else
    local _, _, event = model.task_list:update(m, model.list_state)
    if event and event.type == "choose" then
      if toggle(model) then return model, save_cmd(model) end
    end
  end
  return model
end

function tasks.view(model, size)
  local w, h = size.w, size.h
  local done = 0
  for _, task in ipairs(model.tasks) do
    if task.done then done = done + 1 end
  end

  local header = layout.text((" harth tasks   %d/%d feitas "):format(done, #model.tasks), S.header)

  local list_h = math.max(1, h - 12)
  model.task_list.width = math.max(1, w - 2)
  model.task_list.height = list_h
  local list_view = model.task_list:view(model.list_state)

  model.detail.width = math.max(1, w - 2)
  model.detail.height = 4
  model.detail_state.content = layout.text(table.concat(detail_lines(model), "\n"))
  local detail_view = model.detail:view(model.detail_state)

  local body
  if model.show_help then
    body = help:full(math.max(1, w))
  else
    body = layout.vjoin(
      layout.box{ child = list_view, border = "rounded", style_id = S.border },
      layout.box{ child = detail_view, border = "rounded", style_id = S.border }
    )
  end

  local input_row
  if model.mode == "adding" then
    model.add_input.width = math.max(1, w - 8)
    input_row = layout.hjoin(layout.text(" nova: ", S.prompt), model.add_input:view(model.draft))
  elseif model.mode == "confirm" then
    input_row = layout.text((" deletar '%s'? (y/n)"):format(selected(model) and selected(model).title or "-"), S.prompt)
  else
    input_row = layout.text("")
  end

  local filter_text = model.list_state.filter
  local status = layout.text(
    " " .. (model.message ~= "" and model.message or ("filtro: " .. (filter_text == "" and "-" or filter_text))),
    S.status
  )
  local help_line = help:view(math.max(1, w))

  local screen = layout.vjoin(header, body, input_row, help_line, status)
  return layout.place(w, h, screen, "left", "top")
end

tasks.driver = harth.drivers.stty.new()

if arg and arg[0] and arg[0]:match("tasks%.lua$") then
  harth.program.new(tasks):run()
end

return tasks
