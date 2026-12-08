local M = {}

local function worldRect(world, offset)
    if not offset then return world.l, world.r, world.b, world.t end
    local width = (world.r - world.l) / offset.hscale
    local height = (world.t - world.b) / offset.vscale
    local dx, dy = offset.dx / offset.hscale, offset.dy / offset.vscale
    return offset.centerx - width * 0.5 + dx, offset.centerx + width * 0.5 + dx,
        offset.centery - height * 0.5 + dy, offset.centery + height * 0.5 + dy
end

function M.setRenderRect(canvas, rect)
    lstg.SetOrtho(rect.l, rect.r, rect.b, rect.t)
    lstg.SetViewport(rect.scrl * canvas.scale + canvas.dx, rect.scrr * canvas.scale + canvas.dx,
        rect.scrb * canvas.scale + canvas.dy, rect.scrt * canvas.scale + canvas.dy)
    lstg.SetScissorRect(rect.scrl * canvas.scale + canvas.dx, rect.scrr * canvas.scale + canvas.dx,
        rect.scrb * canvas.scale + canvas.dy, rect.scrt * canvas.scale + canvas.dy)
    lstg.SetFog()
    lstg.SetImageScale(1)
end

function M.applyWorld(canvas, world, offset)
    local l, r, b, t = worldRect(world, offset)
    M.setRenderRect(canvas, { l = l, r = r, b = b, t = t,
        scrl = world.scrl, scrr = world.scrr, scrb = world.scrb, scrt = world.scrt })
end

function M.applyUI(canvas)
    M.setRenderRect(canvas, { l = 0, r = canvas.width, b = 0, t = canvas.height,
        scrl = 0, scrr = canvas.width, scrb = 0, scrt = canvas.height })
end

function M.applyPerspective(canvas, world, camera)
    lstg.SetViewport(world.scrl * canvas.scale + canvas.dx, world.scrr * canvas.scale + canvas.dx,
        world.scrb * canvas.scale + canvas.dy, world.scrt * canvas.scale + canvas.dy)
    lstg.SetPerspective(camera.eye[1], camera.eye[2], camera.eye[3],
        camera.at[1], camera.at[2], camera.at[3], camera.up[1], camera.up[2], camera.up[3],
        camera.fovy, (world.r - world.l) / (world.t - world.b), camera.z[1], camera.z[2])
    if camera.fog[3] then
        lstg.SetFog(camera.fog[1], camera.fog[2], camera.fog[3])
    else
        lstg.SetFog()
    end
    local distance = ((camera.eye[1] - camera.at[1]) ^ 2
        + (camera.eye[2] - camera.at[2]) ^ 2 + (camera.eye[3] - camera.at[3]) ^ 2) ^ 0.5
    lstg.SetImageScale(distance * 2 * math.tan(camera.fovy * 0.5) / (world.scrr - world.scrl))
end

function M.worldToCanvas(world, x, y, offset)
    local l, r, b, t = worldRect(world, offset)
    return world.scrl + (world.scrr - world.scrl) * (x - l) / (r - l),
        world.scrb + (world.scrt - world.scrb) * (y - b) / (t - b)
end

function M.canvasToWorld(world, x, y, offset)
    local l, r, b, t = worldRect(world, offset)
    return l + (r - l) * (x - world.scrl) / (world.scrr - world.scrl),
        b + (t - b) * (y - world.scrb) / (world.scrt - world.scrb)
end

function M.worldToWindow(canvas, world, x, y, offset)
    return canvas:canvasToWindow(M.worldToCanvas(world, x, y, offset))
end

function M.windowToWorld(canvas, world, x, y, offset)
    x, y = canvas:windowToCanvas(x, y)
    return M.canvasToWorld(world, x, y, offset)
end

return M
