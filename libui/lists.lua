local style = include("libui/style.lua")
local pointer = include("libui/pointer.lua")
local sliders = include("libui/sliders.lua")

local ROW_HEIGHT = 13
local WHEEL_ROWS = 3

local lists = {}
local first_rows = {}
local shown_selections = {}

-- draw_item(number, x, y) can draw something else than the text of an item.
function lists.list(items, selected, x, y, width, rows, draw_item)
  local name = x .. ":" .. y
  local height = rows * ROW_HEIGHT
  local first_row = first_rows[name] or 0
  local row_width = #items > rows and width - sliders.SCROLL_BAR_WIDTH or width

  if pointer.is_over(x, y, width, height) then
    first_row -= pointer.wheel * WHEEL_ROWS
  end

  -- A new selection from outside of the list is scrolled into view.
  if selected and selected ~= shown_selections[name] then
    first_row = math.clamp(first_row, selected - rows, selected - 1)
  end

  fillrect(x, y, width, height, style.PANEL_COLOR)
  first_row = sliders.scroll_bar(first_row, rows, #items, x + row_width, y, height)
  first_rows[name] = first_row
  clip(x, y, row_width, height)

  for i = first_row + 1, math.min(first_row + rows, #items) do
    local top = y + (i - first_row - 1) * ROW_HEIGHT

    if pointer.pressed(x, top, row_width, ROW_HEIGHT) then
      selected = i
    end

    if i == selected then
      fillrect(x, top, row_width, ROW_HEIGHT, style.SELECTED_COLOR)
    end

    if draw_item then
      draw_item(i, x, top)
    else
      text(items[i], x + style.CHAR_WIDTH, top + 1, style.TEXT_COLOR)
    end
  end

  clip()
  shown_selections[name] = selected

  return selected
end

return lists
