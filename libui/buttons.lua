local style = include("libui/style.lua")
local pointer = include("libui/pointer.lua")
local labels = include("libui/labels.lua")

local CHECKBOX_SIZE = 14
local STEP_BUTTON_WIDTH = 20
local SECONDS_UNTIL_REPEAT = 0.35
local SECONDS_PER_STEP = 0.05

local buttons = {}
local next_step = 0

-- What is in a button moves a bit while the button is held down.
local function press_offset(x, y, width, height)
  return pointer.is_clicking(x, y, width, height) and 1 or 0
end

function buttons.button(label, x, y, width, height, options)
  options = options or {}

  local is_clicked = pointer.clicked(x, y, width, height)
  local offset = press_offset(x, y, width, height)

  fillrect(x, y, width, height, options.color or style.BUTTON_COLOR)

  if options.is_selected then
    rect(x, y, width, height, style.TEXT_COLOR)
  elseif pointer.is_over(x, y, width, height) then
    rect(x, y, width, height, style.LIGHT_COLOR)
  end

  if pointer.is_over(x, y, width, height) then
    labels.hint = options.hint
  end

  labels.label(label, x + offset, y + offset, width, height, options.text_color, options.scale)

  return is_clicked
end

function buttons.icon_button(sprites, number, x, y, width, height, options)
  options = options or {}

  local is_clicked = pointer.clicked(x, y, width, height)
  local offset = press_offset(x, y, width, height)
  local left = x + (width - sprites.width) // 2
  local top = y + (height - sprites.height) // 2

  if options.is_selected then
    fillrect(x, y, width, height, style.SELECTED_COLOR)
    rect(x, y, width, height, style.TEXT_COLOR)
  elseif options.color then
    fillrect(x, y, width, height, options.color)
  end

  if pointer.is_over(x, y, width, height) then
    rect(x, y, width, height, style.LIGHT_COLOR)
    labels.hint = options.hint
  end

  drawspr(sprites, number, left + offset, top + offset)

  return is_clicked
end

local function draw_check_mark(x, y)
  for i = 0, 1 do
    line(x + 3, y + 6 + i, x + 5, y + 8 + i, style.GREEN_COLOR)
    line(x + 5, y + 8 + i, x + 10, y + 3 + i, style.GREEN_COLOR)
  end
end

function buttons.checkbox(label, is_checked, x, y)
  local width = CHECKBOX_SIZE + style.CHAR_WIDTH + style.text_width(label)
  local is_over = pointer.is_over(x, y, width, CHECKBOX_SIZE)

  if pointer.clicked(x, y, width, CHECKBOX_SIZE) then
    is_checked = not is_checked
  end

  fillrect(x, y, CHECKBOX_SIZE, CHECKBOX_SIZE, style.PANEL_COLOR)
  rect(x, y, CHECKBOX_SIZE, CHECKBOX_SIZE, is_over and style.TEXT_COLOR or style.LIGHT_COLOR)
  text(label, x + CHECKBOX_SIZE + style.CHAR_WIDTH, y + 1, style.TEXT_COLOR)

  if is_checked then
    draw_check_mark(x, y)
  end

  return is_checked
end

-- A row of buttons. The width is for all of them together.
function buttons.choice(choices, selected, x, y, width, height)
  local step = (width + style.GAP) // #choices

  for i, choice in choices do
    local options = { is_selected = choice == selected }

    if buttons.button(tostring(choice), x + (i - 1) * step, y, step - style.GAP, height, options) then
      selected = choice
    end
  end

  return selected
end

local function step_button(label, x, y)
  buttons.button(label, x, y, STEP_BUTTON_WIDTH, style.FIELD_HEIGHT)

  if pointer.pressed(x, y, STEP_BUTTON_WIDTH, style.FIELD_HEIGHT) then
    next_step = time() + SECONDS_UNTIL_REPEAT
    return true
  elseif not pointer.is_clicking(x, y, STEP_BUTTON_WIDTH, style.FIELD_HEIGHT) then
    return false
  elseif time() < next_step then
    return false
  end

  next_step = time() + SECONDS_PER_STEP

  return true
end

-- Changes the value by 1 with buttons or the wheel. The label is what it shows for the value.
function buttons.stepper(label, value, low, high, x, y, width)
  fillrect(x, y, width, style.FIELD_HEIGHT, style.PANEL_COLOR)
  labels.label(label, x, y, width, style.FIELD_HEIGHT)

  if step_button("-", x, y) then value -= 1 end
  if step_button("+", x + width - STEP_BUTTON_WIDTH, y) then value += 1 end

  if pointer.is_over(x, y, width, style.FIELD_HEIGHT) then
    value += pointer.wheel
  end

  return math.clamp(value, low, high)
end

return buttons
