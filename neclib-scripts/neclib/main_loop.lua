local SceneManager = require("neclib.scene_manager")

local M = {
    events = require("neclib.events")(),
}

---@class neclib.MainLoop.Overlay
---@field isActive fun(): boolean
---@field update fun()
---@field render fun()
---@field renderOverlay fun()

---@type neclib.MainLoop.Overlay|nil
local overlay
local frame_pipeline

function M.setFramePipeline(pipeline)
    frame_pipeline = pipeline
end

function M.runFrame()
    return frame_pipeline.update()
end

function M.renderFrame()
    return frame_pipeline.render()
end

---@param value neclib.MainLoop.Overlay|nil
function M.setOverlay(value)
    overlay = value
end

function M.initialize()
    M.events:DispatchEvent("MainLoop.Init")
end

function M.shutdown()
    M.events:DispatchEvent("MainLoop.Exit")
end

function M.update()
    M.events:DispatchEvent("MainLoop.BeforeUpdate")
    if overlay and overlay.isActive() then
        overlay.update()
        return false
    end
    SceneManager.update()
    M.events:DispatchEvent("MainLoop.AfterUpdate")
    return SceneManager.getExitSignal()
end

function M.render()
    lstg.BeginScene()
    M.events:DispatchEvent("MainLoop.BeforeRender")
    if overlay and overlay.isActive() then
        overlay.render()
    else
        SceneManager.render()
        M.events:DispatchEvent("MainLoop.AfterSceneRender")
    end
    if overlay then
        overlay.renderOverlay()
    end
    lstg.EndScene()
    M.events:DispatchEvent("MainLoop.AfterPresent")
end

function M.install()
    GameInit = M.initialize
    GameExit = M.shutdown
    FrameFunc = M.update
    RenderFunc = M.render
    FocusLoseFunc = SceneManager.onDeactivated
    FocusGainFunc = SceneManager.onActivated
end

return M
