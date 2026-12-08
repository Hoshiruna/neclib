-- SPDX-License-Identifier: MIT
-- Read SDL physical keys and the Windows virtual-key codes in older settings.
local M = {}
local legacy_keys = {
    [0x08] = lstg.Input.Key.backspace,
    [0x09] = lstg.Input.Key.tab,
    [0x0D] = lstg.Input.Key.enter,
    [0x13] = lstg.Input.Key.pause,
    [0x14] = lstg.Input.Key.caps_lock,
    [0x1B] = lstg.Input.Key.escape,
    [0x20] = lstg.Input.Key.space,
    [0x21] = lstg.Input.Key.page_up,
    [0x22] = lstg.Input.Key.page_down,
    [0x23] = lstg.Input.Key.end_key,
    [0x24] = lstg.Input.Key.home,
    [0x25] = lstg.Input.Key.left,
    [0x26] = lstg.Input.Key.up,
    [0x27] = lstg.Input.Key.right,
    [0x28] = lstg.Input.Key.down,
    [0x2C] = lstg.Input.Key.print_screen,
    [0x2D] = lstg.Input.Key.insert,
    [0x2E] = lstg.Input.Key.delete_key,
    [0x5B] = lstg.Input.Key.left_super,
    [0x5C] = lstg.Input.Key.right_super,
    [0x5D] = lstg.Input.Key.application,
    [0x6A] = lstg.Input.Key.keypad_multiply,
    [0x6B] = lstg.Input.Key.keypad_plus,
    [0x6C] = lstg.Input.Key.keypad_comma,
    [0x6D] = lstg.Input.Key.keypad_minus,
    [0x6E] = lstg.Input.Key.keypad_period,
    [0x6F] = lstg.Input.Key.keypad_divide,
    [0x90] = lstg.Input.Key.num_lock,
    [0x91] = lstg.Input.Key.scroll_lock,
    [0xA0] = lstg.Input.Key.left_shift,
    [0xA1] = lstg.Input.Key.right_shift,
    [0xA2] = lstg.Input.Key.left_control,
    [0xA3] = lstg.Input.Key.right_control,
    [0xA4] = lstg.Input.Key.left_alt,
    [0xA5] = lstg.Input.Key.right_alt,
    [0xAD] = lstg.Input.Key.mute,
    [0xAE] = lstg.Input.Key.volume_down,
    [0xAF] = lstg.Input.Key.volume_up,
    [0xB0] = lstg.Input.Key.media_next,
    [0xB1] = lstg.Input.Key.media_previous,
    [0xB2] = lstg.Input.Key.media_stop,
    [0xB3] = lstg.Input.Key.media_play,
    [0xBA] = lstg.Input.Key.semicolon,
    [0xBB] = lstg.Input.Key.equals,
    [0xBC] = lstg.Input.Key.comma,
    [0xBD] = lstg.Input.Key.minus,
    [0xBE] = lstg.Input.Key.period,
    [0xBF] = lstg.Input.Key.slash,
    [0xC0] = lstg.Input.Key.grave,
    [0xDB] = lstg.Input.Key.left_bracket,
    [0xDC] = lstg.Input.Key.backslash,
    [0xDD] = lstg.Input.Key.right_bracket,
    [0xDE] = lstg.Input.Key.apostrophe,
}
for code = 0x41, 0x5A do
    legacy_keys[code] = lstg.Input.Key[string.char(code):lower()]
end
for digit = 0, 9 do
    legacy_keys[0x30 + digit] = lstg.Input.Key["digit" .. digit]
    legacy_keys[0x60 + digit] = lstg.Input.Key["keypad" .. digit]
end
for index = 1, 24 do
    legacy_keys[0x6F + index] = lstg.Input.Key["f" .. index]
end

---@param code string|number
---@return string?
function M.toKey(code)
    return legacy_keys[code] or lstg.Input.Key[code]
end

---@param code string|number
---@return boolean
function M.isDown(code)
    if code == 0x10 then
        return lstg.Input.Keyboard.isDown(lstg.Input.Key.left_shift)
            or lstg.Input.Keyboard.isDown(lstg.Input.Key.right_shift)
    elseif code == 0x11 then
        return lstg.Input.Keyboard.isDown(lstg.Input.Key.left_control)
            or lstg.Input.Keyboard.isDown(lstg.Input.Key.right_control)
    elseif code == 0x12 then
        return lstg.Input.Keyboard.isDown(lstg.Input.Key.left_alt)
            or lstg.Input.Keyboard.isDown(lstg.Input.Key.right_alt)
    end
    code = M.toKey(code)
    return code ~= nil and lstg.Input.Keyboard.isDown(code)
end

--- Return a newly pressed physical key for the binding editor.
---@return string?
function M.getPressedKey()
    for _, key in pairs(lstg.Input.Key) do
        if key ~= lstg.Input.Key.unknown and lstg.Input.Keyboard.wasPressed(key) then
            return key
        end
    end
end

---@return table<string|number, string>
function M.getKeyNames()
    local names = {}
    for name, key in pairs(lstg.Input.Key) do
        names[key] = name
    end
    for code, key in pairs(legacy_keys) do
        names[code] = names[key]
    end
    names[0] = "None"
    names[0x10] = "Shift"
    names[0x11] = "Control"
    names[0x12] = "Alt"
    return names
end

return M
