-- Buttons and other parts for apps. Call ui.start() first in every _draw(), and ui.finish() last.
local pointer = include("libui/pointer.lua")
local labels = include("libui/labels.lua")
local buttons = include("libui/buttons.lua")
local sliders = include("libui/sliders.lua")
local lists = include("libui/lists.lua")
local typing = include("libui/typing.lua")
local popups = include("libui/popups.lua")
local text_box = include("libui/text_box.lua")

local ui = {
  label = labels.label,
  bar = labels.bar,
  status = labels.status,
  toast = labels.toast,
  progress = labels.progress,

  button = buttons.button,
  icon_button = buttons.icon_button,
  checkbox = buttons.checkbox,
  choice = buttons.choice,
  stepper = buttons.stepper,

  slider = sliders.slider,
  scroll_bar = sliders.scroll_bar,
  wide_scroll_bar = sliders.wide_scroll_bar,
  list = lists.list,

  input = typing.input,
  focus = typing.focus,
  is_typing = typing.is_typing,

  menu = popups.menu,
  dropdown = popups.dropdown,
  message_box = popups.message_box,
  is_popup_open = popups.is_open,
  text_box = text_box.open,

  is_over = pointer.is_over,
  pressed = pointer.pressed,
  clicked = pointer.clicked,
  held = pointer.held,
  is_mouse_down = pointer.is_down,
}

function ui.start()
  labels.hint = nil
  pointer.update()
  typing.update()
end

function ui.finish()
  labels.draw_toast()
  popups.draw()
end

return ui
