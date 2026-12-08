local M = {}

function M.getOrCreate(name)
    return lstg.ResourceManager.getPool(name) or lstg.ResourceManager.createPool(name)
end

function M.activate(pools)
    lstg.ResourceManager.setLookupOrder(pools)
end

function M.destroy(pool)
    local name = pool:getName()
    local current, order = lstg.ResourceManager.getLookupOrder(), {}
    for _, entry in ipairs(current) do
        if entry:getName() ~= name then order[#order + 1] = entry end
    end
    if #current ~= #order then M.activate(order) end
    lstg.ResourceManager.destroyPool(pool)
end

function M.newSet(names)
    local set, order, created = {}, {}, {}
    local ok, message = pcall(function()
        for _, name in ipairs(names) do
            local pool = lstg.ResourceManager.getPool(name)
            if not pool then
                pool = lstg.ResourceManager.createPool(name)
                created[#created + 1] = pool
            end
            set[name] = pool
            order[#order + 1] = pool
        end
    end)
    if not ok then
        for _, pool in ipairs(created) do M.destroy(pool) end
        error(message, 0)
    end
    function set.activate()
        M.activate(order)
    end
    return set
end

return M
