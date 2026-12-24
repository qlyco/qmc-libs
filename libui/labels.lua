local style = include("libui/style.lua")

local MARGIN = 4
local TOAST_TOP = 192
local TOAST_HEIGHT = 28
local TOAST_SECONDS = 2.5

local labels = { hint = nil }
local toast = ""
local toast_end = 0

function labels.label(label, x, y, width, height, label_color, scale)
  scale = scale or 1

  local left = x + (width - style.text_width(label) * scale) // 2
  local top = y + (height - style.CHAR_HEIGHT * scale) // 2

  text(label, left, top, label_color or style.TEXT_COLOR, scale)
end

function labels.bar(left_text, right_text, y)
  local right_text_left = style.SCREEN_WIDTH - MARGIN - style.text_width(right_text)

  fillrect(0, y, style.SCREEN_WIDTH, style.CHAR_HEIGHT, style.BAR_COLOR)
  text(left_text, MARGIN, y, style.TEXT_COLOR)
  text(right_text, right_text_left, y, style.LIGHT_COLOR)
end

-- The hint of the button under the mouse replaces the left text.
function labels.status(left_text, right_text)
  labels.bar(labels.hint or left_text, right_text or "", style.SCREEN_HEIGHT - style.CHAR_HEIGHT)
end

function labels.toast(message)
  toast = message
  toast_end = time() + TOAST_SECONDS
end

function labels.draw_toast()
  if time() > toast_end then
    return
  end

  local width = style.text_width(toast) + 3 * style.CHAR_WIDTH
  local x = (style.SCREEN_WIDTH - width) // 2

  fillrect(x, TOAST_TOP, width, TOAST_HEIGHT, style.PANEL_COLOR)
  rect(x, TOAST_TOP, width, TOAST_HEIGHT, style.LIGHT_COLOR)
  labels.label(toast, x, TOAST_TOP, width, TOAST_HEIGHT)
end

-- The value is from 0 to 1.
function labels.progress(value, x, y, width, height)
  fillrect(x, y, width, height, style.BUTTON_COLOR)
  fillrect(x, y, math.clamp(value, 0, 1) * width, height, style.GREEN_COLOR)
end

return labels
