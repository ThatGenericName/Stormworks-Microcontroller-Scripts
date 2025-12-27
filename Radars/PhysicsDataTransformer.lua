require("LifeBoatAPI")


function rotmat2d(x,y,cr,sr)
	return x*cr-y*sr, x*sr+y*cr
end

---@class PhysicsTransformer
---@field x number gps X position (east/west, east = positive)
---@field y number gps Y position (north/south, north = positive)
---@field z number gps Z position (altitude)
---@field rx number euler rotation X
---@field ry number euler rotation Y
---@field rz number euler rotation Z
---@field cx number cosine of the euler rotation x
---@field cy number cosine of the euler rotation y
---@field cz number cosine of the euler rotation z
---@field sx number sine of the euler rotation x
---@field sy number sine of the euler rotation y
---@field sz number sine of the euler rotation z
PhysicsTransformer = {

    ---comment
    ---@param cls PhysicsTransformer
    ---@param x number
    ---@param y number
    ---@param z number
    ---@param rx number
    ---@param ry number
    ---@param rz number
    ---@return PhysicsTransformer
    new = function(cls, x, y, z, rx, ry, rz)
        local newDat = {x=x or 0,y=y or 0,z=z or 0,rx=rx or 0,ry=ry or 0, rz=rz or 0}
        newDat = LifeBoatAPI.lb_copy(cls, newDat)
        newDat.cx = math.cos(rx)
        newDat.cy = math.cos(ry)
        newDat.cz = math.cos(rz)
        newDat.sx = math.sin(rx)
        newDat.sy = math.sin(ry)
        newDat.sz = math.sin(rz)
        return newDat
    end;

    --- Rotates around the X axis
    ---@param cls PhysicsTransformer
    ---@param x number
    ---@param y number
    ---@param z number
    ---@return number
    ---@return number
    ---@return number
    rotateXAxis = function(cls, x, y, z, mod)
        mod = mod or 1
        local sx, cx = mod * cls.sx, cls.cx
        local ny, nz = rotmat2d(y, z, cx, sx)

        return x, ny, nz
    end;

    --- Rotates around the y axis
    ---@param cls PhysicsTransformer
    ---@param x number
    ---@param y number
    ---@param z number
    ---@return number
    ---@return number
    ---@return number
    rotateYAxis = function(cls, x, y, z, mod)
        mod = mod or 1
        local sy, cy = mod * cls.sy, cls.cy
        local nz, nx = rotmat2d(z, x, cy, sy)
        return nx, y, nz
    end;

    --- Rotates around the Z axis
    ---@param cls PhysicsTransformer
    ---@param x number
    ---@param y number
    ---@param z number
    ---@return number
    ---@return number
    ---@return number
    rotateZAxis = function(cls, x, y, z, mod)
        mod = mod or 1
        local sz, cz = mod * cls.sz, cls.cz
        local nx, ny = rotmat2d(x, y, cz, sz)
        return nx, ny, z
    end;
}
