-- Axis-aligned bounding boxes, in 2D or 3D.
-- A box has x, y, width and height, and in 3D also z and depth. x, y and z are its lowest values.
-- https://en.wikipedia.org/wiki/Minimum_bounding_box#Axis-aligned_minimum_bounding_box
-- https://developer.mozilla.org/en-US/docs/Games/Techniques/3D_collision_detection
local AXES = { "x", "y", "z" }
local SIZES = { x = "width", y = "height", z = "depth" }

-- Boxes that touch do not overlap, also when their positions are rounded.
local TOLERANCE = 0.001

local aabb = {}

local function overlaps_on(axis, first, second)
  local size = SIZES[axis]

  if first[axis] == nil or second[axis] == nil then
    return true
  end

  return first[axis] + first[size] > second[axis] + TOLERANCE and second[axis] + second[size] > first[axis] + TOLERANCE
end

function aabb.overlaps(first, second)
  return overlaps_on("x", first, second) and overlaps_on("y", first, second) and overlaps_on("z", first, second)
end

function aabb.contains(box, x, y, z)
  local is_inside = x >= box.x and y >= box.y and x < box.x + box.width and y < box.y + box.height

  return is_inside and (z == nil or z >= box.z and z < box.z + box.depth)
end

-- Returns the part of the step that is possible before the box touches the wall.
local function limit_step(axis, box, wall, step)
  local size = SIZES[axis]
  local space_ahead = wall[axis] - (box[axis] + box[size])
  local space_behind = wall[axis] + wall[size] - box[axis]

  for _, other_axis in AXES do
    if other_axis ~= axis and not overlaps_on(other_axis, box, wall) then
      return step
    end
  end

  if step > 0 and space_ahead > -TOLERANCE then
    return math.clamp(space_ahead, 0, step)
  elseif step < 0 and space_behind < TOLERANCE then
    return math.clamp(space_behind, step, 0)
  end

  return step
end

local function move_on(axis, box, walls, step)
  local possible_step = step

  for _, wall in walls do
    possible_step = limit_step(axis, box, wall, possible_step)
  end

  box[axis] += possible_step

  return possible_step ~= step
end

-- Moves a box until it touches a wall. It slides along the wall, because each axis moves by itself.
-- Returns for x, y and z if a wall was hit.
function aabb.move(box, walls, step_x, step_y, step_z)
  local hit_x = move_on("x", box, walls, step_x)
  local hit_y = move_on("y", box, walls, step_y)
  local hit_z = step_z ~= nil and move_on("z", box, walls, step_z)

  return hit_x, hit_y, hit_z
end

-- Returns the box around a mesh.
function aabb.from_mesh(mesh)
  local low = { math.huge, math.huge, math.huge }
  local high = { -math.huge, -math.huge, -math.huge }
  local triangle_size = #mesh.triangles // mesh.count

  for start = 1, #mesh.triangles, triangle_size do
    local vertices = { string.unpack("<fffffffff", mesh.triangles, start) }

    for i = 1, 9 do
      local axis = (i - 1) % 3 + 1

      low[axis] = math.min(low[axis], vertices[i])
      high[axis] = math.max(high[axis], vertices[i])
    end
  end

  return {
    x = low[1], y = low[2], z = low[3],
    width = high[1] - low[1], height = high[2] - low[2], depth = high[3] - low[3],
  }
end

return aabb
