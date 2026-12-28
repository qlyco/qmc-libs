# qmc-libs

Libraries for programs made with [qmc](https://github.com/qlyco/qmc). To use one, add it to `needs` in the `manifest.json` of your program:

```json
{ "needs": ["qlycoworks.com/qmc-libs/libundo"] }
```

In qmc, `pkg install qlycoworks.com/qmc-libs/libundo` gets it, and `include("libundo")` loads it.

| Library | |
|---|---|
| `libui` | Buttons, lists, menus and more. The functions are below |
| `libuiplus` | Extra components for `libui`, like a save dialog, a menu bar and a zoomed view. The functions are below too |
| `libspr2d` | `drawrotated`, `drawscaled` and `drawskewed` are short versions of `drawspr`, around the center of the sprite |
| `libspr3d` | The same in 3D, as billboards. `projectrotated`, `projectscaled` and `projectskewed` are not billboards |
| `libmesh` | `drawrotated`, `drawscaled` and `drawskewed` are short versions of `drawmesh` |
| `libundo` | Remembers changes, to go back and forward |
| `libfairrandom` | `number()` returns a random number, chosen by a fair dice roll |
| `libaabb` | Collisions of boxes, in 2D and 3D. The functions are below |

## libui

Load it with `local ui = include("libui")` and call these in `_draw`.

| Function | |
|---|---|
| `ui.start()` | Call this first in every frame |
| `ui.finish()` | Call this last in every frame. It draws the toast, menus and message boxes |
| `ui.button(label, x, y, width, height)` | Returns true when clicked |
| `ui.icon_button(sprites, number, x, y, width, height)` | The same with a sprite. Both have a last argument for options, like `{ is_selected = true, color = 17, hint = "Save" }` |
| `ui.checkbox(label, is_checked, x, y)` | Returns true or false |
| `ui.choice(choices, selected, x, y, width, height)` | A row of buttons. Returns the selected one |
| `ui.dropdown(choices, selected, x, y, width)` | The same as a list that opens |
| `ui.slider(name, x, y, width, value, low, high, is_disabled)` | Returns the new value |
| `ui.stepper(label, value, low, high, x, y, width)` | Changes the value by 1 with buttons or the wheel. Returns the new value |
| `ui.list(items, selected, x, y, width, rows, draw_item)` | A list that scrolls. Returns the number of the selected item, or nil. `draw_item(number, x, y)` can draw more than the text |
| `ui.scroll_bar(first_row, visible_rows, all_rows, x, y, height)` | Returns the new first row. It is only drawn when not all rows fit |
| `ui.wide_scroll_bar(first_column, visible_columns, all_columns, x, y, width)` | The same from left to right |
| `ui.menu(choices, x, y)` | Open a menu. The choices are like `{ "Copy", copy_file, "Ctrl C" }`, with a function to run and a note. `{}` is a line, and a choice without a function is gray |
| `ui.message_box(message, choices)` | Ask something in the center of the screen. The choices are like in a menu. Without them there is an OK button |
| `ui.text_box(label, value, on_enter)` | Ask for a text, then call `on_enter(new_value)`. Cancel or Esc does not call it |
| `ui.is_popup_open()` | Is a menu or a message box open? Then your app should ignore its own keys |
| `ui.input(name, string, x, y, width)` | A text field. Returns the new text |
| `ui.focus(name)` | Start typing in that text field |
| `ui.is_typing()` | Is a text field in use? Then your app should ignore its own keys |
| `ui.progress(value, x, y, width, height)` | A progress bar, from 0 to 1 |
| `ui.bar(left_string, right_string, y)` | A bar over the whole width, with text on both sides |
| `ui.status(left_string, right_string)` | The same at the bottom of the screen. It shows the hint of the button under the mouse |
| `ui.toast(string)` | Show a message for a moment |
| `ui.label(string, x, y, width, height, color, scale)` | Centered text in an area |
| `ui.is_over(x, y, width, height)` | Is the mouse over this area? |
| `ui.clicked(x, y, width, height)` | Was the left button pressed and released in this area? |
| `ui.pressed(x, y, width, height, button)` | Was a button pressed in this area in this frame? 1 is the left button, 2 the right one |
| `ui.held(x, y, width, height)` | Returns the mouse's x and y while the left button is held down in this area, or nil |
| `ui.is_mouse_down()` | Is the left button held down? |

## libuiplus

Load it with `local uiplus = include("libuiplus")`. It needs `ui.start()` and `ui.finish()` of `libui`.

| Function | |
|---|---|
| `uiplus.save(path, ending, store_file, on_saved)` | Calls `store_file(path)`, or opens the `save_box` when there is no path yet or it has another ending |
| `uiplus.save_box(path, ending, store_file, on_saved)` | Ask for a file name, then call `store_file(new_path)`. The path and the ending, like `.wav`, can be nil |
| `uiplus.leave_box(save)` | Ask to save the changes, then exit. It calls `save(on_saved)` for "Yes" |
| `uiplus.menu_button(choices, x, y)` | A button that opens a menu. The notes also work as keys, like `"Ctrl Z"`, `"G"` or `"Esc"` |
| `uiplus.menu_bar(menus)` | A bar at the top with menus, like `{ { "File", choices }, { "Edit", choices } }` |
| `uiplus.title_bar(path, is_changed, choices)` | A bar at the top with a menu button and the name of the file |
| `uiplus.size_box(label, width, height, largest, on_enter)` | Ask for a size like `16x24`, then call `on_enter(width, height)` |
| `uiplus.read_size(string)` | Returns the width and height of `"16x24"` or `"16"` |

`uiplus.view` shows a part of something bigger, like a picture. The wheel zooms and the middle button moves it.

| Function | |
|---|---|
| `view.new(x, y, width, height)` | Returns a view for this area of the screen |
| `view.use(area, width, height, is_hand)` | Call this in every frame with the size of the picture. With `is_hand`, the left button moves it too |
| `view.start_drawing(area)`, `view.finish_drawing()` | Between them, everything is drawn at positions in the picture |
| `view.position(area, x, y)` | Returns the position in the picture for a position on the screen |
| `view.scroll(area, step_x, step_y, width, height)` | Moves the view |
| `view.fit(area, width, height)` | Zooms to show the whole picture |
| `view.draw_grid(area, width, height, step_x, step_y, color)` | Draws grid lines |
| `view.zoom_buttons(area, x, y)` | Shows the zoom with two buttons |

## libaabb

Load it with `local aabb = include("libaabb")`. A box is like `{ x = 10, y = 20, width = 16, height = 16 }`, and in 3D it also has `z` and `depth`.

| Function | |
|---|---|
| `aabb.overlaps(first, second)` | Do two boxes overlap? |
| `aabb.contains(box, x, y, z)` | Is a point inside of the box? |
| `aabb.move(box, walls, step_x, step_y, step_z)` | Moves the box until it touches one of the walls, a list of boxes. Returns true or false for each axis that was blocked |
| `aabb.from_mesh(mesh)` | Returns the box around a mesh |

After a change, run `pkg pack` on the package and then on this folder. qmc downloads the files from GitHub Pages.
