---@class neclib.input.config.manager
local M = {}

local keyboard = lstg.Input.Key
local keyboard_adapter = require("neclib.input.adapter.keyboard")
local mouse = lstg.Input.MouseButton
local controller = require("neclib.input.adapter.controller")
local deep_copy = require("neclib.deep_copy")

---@alias neclib.input.config.category "game" | "ui" | "replay" | "default"
---@alias neclib.input.config.adapter_type "keyboard_map" | "mouse_map" | "controller_map" | "hid_map"

---@type table<neclib.input.config.category, table<neclib.input.config.adapter_type, table<string, any> > >
M.configs = {
    default = {
        keyboard_map = {
            enable = true,
            boolean = {
                -- 基本单元
                up = { keyboard.up },
                down = { keyboard.down },
                left = { keyboard.left },
                right = { keyboard.right },
                shoot = { keyboard.z },
                spell = { keyboard.x },
                -- 自机
                slow = { keyboard.left_shift },
                special = { keyboard.c },
                -- replay
                repfast = { keyboard.left_control },
                repslow = { keyboard.left_shift },
                -- 菜单
                menu = { keyboard.escape },
                snapshot = { keyboard.home },
                retry = { keyboard.r },
                -- 新增加
                skip = { keyboard.left_control }
            },
            scalar = {},
            vector2 = {
                move = {
                    x_positive = {keyboard.right},
                    x_negative = {keyboard.left},
                    y_positive = {keyboard.up},
                    y_negative = {keyboard.down},
                    component_scalar = 1
                }
            },
        },
        mouse_map = {
            enable = false,
            boolean = {
                -- 基本单元
                up = { -1 },
                down = { -1 },
                left = { -1 },
                right = { -1 },
                shoot = { mouse.left },
                spell = { mouse.right },
                -- 自机
                slow = { -1 },
                special = { -1 },
                -- replay
                repfast = { -1 },
                repslow = { -1 },
                -- 菜单
                menu = { mouse.middle },
                snapshot = { -1 },
                retry = { -1 },
                skip = { -1 }
            },
            scalar = {},
            vector2 = {
                cursor = true
            },
        },
        controller_map = {
            enable = true,
            device_index = 0, -- 填 0 代表自动选择，否则为已连接手柄列表中的索引
            boolean = {
                -- 基本单元
                up = {
                    controller.GamepadKey.Up,
                    controller.GamepadKey.LeftThumbPositiveY,
                    --controller.GamepadKey.RightThumbPositiveY,
                },
                down = {
                    controller.GamepadKey.Down,
                    controller.GamepadKey.LeftThumbNegativeY,
                    --controller.GamepadKey.RightThumbNegativeY,
                },
                left = {
                    controller.GamepadKey.Left,
                    controller.GamepadKey.LeftThumbNegativeX,
                    --controller.GamepadKey.RightThumbNegativeX,
                },
                right = {
                    controller.GamepadKey.Right,
                    controller.GamepadKey.LeftThumbPositiveX,
                    --controller.GamepadKey.RightThumbPositiveX,
                },
                shoot = { controller.GamepadKey.A },
                spell = { controller.GamepadKey.B },
                -- 自机
                slow = { controller.GamepadKey.LeftShoulder },
                special = { controller.GamepadKey.X },
                -- replay
                repfast = { controller.GamepadKey.LeftTrigger },
                repslow = { controller.GamepadKey.LeftShoulder },
                -- 菜单
                menu = { controller.GamepadKey.Start },
                snapshot = { controller.GamepadKey.RightTrigger },
                retry = { controller.GamepadKey.Back },
                skip = { controller.GamepadKey.LeftTrigger }
            },
            scalar = {},
            vector2 = {
                move = { 1 }, -- 1 代表左摇杆，2代表右摇杆
            },
        },
        hid_map = {
            enable = true,
            device_index = 0, -- 填 0 代表自动选择
            boolean = {
                -- 基本单元
                up = { controller.JoystickKey.NegativeAxisY },
                down = { controller.JoystickKey.PositiveAxisY },
                left = { controller.JoystickKey.NegativeAxisX },
                right = { controller.JoystickKey.PositiveAxisX },
                shoot = { controller.JoystickKey.Button2 },
                spell = { controller.JoystickKey.Button3 },
                -- 自机
                slow = { controller.JoystickKey.Button5 },
                special = { controller.JoystickKey.Button1 },
                -- replay
                repfast = { controller.JoystickKey.Null },
                repslow = { controller.JoystickKey.Null },
                -- 菜单
                menu = { controller.JoystickKey.Button4 },
                snapshot = { controller.JoystickKey.Null },
                retry = { controller.JoystickKey.Null },
                skip = { controller.JoystickKey.Null }
            },
            scalar = {},
            vector2 = {},
        }
    },
    ui = {
        keyboard_map = {},
        mouse_map = {},
        controller_map = {},
        hid_map = {}
    },
    game = {
        keyboard_map = {},
        mouse_map = {},
        controller_map = {},
        hid_map = {}
    },
    replay = {
        keyboard_map = {},
        mouse_map = {},
        controller_map = {},
        hid_map = {}
    }
}

---@type neclib.input.config.category
M.current_config = "default"

---@type table<neclib.input.config.category, table<string, string[]>>
M.conflict_check = {
    game = {
        boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
        vector2 = { "move" }
    },
    ui = {
        boolean = { "up", "down", "left", "right", "shoot", "spell", "slow", "special", "menu", "snapshot", "retry", "skip" },
    },
    replay = {
        boolean = { "repfast", "repslow", "menu", "snapshot"}
    }
}

---@type table<neclib.input.config.category, table<neclib.input.config.adapter_type, string[]>>
local generate_default_config = {
    game = {
        keyboard_map = {
            boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
            vector2 = { "move" }
        },
        mouse_map = {
            boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
            vector2 = { "cursor" }
        },
        controller_map = {
            boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
            vector2 = { "move" }
        },
        hid_map = {
            boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
            vector2 = {}
        }
    },
    ui = {
        keyboard_map = {
            boolean = { "up", "down", "left", "right", "shoot", "spell", "slow", "special", "menu", "snapshot", "retry", "skip" },
        },
        mouse_map = {
            boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
            vector2 = { "cursor" }
        },
        controller_map = {
            boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
        },
        hid_map = {
            boolean = { "shoot", "spell", "slow", "special", "menu", "snapshot", "skip" },
        }
    },
    replay = {
        keyboard_map = {
            boolean = { "repfast", "repslow", "menu", "snapshot"}
        },
        mouse_map = {
            boolean = { "repfast", "repslow", "menu", "snapshot"},
            vector2 = { "cursor" }
        },
        controller_map = {
            boolean = { "repfast", "repslow", "menu", "snapshot"}
        },
        hid_map = {
            boolean = { "repfast", "repslow", "menu", "snapshot"}
        }
    }
}

for category, v1 in pairs(generate_default_config) do
    for adapter, v2 in pairs(v1) do
        M.configs[category][adapter] = {
            boolean = {},
            vector2 = {},
            scalar = {}
        }
        for valuetype, v3 in pairs(v2) do
            M.configs[category][adapter][valuetype] = {}
            for _, keyitem in ipairs(v3) do
                M.configs[category][adapter][valuetype][keyitem] = deep_copy(M.configs["default"][adapter][valuetype][keyitem])
            end
        end
        M.configs[category][adapter].enable = M.configs["default"][adapter].enable
        if adapter == "controller_map" or adapter == "hid_map" then
            M.configs[category][adapter].device_index = 0
        end
    end
end

local default_config = {
    game = deep_copy(M.configs["game"]),
    ui = deep_copy(M.configs["ui"]),
    replay = deep_copy(M.configs["replay"])
}

function M.get_default_config()
    return deep_copy(default_config)
end

function M.modify_config(src)
    src.game = deep_copy(M.configs["game"])
    src.ui = deep_copy(M.configs["ui"])
    src.replay = deep_copy(M.configs["replay"])
end

function M.set_config_from_fileconfig(src)
    local error_occured = false
    local category_list = {"game", "ui", "replay"}
    local adapter_type_list = {"keyboard_map", "mouse_map", "controller_map", "hid_map"}
    for _, v in ipairs(category_list) do
        if src[v] and type(src[v]) == "table" then
            local valid = true
            for _, w in ipairs(adapter_type_list) do
                if src[v][w] and type(src[v][w]) == "table" then
                    if #M.check_conflict(src[v][w], w, v) > 0 then
                        valid = false
                        error_occured = true
                        break
                    end
                end
            end
            if valid then
                M.set_config(src[v], v)
            end
        end
    end
    return not error_occured
end

---@param s_config_category neclib.input.config.category
function M.switch_config(s_config_category)
    if not M.configs[s_config_category] then
        error("config \"" .. s_config_category .. "\" not found")
    end
    M.current_config = s_config_category
end

function M.get_current_config()
    return M.configs[M.current_config]
end

---@param config_category neclib.input.config.category
function M.get_config(config_category)
    if not M.configs[config_category] then
        error("config \"" .. config_category .. "\" not found")
    end
    return deep_copy(M.configs[config_category])
end

---@param config table
---@param adapter_type neclib.input.config.adapter_type
---@param category neclib.input.config.category
function M.check_conflict(config, adapter_type, category)
    if not M.conflict_check[category] then
        error("category \"" .. category .. "\" not found")
    end
    local is_conflict = {}
    local conflict_result = {}
    local conflict_checklist = M.conflict_check[category]
    if adapter_type == "keyboard_map" then
        for _, key in ipairs(conflict_checklist.boolean) do
            if type(config["boolean"][key]) == "table" then
                for _, keycode in ipairs(config["boolean"][key]) do
                    if keycode ~= keyboard.unknown and keycode ~= 0 then
                        local physical_key = keyboard_adapter.toKey(keycode) or keycode
                        if not is_conflict[physical_key] then
                            is_conflict[physical_key] = true
                        else
                            table.insert(conflict_result, keycode)
                        end
                    end
                end
            end
        end
        local vector2_check = {"x_positive", "x_negative", "y_positive", "y_negative"}
        if type(conflict_checklist.vector2) == "table" then
            for _, key in ipairs(conflict_checklist.vector2) do
                for _, index in ipairs(vector2_check) do
                    if type(config["vector2"][key]) == "table" and type(config["vector2"][key][index]) == "table" then
                        for _, keycode in ipairs(config["vector2"][key][index]) do
                            if keycode ~= keyboard.unknown and keycode ~= 0 then
                                local physical_key = keyboard_adapter.toKey(keycode) or keycode
                                if not is_conflict[physical_key] then
                                    is_conflict[physical_key] = true
                                else
                                    table.insert(conflict_result, keycode)
                                end
                            end
                        end
                    end
                end
            end
        end
        return conflict_result
    else
        -- TODO: 检查摇杆向量绑定的冲突。
        for _, key in ipairs(conflict_checklist.boolean) do
            if type(config["boolean"][key]) == "table" then
                for _, keycode in ipairs(config["boolean"][key]) do
                    if (adapter_type == "mouse_map" and keycode ~= -1)
                        or (adapter_type ~= "mouse_map" and keycode ~= 0) then
                        if not is_conflict[keycode] then
                            is_conflict[keycode] = true
                        else
                            table.insert(conflict_result, keycode)
                        end
                    end
                end
            end
        end
        return conflict_result
    end
end

---@param config table
---@param category neclib.input.config.category
function M.set_config(config, category)
    assert(M.configs[category], "Invalid category.")
    assert(category ~= "default", "Default config catnot be modified.")
    M.configs[category] = deep_copy(config)
end

return M
