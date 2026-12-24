local ui = include("libui")

local sizes = {}

-- Reads "16x24", or "16" for a square.
function sizes.read_size(size_text)
  local width, height = size_text:match("^%s*(%d+)%s*x%s*(%d+)%s*$")

  width = tonumber(width or size_text)
  height = tonumber(height or width)

  return width, height
end

-- Calls on_enter with the new width and height.
function sizes.size_box(label, width, height, largest, on_enter)
  local size_text = width .. "x" .. height

  ui.text_box(label .. " (now " .. size_text .. ")", size_text, function(new_text)
    local new_width, new_height = sizes.read_size(new_text)

    if new_width == nil or new_width % 1 ~= 0 then
      ui.toast("Type a size like " .. size_text)
    elseif math.min(new_width, new_height) < 1 or math.max(new_width, new_height) > largest then
      ui.toast("Must be 1x1 to " .. largest .. "x" .. largest)
    else
      on_enter(new_width, new_height)
    end
  end)
end

return sizes
