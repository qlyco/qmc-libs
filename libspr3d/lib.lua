-- Sprites in 3D. The draw functions are billboards, the project functions are not.
local libspr3d = {}

function libspr3d.draw(sprites, number, x, y, z, angle, scale_x, scale_y, skew_x, skew_y)
  local screen_x, screen_y, size, distance = project3d(x, y, z)

  if screen_x == nil then
    return
  end

  local pixel = size / sprites.height

  scale_x = (scale_x or 1) * pixel
  scale_y = scale_y and scale_y * pixel or scale_x

  local left = screen_x - sprites.width * math.abs(scale_x) / 2
  local top = screen_y - sprites.height * math.abs(scale_y) / 2

  -- On the screen y goes down, in the world it goes up.
  depth(distance)
  drawspr(sprites, number, left, top, angle, scale_x, scale_y, -(skew_x or 0), -(skew_y or 0))
  depth()
end

function libspr3d.drawrotated(sprites, number, x, y, z, angle, scale_x, scale_y)
  libspr3d.draw(sprites, number, x, y, z, angle, scale_x, scale_y)
end

function libspr3d.drawscaled(sprites, number, x, y, z, scale_x, scale_y)
  libspr3d.draw(sprites, number, x, y, z, 0, scale_x, scale_y)
end

function libspr3d.drawskewed(sprites, number, x, y, z, skew_x, skew_y, scale_x, scale_y)
  libspr3d.draw(sprites, number, x, y, z, 0, scale_x, scale_y, skew_x, skew_y)
end

function libspr3d.projectrotated(sprites, number, x, y, z, angle_x, angle_y, angle_z, scale_x, scale_y)
  projectspr(sprites, number, x, y, z, angle_x, angle_y, angle_z, scale_x, scale_y)
end

function libspr3d.projectscaled(sprites, number, x, y, z, scale_x, scale_y)
  projectspr(sprites, number, x, y, z, 0, 0, 0, scale_x, scale_y)
end

function libspr3d.projectskewed(sprites, number, x, y, z, skew_x, skew_y, scale_x, scale_y)
  projectspr(sprites, number, x, y, z, 0, 0, 0, scale_x, scale_y, skew_x, skew_y)
end

return libspr3d
