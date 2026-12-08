local pools = require("neclib.resources.pools")

local function new(base_pools)
    local M = {}
    local owners = {}

    --- Acquire a persistent owner. Loading and commits run in process(), before scene updates.
    function M.acquire(name, definitionModule)
        if not owners[name] then
            local existing = lstg.ResourceManager.getPool(name)
            owners[name] = {
                name = name,
                definition_module = definitionModule,
                pool = existing or lstg.ResourceManager.createPool(name),
                owns_pool = not existing,
                pending = true,
                ready = false,
            }
        end
        return owners[name]
    end

    function M.requestReload(name)
        if not owners[name] then
            return false, "unknown scene resource owner: " .. tostring(name)
        end
        owners[name].pending = true
        return true
    end

    local staging_supported = nil

    --- Staging pools only exist in engine builds that expose the reload transaction.
    local function supportsStaging(pool)
        if staging_supported == nil then
            staging_supported = type(pool.beginReload) == "function" and type(pool.commitReload) == "function"
            if not staging_supported then
                lstg.Log(3, "[scene-resources] engine has no staging reload API; loading scene resources in place")
            end
        end
        return staging_supported
    end

    local function activatePool(pool)
        local desired = { pool }
        for _, base_pool in ipairs(base_pools) do
            desired[#desired + 1] = base_pool
        end
        -- Setting the lookup order logs on every call, so skip the redundant ones.
        local current = lstg.ResourceManager.getLookupOrder()
        if #current == #desired then
            local matches = true
            for i = 1, #desired do
                if current[i]:getName() ~= desired[i]:getName() then
                    matches = false
                    break
                end
            end
            if matches then
                return
            end
        end
        lstg.ResourceManager.setLookupOrder(desired)
    end

    function M.activate(owner)
        activatePool(owner.pool)
    end

    local function discardCandidate(owner)
        local candidate = owner.candidate
        if candidate then
            if candidate.staged and candidate.pool:isValid() then
                pools.destroy(candidate.pool)
            end
            owner.candidate = nil
        end
    end

    --- A failure only survives when an intact previous generation is still in the pool.
    --- In-place loading destroys it up front, so those failures leave nothing to draw:
    --- raise instead of returning a not-ready owner forever, which pauses the stage
    --- silently in stage.Update and freezes the game.
    local function fail(owner, message)
        local recoverable = owner.ready and (owner.candidate == nil or owner.candidate.staged)
        discardCandidate(owner)
        owner.error = tostring(message)
        if not recoverable then
            owner.ready = false
            owner.data = nil
        end
        M.activate(owner)
        lstg.Log(4, "[scene-resources] " .. owner.name .. ": " .. owner.error)
        if not recoverable then
            error("[scene-resources] " .. owner.name .. ": " .. owner.error, 0)
        end
        return owner.ready, false
    end

    local function beginCandidate(owner)
        if supportsStaging(owner.pool) then
            return { pool = owner.pool:beginReload(), staged = true }
        end
        -- Without staging the active generation cannot be kept alive during the reload.
        owner.ready = false
        owner.data = nil
        owner.pool:clear()
        return { pool = owner.pool, staged = false }
    end

    local function load(owner)
        owner.candidate = beginCandidate(owner)
        activatePool(owner.candidate.pool)
        local definition = require(owner.definition_module)
        local data = definition.load(owner.candidate.pool)
        if type(data) ~= "table" or type(definition.prepareRender) ~= "function" then
            error("scene resource definition must return metadata and provide prepareRender")
        end
        owner.candidate.data = data
        owner.candidate.prepare_render = definition.prepareRender
    end

    local function commit(owner)
        if not owner.candidate.staged then
            -- Already loaded into the target pool; there is no transaction to publish.
            return true
        end
        return owner.candidate.pool:commitReload()
    end

    function M.process(owner)
        M.activate(owner)
        if owner.pending then
            owner.pending = false
            owner.error = nil
            discardCandidate(owner)
            local ok, message = pcall(load, owner)
            if not ok then
                return fail(owner, message)
            end
            M.activate(owner)
        end
        if owner.candidate and owner.candidate.prepared then
            -- Render preparation completed in the previous render pass; publish at the frame boundary.
            local ok, committed, message = pcall(commit, owner)
            if not ok then
                return fail(owner, committed)
            end
            if not committed then
                return fail(owner, message)
            end
            owner.data = owner.candidate.data
            owner.ready = true
            owner.error = nil
            owner.candidate = nil
            return true, true
        end
        return owner.ready, false
    end

    function M.prepareRender(owner)
        -- Keep drawing the active generation while its replacement is being prepared.
        if owner.candidate and not owner.candidate.prepared then
            activatePool(owner.candidate.pool)
            local ok, message = pcall(owner.candidate.prepare_render, owner.candidate.pool)
            if not ok then
                return fail(owner, message)
            end
            owner.candidate.prepared = true
        end
        M.activate(owner)
        return owner.ready
    end

    function M.release(name)
        local owner = owners[name]
        if not owner then return false end
        discardCandidate(owner)
        if owner.owns_pool then pools.destroy(owner.pool) end
        owners[name] = nil
        return true
    end

    return M

end

return { new = new }
