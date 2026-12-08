--------------------------------------------------------------------------------
--- LuaSTG 游戏对象类模板创建和注册
--- by 璀境石
--------------------------------------------------------------------------------

local M = {}

local all_class = {}
setmetatable(all_class, {
    __mode = "k", -- 将类存为表键，并设为弱引用
})

local function empty_callback()
end

local DEFAULT_MASK_INIT = 2
local DEFAULT_MASK_DEL = 4
local DEFAULT_MASK_FRAME = 8
local DEFAULT_MASK_RENDER = 16
local DEFAULT_MASK_COLLI = 32
local DEFAULT_MASK_KILL = 64

--- 这个游戏对象类是否存在默认回调函数  
---@generic T
---@param c T
local function isDefaultCallbackExist(c)
    ---@diagnostic disable-next-line: undefined-field
    if c.init == empty_callback or c.del == empty_callback or c.frame == empty_callback or c.render == lstg.DefaultRenderFunc or c.colli == empty_callback or c.kill == empty_callback then
        return true
    else
        return false
    end
end

--- 创建一个空白的默认的游戏对象类  
--- 等效于调用传统的 Class(object)  
---@generic T
---@return T
function M.create()
    local c = {
        empty_callback, -- init
        empty_callback, -- del
        empty_callback, -- frame
        lstg.DefaultRenderFunc, -- render
        empty_callback, -- colli
        empty_callback; -- kill
        is_class = true,
    }
    c.init = empty_callback
    c.del = empty_callback
    c.frame = empty_callback
    c.render = lstg.DefaultRenderFunc
    c.colli = empty_callback
    c.kill = empty_callback
    all_class[c] = true
    return c
end

--- 注册一个游戏对象类的回调函数  
---@generic T
---@param c T
function M.register(c)
    -- 校验类型
    assert(type(c) == "table", "bad argument #1 to 'RegisterGameObjectClass' (table expected)")
    assert(c.is_class, "bad argument #1 to 'RegisterGameObjectClass' (not a class)")
    local init_t = type(c.init)
    local del_t = type(c.del)
    local frame_t = type(c.frame)
    local render_t = type(c.render)
    local colli_t = type(c.colli)
    local kill_t = type(c.kill)
    assert(init_t == "function" or init_t == "nil", "bad argument #1 to 'RegisterGameObjectClass' (invalid init function)")
    assert(del_t == "function" or del_t == "nil", "bad argument #1 to 'RegisterGameObjectClass' (invalid del function)")
    assert(frame_t == "function" or frame_t == "nil", "bad argument #1 to 'RegisterGameObjectClass' (invalid frame function)")
    assert(render_t == "function" or render_t == "nil", "bad argument #1 to 'RegisterGameObjectClass' (invalid render function)")
    assert(colli_t == "function" or colli_t == "nil", "bad argument #1 to 'RegisterGameObjectClass' (invalid colli function)")
    assert(kill_t == "function" or kill_t == "nil", "bad argument #1 to 'RegisterGameObjectClass' (invalid kill function)")
    -- 注册回调函数
    c[1] = c.init
    c[2] = c.del
    c[3] = c.frame
    c[4] = c.render
    c[5] = c.colli
    c[6] = c.kill
    -- 性能优化，如果它没有重载函数，则不再调用这些回调函数
    if isDefaultCallbackExist(c) then
        c.default_function = 0
        if c.init == empty_callback then
            c.default_function = c.default_function + DEFAULT_MASK_INIT
        end
        if c.del == empty_callback then
            c.default_function = c.default_function + DEFAULT_MASK_DEL
        end
        if c.frame == empty_callback then
            c.default_function = c.default_function + DEFAULT_MASK_FRAME
        end
        if c.render == lstg.DefaultRenderFunc then
            c.default_function = c.default_function + DEFAULT_MASK_RENDER
        end
        if c.colli == empty_callback then
            c.default_function = c.default_function + DEFAULT_MASK_COLLI
        end
        if c.kill == empty_callback then
            c.default_function = c.default_function + DEFAULT_MASK_KILL
        end
    end
    -- 这是一个游戏对象类，保存引用以便后续统一重新注册
    if not all_class[c] then
        all_class[c] = true
    end
end

--- 注册所有游戏对象类的回调函数  
function M.registerAll()
    for k, _ in pairs(all_class) do
        M.register(k)
    end
end

return M
