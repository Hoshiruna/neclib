--- LuaSTG 数学工具，提取自 lib/Lmath.lua。
local M = {
    PI = math.pi,
    PIx2 = math.pi * 2,
    PI_2 = math.pi * 0.5,
    PI_4 = math.pi * 0.25,
    SQRT2 = math.sqrt(2),
    SQRT3 = math.sqrt(3),
    SQRT2_2 = math.sqrt(0.5),
    GOLD = 360 * (math.sqrt(5) - 1) / 2,
}

---@param x number
---@return number
function M.sign(x)
    if x > 0 then
        return 1
    elseif x < 0 then
        return -1
    else
        return 0
    end
end

---@param x number
---@param y number
---@return number
function M.hypot(x, y)
    return math.sqrt(x * x + y * y)
end

local factorial_cache = {}

---@param num number
---@return number
function M.factorial(num)
    if num < 0 then
        error("Can't get factorial of a minus number.")
    end
    if num < 2 then
        return 1
    end
    num = math.floor(num)
    if factorial_cache[num] then
        return factorial_cache[num]
    end
    local result = 1
    for i = 1, num do
        if factorial_cache[i] then
            result = factorial_cache[i]
        else
            result = result * i
            factorial_cache[i] = result
        end
    end
    return result
end

---@param ord number 选取数量，沿用 combinNum 的参数顺序。
---@param sum number 总数量。
---@return number
function M.combinations(ord, sum)
    if sum < 0 or ord < 0 then
        error("Can't get combinatorial of minus numbers.")
    end
    ord = math.floor(ord)
    sum = math.floor(sum)
    return M.factorial(sum) / (M.factorial(ord) * M.factorial(sum - ord))
end

return M
