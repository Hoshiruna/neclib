local M = {}
M.__index = M

function M:reset()
    self.eye, self.at, self.up = { 0, 0, -1 }, { 0, 0, 0 }, { 0, 1, 0 }
    self.fovy, self.z = math.pi * 0.5, { 1, 2 }
    self.fog = { 0, 0, self.fog_color }
end

function M:set(key, a, b, c)
    if key == "fog" then
        if c then c.a = 255 end
        self.fog = { tonumber(a or 0), tonumber(b or 0), c }
    elseif key == "eye" or key == "at" or key == "up" then
        self[key] = { tonumber(a or 0), tonumber(b or 0), tonumber(c or 0) }
    elseif key == "fovy" then
        self.fovy = tonumber(a or 0)
    elseif key == "z" then
        self.z = { tonumber(a or 0), tonumber(b or 0) }
    end
end

function M.new(fog_color)
    local camera = setmetatable({ fog_color = fog_color }, M)
    camera:reset()
    camera.z = { 0, 2 }
    return camera
end

return M
