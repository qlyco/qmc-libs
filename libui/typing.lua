local style = include("libui/style.lua")
local pointer = include("libui/pointer.lua")

local typing = {}
local typing_name = nil

-- A click somewhere else ends typing.
function typing.update()
  if pointer.is_any_press() then
    typing_name = nil
  end
end

-- Starts typing in an input without a click.
function typing.focus(name)
  typing_name = name
end

function typing.is_typing()
  return typing_name ~= nil
end

local function change_with_keys(value, longest)
  for character in readtext():gmatch(utf8.charpattern) do
    if utf8.len(value) < longest then
      value = value .. character
    end
  end

  if keyp("backspace", true) and value ~= "" then
    value = value:sub(1, utf8.offset(value, -1) - 1)
  end

  if keyp("enter") or keyp("escape") then
    typing_name = nil
  end

  return value
end

function typing.input(name, value, x, y, width)
  if pointer.pressed(x, y, width, style.FIELD_HEIGHT) then
    typing_name = name
  end

  local is_typing_here = typing_name == name

  if is_typing_here then
    value = change_with_keys(value, width // style.CHAR_WIDTH - 2)
  end

  local text_x = x + style.CHAR_WIDTH // 2
  local text_y = y + (style.FIELD_HEIGHT - style.CHAR_HEIGHT) // 2

  fillrect(x, y, width, style.FIELD_HEIGHT, style.PANEL_COLOR)
  rect(x, y, width, style.FIELD_HEIGHT, is_typing_here and style.TEXT_COLOR or style.LIGHT_COLOR)
  text(value, text_x, text_y, style.TEXT_COLOR)

  if is_typing_here then
    fillrect(text_x + style.text_width(value), text_y, 2, style.CHAR_HEIGHT, style.TEXT_COLOR)
  end

  return value
end

return typing
