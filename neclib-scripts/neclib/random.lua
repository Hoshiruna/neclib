local M = {}

---@param seed number|nil
---@return lstg.Rand
function M.new(seed)
    local generator = lstg.Rand()
    if seed ~= nil then
        generator:Seed(seed)
    end
    return generator
end

return M
