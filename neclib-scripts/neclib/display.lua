local M = {}
M.__index = M

function M:resize(width, height, pixel_width, pixel_height)
    if width <= 0 or height <= 0 or pixel_width <= 0 or pixel_height <= 0 then
        error("canvas and window dimensions must be positive", 2)
    end
    self.width, self.height = width, height
    self.resx, self.resy = pixel_width, pixel_height
    self.hScale, self.vScale = pixel_width / width, pixel_height / height
    self.resScale = pixel_width / pixel_height
    self.scale = math.min(self.hScale, self.vScale)
    self.dx = (pixel_width - width * self.scale) * 0.5
    self.dy = (pixel_height - height * self.scale) * 0.5
end

function M:canvasToWindow(x, y)
    return x * self.scale + self.dx, y * self.scale + self.dy
end

function M:windowToCanvas(x, y)
    return (x - self.dx) / self.scale, (y - self.dy) / self.scale
end

function M:getFullRect()
    local left, bottom = self:windowToCanvas(0, 0)
    local right, top = self:windowToCanvas(self.resx, self.resy)
    return left, right, bottom, top, right - left, top - bottom
end

function M.new(width, height, pixel_width, pixel_height)
    local canvas = setmetatable({}, M)
    canvas:resize(width, height, pixel_width, pixel_height)
    return canvas
end

return M
