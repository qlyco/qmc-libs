local LEFT_BUTTON = 1
local ANY_BUTTON = 7

local pointer = { x = 0, y = 0, wheel = 0, is_blocked = false }
local buttons, old_buttons = 0, 0
local pressed_name = nil

local function is_new_press(button)
  return bit32.btest(buttons, button) and not bit32.btest(old_buttons, button)
end

local function is_released()
  return bit32.btest(old_buttons, LEFT_BUTTON) and not bit32.btest(buttons, LEFT_BUTTON)
end

function pointer.update()
  old_buttons = buttons
  pointer.x, pointer.y, buttons, pointer.wheel = mouse()

  if not pointer.is_down() and not is_released() then
    pressed_name = nil
  end
end

function pointer.is_down()
  return bit32.btest(buttons, LEFT_BUTTON)
end

function pointer.is_any_press()
  return is_new_press(ANY_BUTTON)
end

-- Nothing is under the mouse while a menu or a message box is open.
function pointer.is_over(x, y, width, height)
  local is_inside = pointer.x >= x and pointer.x < x + width and pointer.y >= y and pointer.y < y + height

  return is_inside and not pointer.is_blocked
end

function pointer.pressed(x, y, width, height, button)
  return pointer.is_over(x, y, width, height) and is_new_press(button or LEFT_BUTTON)
end

-- A click is a press and a release in the same place.
function pointer.clicked(x, y, width, height)
  local name = x .. ":" .. y

  if pointer.pressed(x, y, width, height) then
    pressed_name = name
  end

  return pressed_name == name and is_released() and pointer.is_over(x, y, width, height)
end

function pointer.is_clicking(x, y, width, height)
  return pressed_name == x .. ":" .. y and pointer.is_down() and pointer.is_over(x, y, width, height)
end

-- Goes on until the button is released, also outside of the area.
function pointer.is_dragging(name, x, y, width, height)
  if pointer.pressed(x, y, width, height) then
    pressed_name = name
  end

  return pressed_name == name and pointer.is_down()
end

function pointer.held(x, y, width, height)
  if pressed_name == nil and pointer.is_down() and pointer.is_over(x, y, width, height) then
    return pointer.x, pointer.y
  end

  return nil
end

return pointer
