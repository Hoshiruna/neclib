local function new(options)
    local M = { events = options.events or require("neclib.events")() }
    local stage = options.stage
    local collision = options.collision or require("neclib.collision")

    local function emit(name)
        M.events:DispatchEvent("GameState." .. name)
    end

    local function boundCheck(legacy)
        if not options.canCheckBounds or options.canCheckBounds() then
            emit("BeforeBoundCheck")
            if legacy then lstg.BoundCheck() else lstg.BoundCheck(2) end
            emit("AfterBoundCheck")
        end
    end

    function M.update()
        if options.beforeUpdate then options.beforeUpdate() end
        local legacy = options.legacyOrder and options.legacyOrder()
        if not legacy then lstg.AfterFrame(2) end
        if options.input then options.input() end
        emit("AfterGetInput")
        if stage.NextStageExist() then
            emit("BeforeGameStageChange")
            stage.DestroyCurrentStage()
            if options.beforeStageCreate then options.beforeStageCreate() end
            stage.CreateNextStage()
            emit("AfterGameStageChange")
        end
        emit("BeforeGameStageUpdate")
        if not options.canUpdateStage or options.canUpdateStage() then
            if options.updateStage then options.updateStage() else stage.Update() end
            emit("AfterGameStageUpdate")
        end
        emit("BeforeObjFrame")
        if legacy then lstg.ObjFrame() else lstg.ObjFrame(2) end
        emit("AfterObjFrame")
        if legacy then boundCheck(true) end
        if not options.collisionEventsEnabled or options.collisionEventsEnabled() then emit("BeforeCollisionCheck") end
        collision.execute()
        if not options.collisionEventsEnabled or options.collisionEventsEnabled() then emit("AfterCollisionCheck") end
        if legacy then
            lstg.UpdateXY()
            lstg.AfterFrame()
        else
            boundCheck(false)
        end
    end

    function M.render()
        emit("BeforeRender")
        emit("BeforeStageRender")
        stage.current_stage:render()
        emit("AfterStageRender")
        emit("BeforeObjRender")
        lstg.ObjRender()
        emit("AfterObjRender")
        if options.afterObjectsDraw then options.afterObjectsDraw() end
        emit("AfterRender")
    end

    return M
end

return { new = new }
