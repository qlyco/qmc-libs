-- An area that shows a part of something bigger, like a picture or a map.
local ui = include("libui")

local ZOOMS = { 1, 2, 3, 4, 6, 8, 12, 16, 24, 32 }
local LEFT_BUTTON = 1
local MIDDLE_BUTTON = 4
local BUTTON_SIZE = 16
local LABEL_WIDTH = 26
local SMALLEST_GRID_STEP = 8

local views = {}

function views.new(x, y, width, height)
  return { x = x, y = y, width = width, height = height, scroll_x = 0, scroll_y = 0, zoom = 1 }
end

-- Something small is in the center.
local function limit_scroll(scroll, size, view_size)
  if size <= view_size then
    return (size - view_size) // 2
  end

  return math.clamp(scroll, 0, size - view_size)
end

function views.scroll(view, step_x, step_y, width, height)
  view.scroll_x = limit_scroll(view.scroll_x + step_x, width * view.zoom, view.width)
  view.scroll_y = limit_scroll(view.scroll_y + step_y, height * view.zoom, view.height)
end

-- Returns the position in the picture.
function views.position(view, x, y)
  return (x - view.x + view.scroll_x) // view.zoom, (y - view.y + view.scroll_y) // view.zoom
end

-- The point at x and y stays in its place.
local function change_zoom(view, direction, x, y)
  local index = table.find(ZOOMS, view.zoom) or 1
  local zoom = ZOOMS[math.clamp(index + direction, 1, #ZOOMS)]
  local scale = zoom / view.zoom

  view.scroll_x = (x - view.x + view.scroll_x) * scale // 1 - x + view.x
  view.scroll_y = (y - view.y + view.scroll_y) * scale // 1 - y + view.y
  view.zoom = zoom
end

-- The largest zoom where everything is visible.
function views.fit(view, width, height)
  view.zoom = 1

  for _, zoom in ZOOMS do
    if width * zoom <= view.width and height * zoom <= view.height then
      view.zoom = zoom
    end
  end
end

-- The wheel zooms and the middle button moves the view. With the hand, the left button moves it too.
function views.use(view, width, height, is_hand)
  local x, y, buttons, wheel = mouse()

  for _, button in { MIDDLE_BUTTON, is_hand and LEFT_BUTTON or nil } do
    if ui.pressed(view.x, view.y, view.width, view.height, button) then
      view.drag = { button = button, x = x + view.scroll_x, y = y + view.scroll_y }
    end
  end

  if view.drag and bit32.btest(buttons, view.drag.button) then
    view.scroll_x, view.scroll_y = view.drag.x - x, view.drag.y - y
  else
    view.drag = nil
  end

  if wheel ~= 0 and ui.is_over(view.x, view.y, view.width, view.height) then
    change_zoom(view, math.sign(wheel), x, y)
  end

  views.scroll(view, 0, 0, width, height)
end

-- Everything that is drawn until finish_drawing() uses positions in the picture.
function views.start_drawing(view)
  local scale = 1 / view.zoom

  clip(view.x, view.y, view.width, view.height)
  camera2d((view.scroll_x - view.x) * scale, (view.scroll_y - view.y) * scale, 0, scale, scale)
end

function views.finish_drawing()
  camera2d()
  clip()
end

-- The lines are always 1 pixel wide. The steps are in pixels of the picture.
function views.draw_grid(view, width, height, step_x, step_y, color)
  local left, top = view.x - view.scroll_x, view.y - view.scroll_y

  width, height = width * view.zoom, height * view.zoom
  step_x, step_y = step_x * view.zoom, step_y * view.zoom

  if math.min(step_x, step_y) < SMALLEST_GRID_STEP then
    return
  end

  clip(view.x, view.y, view.width, view.height)

  for x = left, left + width, step_x do
    fillrect(x, top, 1, height, color)
  end

  for y = top, top + height, step_y do
    fillrect(left, y, width, 1, color)
  end

  clip()
end

-- The zoom with a button on each side.
function views.zoom_buttons(view, x, y)
  local center_x, center_y = view.x + view.width // 2, view.y + view.height // 2

  if ui.button("-", x, y, BUTTON_SIZE, BUTTON_SIZE) then
    change_zoom(view, -1, center_x, center_y)
  end

  if ui.button("+", x + BUTTON_SIZE + LABEL_WIDTH, y, BUTTON_SIZE, BUTTON_SIZE) then
    change_zoom(view, 1, center_x, center_y)
  end

  ui.label(view.zoom .. "x", x + BUTTON_SIZE, y, LABEL_WIDTH, BUTTON_SIZE)
end

return views
