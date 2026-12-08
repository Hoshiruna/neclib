-- SPDX-License-Identifier: MIT
-- 手柄和摇杆映射源自璀境石为《东方远空界》编写的输入适配器。

local M = {}

-- 保留 controller_map 和 hid_map 中已保存的按键编号。
local gamepad_key = {
    Null = 0,
    Up = 0x0001,
    Down = 0x0002,
    Left = 0x0004,
    Right = 0x0008,
    Start = 0x0010,
    Back = 0x0020,
    LeftThumb = 0x0040,
    RightThumb = 0x0080,
    LeftShoulder = 0x0100,
    RightShoulder = 0x0200,
    LeftTrigger = 0x0400,
    RightTrigger = 0x0800,
    A = 0x1000,
    B = 0x2000,
    X = 0x4000,
    Y = 0x8000,
    LeftThumbPositiveX = 0x10000,
    LeftThumbPositiveY = 0x20000,
    RightThumbPositiveX = 0x40000,
    RightThumbPositiveY = 0x80000,
    LeftThumbNegativeX = 0x100000,
    LeftThumbNegativeY = 0x200000,
    RightThumbNegativeX = 0x400000,
    RightThumbNegativeY = 0x800000,
}
M.GamepadKey = gamepad_key

local joystick_key = {
    Null = 0,
    Button1 = 1,
    Button2 = 2,
    Button3 = 3,
    Button4 = 4,
    Button5 = 5,
    Button6 = 6,
    Button7 = 7,
    Button8 = 8,
    Button9 = 9,
    Button10 = 10,
    Button11 = 11,
    Button12 = 12,
    Button13 = 13,
    Button14 = 14,
    Button15 = 15,
    Button16 = 16,
    Button17 = 17,
    Button18 = 18,
    Button19 = 19,
    Button20 = 20,
    Button21 = 21,
    Button22 = 22,
    Button23 = 23,
    Button24 = 24,
    Button25 = 25,
    Button26 = 26,
    Button27 = 27,
    Button28 = 28,
    Button29 = 29,
    Button30 = 30,
    Button31 = 31,
    Button32 = 32,
    PositiveAxisX = 65,
    PositiveAxisY = 66,
    PositiveAxisZ = 67,
    PositiveAxisRX = 68,
    PositiveAxisRY = 69,
    PositiveAxisRZ = 70,
    NegativeAxisX = 71,
    NegativeAxisY = 72,
    NegativeAxisZ = 73,
    NegativeAxisRX = 74,
    NegativeAxisRY = 75,
    NegativeAxisRZ = 76,
    PositiveAxisU = 77,
    PositiveAxisV = 78,
    NegativeAxisU = 79,
    NegativeAxisV = 80,
    Pov1Up = 129,
    Pov1Right = 130,
    Pov1Down = 131,
    Pov1Left = 132,
    Pov2Up = 133,
    Pov2Right = 134,
    Pov2Down = 135,
    Pov2Left = 136,
    Pov3Up = 137,
    Pov3Right = 138,
    Pov3Down = 139,
    Pov3Left = 140,
    Pov4Up = 141,
    Pov4Right = 142,
    Pov4Down = 143,
    Pov4Left = 144,
}
M.JoystickKey = joystick_key

local gamepad_buttons = {
    [gamepad_key.Up] = lstg.Input.GamepadButton.dpad_up,
    [gamepad_key.Down] = lstg.Input.GamepadButton.dpad_down,
    [gamepad_key.Left] = lstg.Input.GamepadButton.dpad_left,
    [gamepad_key.Right] = lstg.Input.GamepadButton.dpad_right,
    [gamepad_key.Start] = lstg.Input.GamepadButton.start,
    [gamepad_key.Back] = lstg.Input.GamepadButton.back,
    [gamepad_key.LeftThumb] = lstg.Input.GamepadButton.left_stick,
    [gamepad_key.RightThumb] = lstg.Input.GamepadButton.right_stick,
    [gamepad_key.LeftShoulder] = lstg.Input.GamepadButton.left_shoulder,
    [gamepad_key.RightShoulder] = lstg.Input.GamepadButton.right_shoulder,
    [gamepad_key.A] = lstg.Input.GamepadButton.south,
    [gamepad_key.B] = lstg.Input.GamepadButton.east,
    [gamepad_key.X] = lstg.Input.GamepadButton.west,
    [gamepad_key.Y] = lstg.Input.GamepadButton.north,
}

local function map_stick_axis(value, threshold)
    if value > 0 then
        return false, value >= threshold
    end
    return value <= -threshold, false
end

--- 读取手柄摇杆并应用径向死区。
---@param device lstg.Input.Gamepad?
---@param x_axis lstg.Input.GamepadAxis
---@param y_axis lstg.Input.GamepadAxis
---@param dead_zone number?
---@return number x
---@return number y
function M.getStick(device, x_axis, y_axis, dead_zone)
    dead_zone = math.max(0, math.min(dead_zone or 0.2, 0.99))
    if not device or not device:isConnected() then
        return 0, 0
    end

    local x = device:getAxis(x_axis)
    local y = device:getAxis(y_axis)
    local length = math.sqrt(x * x + y * y)
    if length <= dead_zone then
        return 0, 0
    end

    local remapped_length = math.min(1, (length - dead_zone) / (1 - dead_zone))
    local scale = remapped_length / length
    return x * scale, y * scale
end

--- 将 SDL 手柄的按钮、扳机和摇杆方向映射到绑定编号。
---@param device lstg.Input.Gamepad?
---@param threshold number?
---@return table<number, boolean>
function M.mapGamepadKeys(device, threshold)
    threshold = threshold or 0.5
    local state = {}
    if not device or not device:isConnected() then
        return state
    end

    for code, button in pairs(gamepad_buttons) do
        state[code] = device:isDown(button)
    end

    if device:getAxis(lstg.Input.GamepadAxis.left_trigger) >= threshold then
        state[gamepad_key.LeftTrigger] = true
    end
    if device:getAxis(lstg.Input.GamepadAxis.right_trigger) >= threshold then
        state[gamepad_key.RightTrigger] = true
    end

    -- 绑定用正值表示向上，SDL 的 Y 轴用负值表示向上。
    state[gamepad_key.LeftThumbNegativeX], state[gamepad_key.LeftThumbPositiveX] =
        map_stick_axis(device:getAxis(lstg.Input.GamepadAxis.left_x), threshold)
    state[gamepad_key.LeftThumbNegativeY], state[gamepad_key.LeftThumbPositiveY] =
        map_stick_axis(-device:getAxis(lstg.Input.GamepadAxis.left_y), threshold)
    state[gamepad_key.RightThumbNegativeX], state[gamepad_key.RightThumbPositiveX] =
        map_stick_axis(device:getAxis(lstg.Input.GamepadAxis.right_x), threshold)
    state[gamepad_key.RightThumbNegativeY], state[gamepad_key.RightThumbPositiveY] =
        map_stick_axis(-device:getAxis(lstg.Input.GamepadAxis.right_y), threshold)

    return state
end

--- 将未映射设备的按钮、轴和方向帽映射到绑定编号。
---@param device lstg.Input.Joystick?
---@param threshold number?
---@return table<number, boolean>
function M.mapJoystickKeys(device, threshold)
    threshold = threshold or 0.5
    local state = {}
    if not device or not device:isConnected() then
        return state
    end

    for button = joystick_key.Button1, math.min(device:getButtonCount(), joystick_key.Button32) do
        state[button] = device:isDown(button)
    end
    for axis, codes in ipairs({
        {joystick_key.NegativeAxisX, joystick_key.PositiveAxisX},
        {joystick_key.NegativeAxisY, joystick_key.PositiveAxisY},
        {joystick_key.NegativeAxisZ, joystick_key.PositiveAxisZ},
        {joystick_key.NegativeAxisRX, joystick_key.PositiveAxisRX},
        {joystick_key.NegativeAxisRY, joystick_key.PositiveAxisRY},
        {joystick_key.NegativeAxisRZ, joystick_key.PositiveAxisRZ},
        {joystick_key.NegativeAxisU, joystick_key.PositiveAxisU},
        {joystick_key.NegativeAxisV, joystick_key.PositiveAxisV},
    }) do
        if axis <= device:getAxisCount() then
            local value = device:getAxis(axis)
            state[codes[1]] = value <= -threshold
            state[codes[2]] = value >= threshold
        end
    end
    for hat = 1, math.min(device:getHatCount(), 4) do
        local value = device:getHat(hat)
        for direction, mask in ipairs({
            lstg.Input.JoystickHat.up,
            lstg.Input.JoystickHat.right,
            lstg.Input.JoystickHat.down,
            lstg.Input.JoystickHat.left,
        }) do
            state[joystick_key.Pov1Up + (hat - 1) * 4 + direction - 1] = value % (mask * 2) >= mask
        end
    end

    return state
end

---@param state table<number, boolean>
---@param code number
---@return boolean
function M.getKeyState(state, code)
    return not not state[code]
end

return M
