local style = include("libui/style.lua")
local pointer = include("libui/pointer.lua")
local labels = include("libui/labels.lua")
local buttons = include("libui/buttons.lua")
local sliders = include("libui/sliders.lua")

local ROW_HEIGHT = 15
local MOST_ROWS = 14
local SMALLEST_WIDTH = 112
local MENU_MARGIN = 8
local BORDER = 3
local BOX_MARGIN = 16
local BOX_BUTTON_WIDTH = 72
local ARROW_SIZE = 7

local popups = {}
---@type any
local opened = nil
local clicked_dropdown, dropdown_choice = nil, nil

function popups.open(popup)
  opened = popup
  pointer.is_blocked = popup ~= nil
end

-- Without a popup, it is true for any of them.
function popups.is_open(popup)
  return opened ~= nil and (popup == nil or popup == opened)
end

-- While the popup itself is drawn, it is the only thing that can be clicked.
function popups.draw()
  if opened == nil then
    return
  end

  local popup = opened
  popups.open(nil)

  local clicked_action, stays_open = popup.draw(popup)

  -- The key that opened a popup does not close it.
  if clicked_action then
    clicked_action()
  elseif stays_open and (popup.is_new or not keyp("escape")) then
    popup.is_new = false
    popups.open(popup)
  end
end

function popups.draw_panel(popup)
  fillrect(popup.x, popup.y, popup.width, popup.height, style.PANEL_COLOR)
  rect(popup.x, popup.y, popup.width, popup.height, style.LIGHT_COLOR)
end

-- Without a function, a choice is gray.
local function draw_menu_row(choice, x, y, width)
  local label, action, note = choice[1], choice[2], choice[3] or ""

  if label == nil then
    fillrect(x + MENU_MARGIN, y + ROW_HEIGHT // 2, width - 2 * MENU_MARGIN, 1, style.BUTTON_COLOR)
    return false
  end

  if action and pointer.is_over(x, y, width, ROW_HEIGHT) then
    fillrect(x + 2, y, width - 4, ROW_HEIGHT, style.SELECTED_COLOR)
  end

  text(label, x + MENU_MARGIN, y + 2, action and style.TEXT_COLOR or style.LIGHT_COLOR)
  text(note, x + width - MENU_MARGIN - style.text_width(note), y + 2, style.LIGHT_COLOR)

  return pointer.clicked(x, y, width, ROW_HEIGHT)
end

local function menu_row_width(choice)
  local note_width = choice[3] and style.text_width(choice[3]) + 2 * style.CHAR_WIDTH or 0

  return style.text_width(choice[1] or "") + note_width + 2 * MENU_MARGIN
end

-- Returns the function of the clicked choice, and whether the menu stays open.
local function draw_menu(menu)
  local rows_top = menu.y + BORDER
  local bar_left = menu.x + menu.width - sliders.SCROLL_BAR_WIDTH - 1
  local row_width = #menu.choices > menu.rows and menu.width - sliders.SCROLL_BAR_WIDTH or menu.width
  local first_row = menu.first_row - pointer.wheel
  local clicked_action = nil

  popups.draw_panel(menu)
  menu.first_row = sliders.scroll_bar(first_row, menu.rows, #menu.choices, bar_left, rows_top, menu.rows * ROW_HEIGHT)

  for i = 1, menu.rows do
    local choice = menu.choices[menu.first_row + i]

    if draw_menu_row(choice, menu.x, rows_top + (i - 1) * ROW_HEIGHT, row_width) then
      clicked_action = choice[2]
    end
  end

  -- The press that opened the menu does not close it.
  local is_press_outside = pointer.is_any_press() and not pointer.is_over(menu.x, menu.y, menu.width, menu.height)
  local stays_open = menu.is_new or not is_press_outside

  return clicked_action, stays_open
end

-- A choice has a label, a function that runs when it is clicked, and a note at the right, like its key.
-- An empty choice is a line between two groups.
function popups.menu(choices, x, y, smallest_width)
  local rows = math.min(#choices, MOST_ROWS)
  local width = smallest_width or SMALLEST_WIDTH
  local height = rows * ROW_HEIGHT + 2 * BORDER
  local bar_width = #choices > rows and sliders.SCROLL_BAR_WIDTH or 0

  for _, choice in choices do
    width = math.max(width, menu_row_width(choice) + bar_width)
  end

  local menu = {
    draw = draw_menu,
    choices = choices,
    rows = rows,
    first_row = 0,
    x = math.max(0, math.min(x, style.SCREEN_WIDTH - width)),
    y = math.max(0, math.min(y, style.SCREEN_HEIGHT - height)),
    width = width,
    height = height,
    is_new = true,
  }

  popups.open(menu)

  return menu
end

-- Returns the same as draw_menu.
local function draw_message_box(box)
  local step = BOX_BUTTON_WIDTH + style.GAP
  local buttons_left = box.x + (box.width - #box.choices * step + style.GAP) // 2
  local buttons_top = box.y + box.height - BOX_MARGIN - style.FIELD_HEIGHT

  popups.draw_panel(box)
  labels.label(box.message, box.x, box.y + BOX_MARGIN, box.width, style.CHAR_HEIGHT)

  for i, choice in box.choices do
    local x = buttons_left + (i - 1) * step
    local is_clicked = buttons.button(choice[1], x, buttons_top, BOX_BUTTON_WIDTH, style.FIELD_HEIGHT)

    if is_clicked or not box.is_new and keyp(choice[1]:sub(1, 1):lower()) then
      return choice[2], false
    end
  end

  return nil, true
end

-- The choices are like in a menu, and their first letters work as keys. Without choices there is an OK button.
function popups.message_box(message, choices)
  choices = choices or { { "OK", function() end } }

  local buttons_width = #choices * (BOX_BUTTON_WIDTH + style.GAP)
  local width = math.max(style.text_width(message), buttons_width) + 2 * BOX_MARGIN
  local height = style.CHAR_HEIGHT + style.FIELD_HEIGHT + 3 * BOX_MARGIN

  popups.open({
    draw = draw_message_box,
    is_new = true,
    message = message,
    choices = choices,
    x = (style.SCREEN_WIDTH - width) // 2,
    y = (style.SCREEN_HEIGHT - height) // 2,
    width = width,
    height = height,
  })
end

local function draw_arrow(x, y)
  for i = 0, ARROW_SIZE // 2 do
    fillrect(x + i, y + i, ARROW_SIZE - 2 * i, 1, style.TEXT_COLOR)
  end
end

local function open_dropdown(name, choices, x, y, width)
  local menu_choices = {}

  for _, choice in choices do
    table.insert(menu_choices, { tostring(choice), function()
      clicked_dropdown, dropdown_choice = name, choice
    end })
  end

  popups.menu(menu_choices, x, y, width)
end

-- Shows the selected choice, and all of them when it is clicked.
function popups.dropdown(choices, selected, x, y, width)
  local name = x .. ":" .. y
  local height = style.FIELD_HEIGHT
  local text_width = width - 2 * ARROW_SIZE

  if buttons.button("", x, y, width, height) and #choices > 0 then
    open_dropdown(name, choices, x, y + height, width)
  end

  if clicked_dropdown == name then
    selected = dropdown_choice
    clicked_dropdown = nil
  end

  clip(x, y, text_width, height)
  text(tostring(selected or ""), x + style.CHAR_WIDTH, y + (height - style.CHAR_HEIGHT) // 2, style.TEXT_COLOR)
  clip()

  draw_arrow(x + text_width, y + (height - ARROW_SIZE // 2) // 2)

  return selected
end

return popups
