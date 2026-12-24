-- Extra components for libui.
local saving = include("libuiplus/saving.lua")
local menus = include("libuiplus/menus.lua")
local sizes = include("libuiplus/sizes.lua")
local view = include("libuiplus/view.lua")

return {
  save = saving.save,
  save_box = saving.save_box,
  leave_box = saving.leave_box,

  menu_button = menus.menu_button,
  menu_bar = menus.menu_bar,
  title_bar = menus.title_bar,

  size_box = sizes.size_box,
  read_size = sizes.read_size,

  view = view,
}
