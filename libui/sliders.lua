local style = include("libui/style.lua")
local pointer = include("libui/pointer.lua")

local SLIDER_HEIGHT = 12
local KNOB_WIDTH = 6
local SMALLEST_HANDLE = 8

local sliders = { SCROLL_BAR_WIDTH = 8 }

function sliders.slider(name, x, y, width, value, low, high, is_disabled)
  local range = width - KNOB_WIDTH

  if not is_disabled and pointer.is_dragging(name, x, y, width, SLIDER_HEIGHT) then
    local part = math.clamp((pointer.x - x - KNOB_WIDTH / 2) / range, 0, 1)
    value = math.round(low + part * (high - low))
  end

  local knob_x = x + (value - low) / (high - low) * range

  fillrect(x, y + SLIDER_HEIGHT // 2 - 1, width, 2, is_disabled and style.BUTTON_COLOR or style.LIGHT_COLOR)
  fillrect(knob_x, y, KNOB_WIDTH, SLIDER_HEIGHT, is_disabled and style.BUTTON_COLOR or style.TEXT_COLOR)

  return value
end

-- Returns the new first row. Without more rows than visible ones there is no bar.
function sliders.scroll_bar(first_row, visible_rows, all_rows, x, y, height)
  local last_row = all_rows - visible_rows

  if last_row <= 0 then
    return 0
  end

  local handle_height = math.max(height * visible_rows // all_rows, SMALLEST_HANDLE)
  local range = height - handle_height

  if pointer.is_dragging("scroll:" .. x .. ":" .. y, x, y, sliders.SCROLL_BAR_WIDTH, height) then
    first_row = math.round((pointer.y - y - handle_height / 2) / range * last_row)
  end

  first_row = math.clamp(first_row, 0, last_row)

  local handle_y = y + range * first_row // last_row
  local bar_width = sliders.SCROLL_BAR_WIDTH - 4

  fillrect(x + 2, y, bar_width, height, style.BUTTON_COLOR)
  fillrect(x + 2, handle_y, bar_width, handle_height, style.LIGHT_COLOR)

  return first_row
end

-- The same from left to right.
function sliders.wide_scroll_bar(first_column, visible_columns, all_columns, x, y, width)
  local last_column = all_columns - visible_columns

  if last_column <= 0 then
    return 0
  end

  local handle_width = math.max(width * visible_columns // all_columns, SMALLEST_HANDLE)
  local range = width - handle_width

  if pointer.is_dragging("scroll:" .. x .. ":" .. y, x, y, width, sliders.SCROLL_BAR_WIDTH) then
    first_column = math.round((pointer.x - x - handle_width / 2) / range * last_column)
  end

  first_column = math.clamp(first_column, 0, last_column)

  local handle_x = x + range * first_column // last_column
  local bar_height = sliders.SCROLL_BAR_WIDTH - 4

  fillrect(x, y + 2, width, bar_height, style.BUTTON_COLOR)
  fillrect(handle_x, y + 2, handle_width, bar_height, style.LIGHT_COLOR)

  return first_column
end

return sliders
