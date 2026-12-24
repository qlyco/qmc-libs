local ui = include("libui")

local saving = {}

local function short_path(path)
  local name = path:match("[^/]*$")

  return fullpath(name) == path and name or path
end

local function to_path(name, ending)
  if ending and name:sub(-#ending):lower() ~= ending then
    name = name .. ending
  end

  return fullpath(name)
end

local function store_with_toast(store_file, path, on_saved)
  local is_ok, problem = pcall(store_file, path)

  if not is_ok then
    ui.toast((tostring(problem):gsub("^[^:]*:%d+: ", "")))
    return false
  end

  ui.toast("Saved")

  if on_saved then
    on_saved()
  end

  return true
end

-- Asks for a name and calls store_file with the new path. The path and the ending can be nil.
function saving.save_box(path, ending, store_file, on_saved)
  local ask

  local function write(name, new_path)
    if not store_with_toast(store_file, new_path, on_saved) then
      ask(name)
    end
  end

  local function check(name)
    local new_path = to_path(name, ending)

    if not name:match("%S") then
      ask(name)
    elseif new_path == path or fstat(new_path) == nil then
      write(name, new_path)
    elseif fstat(new_path) == "folder" then
      ui.toast("This is a folder")
      ask(name)
    else
      ui.message_box("Replace " .. new_path:match("[^/]*$") .. "?", {
        { "Yes", function() write(name, new_path) end },
        { "No", function() ask(name) end },
      })
    end
  end

  function ask(name)
    ui.text_box("Save as", name, check)
  end

  ask(path and short_path(path) or "")
end

-- Only asks for a name when there is no path yet, or when it needs another ending.
function saving.save(path, ending, store_file, on_saved)
  local has_name = path ~= nil and to_path(path, ending) == path

  if not has_name or not store_with_toast(store_file, path, on_saved) then
    saving.save_box(path, ending, store_file, on_saved)
  end
end

-- Asks before it exits. save_changes gets a function to call after saving.
function saving.leave_box(save_changes)
  ui.message_box("Save changes?", {
    { "Yes", function() save_changes(exit) end },
    { "No", exit },
    { "Cancel", function() end },
  })
end

return saving
