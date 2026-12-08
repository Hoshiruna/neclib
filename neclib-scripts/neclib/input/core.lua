--------------------------------------------------------------------------------
--- SPDX-License-Identifier: MIT
--- description: 核心输入系统
--- version: 0.3.0
--- author: 璀境石
--- detail: 提供基本且统一的用户输入，将用户输入抽象为“动作”
--------------------------------------------------------------------------------

local keyboard = require("neclib.input.adapter.keyboard")
local mouse = lstg.Input.Mouse
local controller = require("neclib.input.adapter.controller")
local config = require("neclib.input.config")

---@class neclib.input.core
local M = {}

-- Pointer coordinates use canvas pixels until the caller installs a transform.
local pointer_transform = function(x, y)
    return x, y
end

---@param transform fun(x:number, y:number):number, number
function M.setPointerTransform(transform)
    pointer_transform = transform
end

--------------------------------------------------------------------------------
--- 状态集

---@class neclib.input.core.Vector2
local _ = {
    x = 0.0,
    y = 0.0,
}

---@type table<string, boolean>
local last_boolean_action_state = {}

---@type table<string, boolean>
local boolean_action_state = {}

---@type table<string, number>
local boolean_action_duration = {}

-- TODO: 这个可能用不上，应该去除
---@type table<string, number>
local last_scalar_action_state = {}

---@type table<string, number>
local scalar_action_state = {}

-- TODO: 这个可能用不上，应该去除
---@type table<string, neclib.input.core.Vector2>
local last_vector2_action_state = {}

---@type table<string, neclib.input.core.Vector2>
local vector2_action_state = {}

local function validate_state_type()
    for k, v in pairs(last_boolean_action_state) do
        assert(type(k) == "string" and type(v) == "boolean")
    end
    for k, v in pairs(boolean_action_state) do
        assert(type(k) == "string" and type(v) == "boolean")
    end
    for k, v in pairs(boolean_action_duration) do
        assert(type(k) == "string" and type(v) == "number")
    end

    for k, v in pairs(last_scalar_action_state) do
        assert(type(k) == "string" and type(v) == "number")
    end
    for k, v in pairs(scalar_action_state) do
        assert(type(k) == "string" and type(v) == "number")
    end

    for k, v in pairs(last_vector2_action_state) do
        assert(type(k) == "string" and type(v) == "table")
        assert(type(v.x) == "number" and type(v.y) == "number")
    end
    for k, v in pairs(vector2_action_state) do
        assert(type(k) == "string" and type(v) == "table")
        assert(type(v.x) == "number" and type(v.y) == "number")
    end
end

local function copy_state_to_last()
    for k, v in pairs(boolean_action_state) do
        last_boolean_action_state[k] = v
    end

    for k, v in pairs(scalar_action_state) do
        last_scalar_action_state[k] = v
    end

    for k, v in pairs(vector2_action_state) do
        last_vector2_action_state[k] = last_vector2_action_state[k] or {}
        last_vector2_action_state[k].x = v.x
        last_vector2_action_state[k].y = v.y
    end
end

local function clear_last_state()
    for k, _ in pairs(last_boolean_action_state) do
        last_boolean_action_state[k] = false
    end

    for k, _ in pairs(last_scalar_action_state) do
        last_scalar_action_state[k] = 0.0
    end

    for _, v in pairs(last_vector2_action_state) do
        v.x = 0.0
        v.y = 0.0
    end
end

local function clear_current_state()
    for k, _ in pairs(boolean_action_state) do
        boolean_action_state[k] = false
    end

    for k, _ in pairs(scalar_action_state) do
        scalar_action_state[k] = 0.0
    end

    for _, v in pairs(vector2_action_state) do
        v.x = 0.0
        v.y = 0.0
    end
end

function M.clear()
    validate_state_type()
    clear_last_state()
    clear_current_state()
    for k in pairs(boolean_action_duration) do
        boolean_action_duration[k] = 0
    end
end

--------------------------------------------------------------------------------
--- Notice:默认映射已移动至 config 里

-- TODO: 支持将多个布尔类型映射为标量

local vector2_normalize_list = {"move"} --需要归一化的向量

---@param devices table[]
---@param index number
---@return table?
local function get_device(devices, index)
    if index == 0 then
        index = 1
    end
    return devices[index]
end

--- 更新所有输入，每帧应当只调用一次。
function M.update()
    copy_state_to_last()
    clear_current_state()

    local current_config = config.get_current_config()
    if current_config.keyboard_map.enable then
        for k, v in pairs(current_config.keyboard_map.boolean) do
            for _, code in ipairs(v) do
                if code ~= lstg.Input.Key.unknown then
                    boolean_action_state[k] = boolean_action_state[k] or keyboard.isDown(code)
                end
            end
        end
        -- 修改：向量直接相加，最后归一化
        for k, v in pairs(current_config.keyboard_map.vector2) do
            local x, y = 0, 0
            if vector2_action_state[k] then
                x, y = vector2_action_state[k].x, vector2_action_state[k].y
            else
                vector2_action_state[k] = {x = 0.0, y = 0.0}
            end
            local component_scalar = v.component_scalar or 1
            for _, code in ipairs(v.x_positive) do
                if code ~= lstg.Input.Key.unknown then
                    if keyboard.isDown(code) then
                        x = x + component_scalar
                        break
                    end
                end
            end
            for _, code in ipairs(v.x_negative) do
                if code ~= lstg.Input.Key.unknown then
                    if keyboard.isDown(code) then
                        x = x - component_scalar
                        break
                    end
                end
            end
            for _, code in ipairs(v.y_positive) do
                if code ~= lstg.Input.Key.unknown then
                    if keyboard.isDown(code) then
                        y = y + component_scalar
                        break
                    end
                end
            end
            for _, code in ipairs(v.y_negative) do
                if code ~= lstg.Input.Key.unknown then
                    if keyboard.isDown(code) then
                        y = y - component_scalar
                        break
                    end
                end
            end
            vector2_action_state[k].x = x
            vector2_action_state[k].y = y
        end
    end

    if current_config.mouse_map.enable then
        for k, v in pairs(current_config.mouse_map.boolean) do
            for _, code in ipairs(v) do
                if code ~= -1 then
                    boolean_action_state[k] = boolean_action_state[k] or mouse.isDown(code)
                end
            end
        end
        for k, v in pairs(current_config.mouse_map.vector2) do
            local x, y = 0, 0
            if vector2_action_state[k] then
                x, y = vector2_action_state[k].x, vector2_action_state[k].y
            else
                vector2_action_state[k] = {x = 0.0, y = 0.0}
            end
            local mx, my = mouse.getCanvasPosition() -- 左下角为原点，y 轴向上
            mx, my = pointer_transform(mx, my)
            x = x + mx
            y = y + my
            vector2_action_state[k].x = x
            vector2_action_state[k].y = y
        end
    end

    if current_config.controller_map.enable then 
        local device = get_device(lstg.Input.Gamepad.getAll(), current_config.controller_map.device_index)
        if device then
            local state = controller.mapGamepadKeys(device)
            for k, v in pairs(current_config.controller_map.boolean) do
                for _, code in ipairs(v) do
                    if code ~= controller.GamepadKey.Null then
                        boolean_action_state[k] = boolean_action_state[k] or controller.getKeyState(state, code)
                    end
                end
            end

            -- TODO: 支持标量类型

            for k, v in pairs(current_config.controller_map.vector2) do
                local x, y = 0, 0
                if vector2_action_state[k] then
                    x, y = vector2_action_state[k].x, vector2_action_state[k].y
                else
                    vector2_action_state[k] = {x = 0.0, y = 0.0}
                end
                for _, component in ipairs(v) do
                    if component == 1 then
                        local stick_x, stick_y = controller.getStick(
                            device,
                            lstg.Input.GamepadAxis.left_x,
                            lstg.Input.GamepadAxis.left_y
                        )
                        x = x + stick_x
                        y = y - stick_y
                    elseif component == 2 then
                        local stick_x, stick_y = controller.getStick(
                            device,
                            lstg.Input.GamepadAxis.right_x,
                            lstg.Input.GamepadAxis.right_y
                        )
                        x = x + stick_x
                        y = y - stick_y
                    end
                end
                vector2_action_state[k].x = x
                vector2_action_state[k].y = y
            end
        end
    end

    if current_config.hid_map.enable then
        local device = get_device(lstg.Input.Joystick.getAll(), current_config.hid_map.device_index)
        if device then
            local state = controller.mapJoystickKeys(device)
            for k, v in pairs(current_config.hid_map.boolean) do
                for _, code in ipairs(v) do
                    if code ~= controller.JoystickKey.Null then
                        boolean_action_state[k] = boolean_action_state[k] or controller.getKeyState(state, code)
                    end
                end
            end
            -- TODO: 支持标量类型
            -- TODO: 支持二维向量类型
        end
    end

    -- 向量归一化
    for _, k in ipairs(vector2_normalize_list) do
        if vector2_action_state[k] then
            local x, y = vector2_action_state[k].x, vector2_action_state[k].y
            local r = math.sqrt(x * x + y * y)
            if r > 1 then
                vector2_action_state[k].x = x / r
                vector2_action_state[k].y = y / r
            end
        end
    end

    for k, v in pairs(boolean_action_state) do
        if v then
            if not boolean_action_duration[k] then
                boolean_action_duration[k] = 0
            end
            boolean_action_duration[k] = boolean_action_duration[k] + 1
        else
            boolean_action_duration[k] = 0
        end
    end
end

--------------------------------------------------------------------------------
--- 获取动作值

--- 获取布尔动作值，只有 true 或者 false 两种状态  
---@param name string
---@return boolean
function M.getBooleanActionValue(name)
    return boolean_action_state[name]
end

--- 获取标量动作值，被映射到 0.0 到 1.0 的归一化实数  
---@param name string
---@return number
function M.getScalarActionValue(name)
    if scalar_action_state[name] then
        return scalar_action_state[name]
    else
        return 0.0
    end
end

--- 获取二维矢量动作值，模长为 0.0 到 1.0 的实数  
---@param name string
---@return number, number
function M.getVector2ActionValue(name)
    if vector2_action_state[name] then
        return vector2_action_state[name].x, vector2_action_state[name].y
    else
        return 0.0, 0.0
    end
end

--------------------------------------------------------------------------------
--- 追踪动作变化

--- 布尔动作是否在当前帧激活  
---@param name string
---@return boolean
function M.isBooleanActionActivate(name)
    return (not last_boolean_action_state[name]) and boolean_action_state[name]
end

--- 布尔动作是否在当前帧释放  
---@param name string
---@return boolean
function M.isBooleanActionDeactivate(name)
    return last_boolean_action_state[name] and (not boolean_action_state[name])
end

--- 模拟重复延迟
---@param name string
---@param delay number? 超过此时间开始重复，默认为 30
---@param interval number? 重复间隔，默认为 5
---@return boolean
function M.isBooleanActionRepeatedActivate(name, delay, interval)
    delay = delay or 30
    interval = interval or 5
    local duration = boolean_action_duration[name] or 0
    return duration == 1 or (duration >= delay and (duration - delay - 1) % interval == 0)
end

return M
