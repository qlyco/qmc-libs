local ui = include("libui")

local BAR_HEIGHT = 18
local BUTTON_WIDTH = 20
local ICON_WIDTH = 10
local MARGIN = 6
local CHAR_WIDTH = 8
local TEXT_TOP = 3
local NAME_LEFT = 26
local LONGEST_NAME = 19
local SCREEN_WIDTH = 320

local BAR_COLOR = 24
local TEXT_COLOR = 3
local SELECTED_COLOR = 25

local KEY_NAMES = { esc = "escape", del = "delete" }

local menus = {}
local opened_menu = nil
local opened_name = nil

-- A shortcut is like "G" or "Ctrl Z".
local function is_shortcut_pressed(shortcut)
  local words = shortcut:lower():split(" ")
  local name = words[#words]
  local needs_ctrl = #words == 2

  -- Holding Ctrl Z goes back again and again.
  return key("ctrl") == needs_ctrl and keyp(KEY_NAMES[name] or name, needs_ctrl)
end

local function use_shortcuts(choices)
  if ui.is_popup_open() or ui.is_typing() then
    return
  end

  for _, choice in choices do
    local action, shortcut = choice[2], choice[3]

    if action and shortcut and is_shortcut_pressed(shortcut) then
      action()
      return
    end
  end
end

local function is_open(name)
  return opened_name == name and ui.is_popup_open(opened_menu)
end

local function open(name, choices, x, y)
  opened_name = name
  opened_menu = ui.menu(choices, x, y + BAR_HEIGHT)
end

-- Returns true while its menu is open.
local function draw_title(name, choices, x, y, width)
  if ui.pressed(x, y, width, BAR_HEIGHT) then
    open(name, choices, x, y)
  end

  if is_open(name) then
    fillrect(x, y, width, BAR_HEIGHT, SELECTED_COLOR)
  end

  use_shortcuts(choices)

  return is_open(name)
end

-- A button with three lines. The notes of the choices also work as keys.
function menus.menu_button(choices, x, y)
  draw_title(x .. ":" .. y, choices, x, y, BUTTON_WIDTH)

  for i = 0, 2 do
    fillrect(x + 5, y + 5 + i * 4, ICON_WIDTH, 2, TEXT_COLOR)
  end
end

-- Each menu is a pair of a name and its choices. While one is open, the mouse can move to the next one.
function menus.menu_bar(bar_menus)
  local mouse_x, mouse_y = mouse()
  local x = 0
  local is_any_open = false
  local menu_under_mouse = nil

  fillrect(0, 0, SCREEN_WIDTH, BAR_HEIGHT, BAR_COLOR)

  for _, menu in bar_menus do
    local name, choices = menu[1], menu[2]
    local width = #name * CHAR_WIDTH + 2 * MARGIN

    is_any_open = draw_title(name, choices, x, 0, width) or is_any_open
    text(name, x + MARGIN, TEXT_TOP, TEXT_COLOR)

    if mouse_x >= x and mouse_x < x + width and mouse_y < BAR_HEIGHT and not is_open(name) then
      menu_under_mouse = { name, choices, x, 0 }
    end

    x += width
  end

  if is_any_open and menu_under_mouse then
    open(table.unpack(menu_under_mouse))
  end
end

-- The top of a tool: a menu button and the name of its file.
function menus.title_bar(path, is_changed, choices)
  local name = path and path:match("[^/]*$") or "New file"

  if (utf8.len(name) or #name) > LONGEST_NAME then
    name = name:sub(1, (utf8.offset(name, LONGEST_NAME - 1) or LONGEST_NAME - 1) - 1) .. ".."
  end

  fillrect(0, 0, SCREEN_WIDTH, BAR_HEIGHT, BAR_COLOR)
  text(name .. (is_changed and " *" or ""), NAME_LEFT, TEXT_TOP, TEXT_COLOR)
  menus.menu_button(choices, 0, 0)
end

return menus
