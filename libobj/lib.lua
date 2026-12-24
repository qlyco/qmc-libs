-- Loads OBJ files, like the ones from Kenney or Blender.
local COLOR_COUNT = 32
local SHADES_PER_COLOR = 4
local NORMAL_LIGHT = 3

local obj = { LIGHT_LEVELS = 6 }

local function closest_color(red, green, blue)
  local best_number, best_difference = 0, math.huge

  for number = 0, COLOR_COUNT - 1 do
    local r, g, b = palette(number)
    local difference = (r - red) ^ 2 + (g - green) ^ 2 + (b - blue) ^ 2

    if difference < best_difference then
      best_number, best_difference = number, difference
    end
  end

  return best_number
end

-- A material is a list of colors, from dark to light.
-- Each group of 4 colors in the palette has the same color in 4 shades, so the light only changes the shade.
local function make_material(red, green, blue)
  local number = closest_color(red * 255, green * 255, blue * 255)
  local shade = number % SHADES_PER_COLOR
  local shades = {}

  for level = 0, obj.LIGHT_LEVELS do
    local lighter = math.round((level - NORMAL_LIGHT) / 2)
    shades[level] = number - shade + math.clamp(shade + lighter, 0, SHADES_PER_COLOR - 1)
  end

  return shades
end

local function load_materials(file_path)
  local materials = {}
  local name = ""
  local content = fetch(file_path)

  if content == nil then
    return materials
  end

  for _, line in content:split("\n") do
    local words = line:gsub("%s+", " "):split(" ")

    if words[1] == "newmtl" then
      name = words[2]
    elseif words[1] == "Kd" then
      materials[name] = make_material(tonumber(words[2]), tonumber(words[3]), tonumber(words[4]))
    end
  end

  return materials
end

local function add_face(words, material, vertices, triangles)
  local face = {}

  for i = 2, #words do
    local number = tonumber(words[i]:match("^%-?%d+"))

    if number then
      -- A negative index counts from the last vertex.
      table.insert(face, vertices[number > 0 and number or #vertices + 1 + number])
    end
  end

  for i = 3, #face do
    table.insert(triangles, { a = face[1], b = face[i - 1], c = face[i], material = material })
  end
end

function obj.load(path)
  local vertices, triangles = {}, {}
  local folder = path:match("^(.*/)") or ""
  local materials = {}
  local material = make_material(0.64, 0.66, 0.7)
  local plain_material = material

  local content, err = fetch(path)

  if content == nil then
    error(path .. ": " .. err, 2)
  end

  for _, line in content:split("\n") do
    local words = line:gsub("%s+", " "):split(" ")
    local kind = words[1]

    if kind == "v" then
      table.insert(vertices, { x = tonumber(words[2]), y = tonumber(words[3]), z = tonumber(words[4]) })
    elseif kind == "f" then
      add_face(words, material, vertices, triangles)
    elseif kind == "mtllib" then
      materials = load_materials(folder .. words[2])
    elseif kind == "usemtl" then
      material = materials[words[2]] or plain_material
    end
  end

  return vertices, triangles
end

return obj
