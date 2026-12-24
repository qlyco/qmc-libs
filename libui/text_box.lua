local style = include("libui/style.lua")
local buttons = include("libui/buttons.lua")
local typing = include("libui/typing.lua")
local popups = include("libui/popups.lua")

local FIELD_NAME = "text box"
local MARGIN = 16
local BUTTON_WIDTH = 72
local SMALLEST_WIDTH = 280
local LARGEST_WIDTH = 312
local SPARE_CHARS = 12

local text_box = {}

local function draw(box)
  local left = box.x + MARGIN
  local ok_left = box.x + box.width - MARGIN - 2 * BUTTON_WIDTH - style.GAP
  local cancel_left = ok_left + BUTTON_WIDTH + style.GAP
  local buttons_top = box.y + box.height - MARGIN - style.FIELD_HEIGHT

  popups.draw_panel(box)
  text(box.label, left, box.y + MARGIN, style.TEXT_COLOR)

  typing.focus(FIELD_NAME)
  box.value = typing.input(FIELD_NAME, box.value, left, box.y + 2 * MARGIN + 2, box.width - 2 * MARGIN)
  typing.focus(nil)

  local is_done = buttons.button("OK", ok_left, buttons_top, BUTTON_WIDTH, style.FIELD_HEIGHT)
  local is_cancelled = buttons.button("Cancel", cancel_left, buttons_top, BUTTON_WIDTH, style.FIELD_HEIGHT)

  if is_done or keyp("enter") and not box.is_new then
    return function() box.on_enter(box.value) end
  end

  return nil, not is_cancelled
end

-- Asks for a text and calls on_enter with it.
function text_box.open(label, value, on_enter)
  local longest = math.max(style.text_width(label), style.text_width(value))
  local width = math.clamp(longest + SPARE_CHARS * style.CHAR_WIDTH, SMALLEST_WIDTH, LARGEST_WIDTH)
  local height = 5 * MARGIN + style.FIELD_HEIGHT

  popups.open({
    draw = draw,
    is_new = true,
    label = label,
    value = value,
    on_enter = on_enter,
    x = (style.SCREEN_WIDTH - width) // 2,
    y = (style.SCREEN_HEIGHT - height) // 2,
    width = width,
    height = height,
  })
end

return text_box
