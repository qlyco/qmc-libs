-- Short versions of drawspr. x and y are the center of the sprite.
local libspr2d = {}

local function draw(sprites, number, x, y, angle, scale_x, scale_y, skew_x, skew_y)
  scale_x = scale_x or 1
  scale_y = scale_y or scale_x

  local left = x - sprites.width * math.abs(scale_x) / 2
  local top = y - sprites.height * math.abs(scale_y) / 2

  drawspr(sprites, number, left, top, angle, scale_x, scale_y, skew_x, skew_y)
end

function libspr2d.drawrotated(sprites, number, x, y, angle, scale_x, scale_y)
  draw(sprites, number, x, y, angle, scale_x, scale_y)
end

function libspr2d.drawscaled(sprites, number, x, y, scale_x, scale_y)
  draw(sprites, number, x, y, 0, scale_x, scale_y)
end

function libspr2d.drawskewed(sprites, number, x, y, skew_x, skew_y, scale_x, scale_y)
  draw(sprites, number, x, y, 0, scale_x, scale_y, skew_x, skew_y)
end

return libspr2d
