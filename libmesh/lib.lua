-- Short versions of drawmesh.
local libmesh = {}

function libmesh.drawrotated(mesh, x, y, z, angle_x, angle_y, angle_z, scale_x, scale_y, scale_z)
  drawmesh(mesh, x, y, z, angle_x, angle_y, angle_z, scale_x, scale_y, scale_z)
end

function libmesh.drawscaled(mesh, x, y, z, scale_x, scale_y, scale_z)
  drawmesh(mesh, x, y, z, 0, 0, 0, scale_x, scale_y, scale_z)
end

function libmesh.drawskewed(mesh, x, y, z, skew_x, skew_y, skew_z, scale_x, scale_y, scale_z)
  drawmesh(mesh, x, y, z, 0, 0, 0, scale_x, scale_y, scale_z, skew_x, skew_y, skew_z)
end

return libmesh
