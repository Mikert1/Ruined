local playerCamera = {}
local camera = require 'src/library/cam'
local scene = require("src/gameplay/cutscene")
playerCamera.cam = camera()
playerCamera.globalScaleFactor = 3
playerCamera.shaker = 0

local function scaleCalculation()
    local scale = {
        x = (playerCamera.globalScaleFactor / 1200) * love.graphics.getWidth(),
        y = (playerCamera.globalScaleFactor / 800) * love.graphics.getHeight()
    }
    return scale
end

playerCamera.realScale = scaleCalculation()
playerCamera.globalScale = playerCamera.realScale.y

-- The world zoom is rounded up so one 16 px tile covers a whole number of screen pixels: with a tile 64.5
-- screen pixels wide, every other tile edge falls in the middle of a screen pixel and shows a black stripe
-- (see playerCamera.attach). Rounding up shows at most ~1.5% less, never more than the edge clamping expects.
function love.resize(w, h)
    playerCamera.realScale = scaleCalculation()
    playerCamera.globalScale = playerCamera.realScale.y
    playerCamera.cam:zoomTo(math.ceil(playerCamera.globalScale * 16 - 0.0001) / 16)
end

function playerCamera.shake(intensity)
    if savedSettings.screenShake == false then
        return
    end
    local w = love.graphics.getWidth()
    local h = love.graphics.getHeight()

    w, h = w / playerCamera.globalScale, h / playerCamera.globalScale
    local x
    local y
    if keys.f4 == 0 or keys.f4 == 2 then -- debugg keys remove when done
        if playerCamera.cam.x < w/2 then
            x = w/2 + love.math.random(intensity, intensity + intensity)
        end
        if playerCamera.cam.y < h/2 then
            y = h/2 + love.math.random(intensity, intensity + intensity)
        end
        local mapW = currentWorld.width * currentWorld.tilewidth
        local mapH = currentWorld.height * currentWorld.tileheight
        if playerCamera.cam.x > (mapW - w/2) then
            x = (mapW - w/2) - love.math.random(intensity, intensity + intensity)
        end
        if playerCamera.cam.y > (mapH - h/2) then
            y = (mapH - h/2) - love.math.random(intensity, intensity + intensity)
        end
        if x == nil then
            x = player.x + 6 + love.math.random(-intensity, intensity)
        end
        if y == nil then
            y = player.y - 8 + love.math.random(-intensity, intensity)
        end
    else
        x = player.x + 6 + love.math.random(-intensity, intensity)
        y = player.y - 8 + love.math.random(-intensity, intensity)
    end
    playerCamera.cam:lookAt(x, y)
end

-- The camera follows the player smoothly, so it almost never sits on a whole screen pixel. Drawn like that, a
-- tile edge can fall exactly in the middle of a screen pixel, and that pixel then shows the neighbouring tile in
-- the tileset image: black stripes along tiles whose neighbour in the tileset image (ground.png) is empty. So while the world is
-- drawn, the camera moves to the nearest position where the map's pixels start on whole screen pixels, and
-- afterwards it goes back, so the smooth following isn't affected.
function playerCamera.attach()
    local cam = playerCamera.cam
    playerCamera.realX, playerCamera.realY = cam.x, cam.y
    local halfW, halfH = love.graphics.getWidth() / 2, love.graphics.getHeight() / 2
    cam.x = (math.floor(cam.x * cam.scale - halfW + 0.5) + halfW) / cam.scale
    cam.y = (math.floor(cam.y * cam.scale - halfH + 0.5) + halfH) / cam.scale
    cam:attach()
end

function playerCamera.detach()
    playerCamera.cam:detach()
    playerCamera.cam.x, playerCamera.cam.y = playerCamera.realX, playerCamera.realY
end

local function lerp(a, b, t)
    return a + (b - a) * t
end

-- A scene can point the camera somewhere else and zoom in (chase.lua):
-- playerCamera.focus = {x, y, rate}: the point it moves to (rate: how fast, 7 = like following the player); nil
-- follows the player again, smoothly from wherever it is. While it has a focus, a shake is drawn round the point it
-- is at (the old shake jumps to the player). playerCamera.zoomMul: the zoom on top of the normal one (1 = normal),
-- reached at playerCamera.zoomRate; the zoom is always a whole number of 1/16 (see love.resize).
playerCamera.focus = nil
playerCamera.zoomMul = 1
playerCamera.zoomRate = 4
local zoomNow = 1

local function baseZoom()
    return math.ceil(playerCamera.globalScale * 16 - 0.0001) / 16
end

local function sceneZoom(dt)
    if keys.f4 == 2 or keys.f4 == 3 then -- debugg keys remove when done
        return
    end
    if zoomNow == playerCamera.zoomMul then
        return
    end
    zoomNow = zoomNow + (playerCamera.zoomMul - zoomNow) * math.min(1, playerCamera.zoomRate * dt)
    if math.abs(zoomNow - playerCamera.zoomMul) < 0.002 then
        zoomNow = playerCamera.zoomMul
    end
    playerCamera.cam:zoomTo(math.max(1, math.floor(baseZoom() * zoomNow * 16 + 0.5)) / 16)
end

local function followFocus(dt)
    local cam, f = playerCamera.cam, playerCamera.focus
    if not playerCamera.baseX then
        playerCamera.baseX, playerCamera.baseY = cam.x, cam.y
    end
    local k = math.min(1, (f.rate or 7) * dt)
    local x = lerp(playerCamera.baseX, f.x, k)
    local y = lerp(playerCamera.baseY, f.y, k)
    -- keep the view on the map (the view's size in map px at the zoom it has now)
    local w, h = love.graphics.getWidth() / cam.scale, love.graphics.getHeight() / cam.scale
    local mapW = currentWorld.width * currentWorld.tilewidth
    local mapH = currentWorld.height * currentWorld.tileheight
    x = math.max(w / 2, math.min(mapW - w / 2, x))
    y = math.max(h / 2, math.min(mapH - h / 2, y))
    playerCamera.baseX, playerCamera.baseY = x, y
    if playerCamera.shaker > 0 then
        playerCamera.shaker = playerCamera.shaker - dt
        local i = math.max(0, playerCamera.shaker) * playerCamera.globalScale -- as far as the old shake goes
        if savedSettings.screenShake ~= false then
            x, y = x + (love.math.random() * 2 - 1) * i, y + (love.math.random() * 2 - 1) * i
        end
    else
        playerCamera.shaker = 0
    end
    cam:lookAt(x, y)
end

function playerCamera.follow(dt)
    sceneZoom(dt)
    if playerCamera.focus and game.state == 0 then
        followFocus(dt)
        return
    end
    playerCamera.baseX, playerCamera.baseY = nil, nil
    local lerpFactor = 7 * dt
    local delayedCamPosition = {x = 0, y = 0}
    if game.state == 0 then
        delayedCamPosition = {x = lerp(playerCamera.cam.x ,player.x + 6, lerpFactor), y = lerp(playerCamera.cam.y, player.y - 8, lerpFactor)}
    else
        delayedCamPosition = {x = lerp(playerCamera.cam.x ,player.x + scene.x + 6, lerpFactor), y = lerp(playerCamera.cam.y, player.y + scene.y - 8, lerpFactor)}
    end
    playerCamera.cam:lookAt(delayedCamPosition.x, delayedCamPosition.y)
    if playerCamera.shaker > 0 then
        playerCamera.shaker = playerCamera.shaker - dt
        playerCamera.shake(playerCamera.shaker * playerCamera.globalScale)
    else
        playerCamera.shaker = 0
    end
    if keys.f4 == 2 or keys.f4 == 3 then -- debugg keys remove when done
        playerCamera.cam:zoomTo(1)
    end
    if playerCamera.shaker <= 0 then
        local w = love.graphics.getWidth()
        local h = love.graphics.getHeight()

        w, h = w / playerCamera.globalScale, h / playerCamera.globalScale
        if keys.f4 == 0 or keys.f4 == 2 then -- debugg keys remove when done
            if playerCamera.cam.x < w/2 then
                playerCamera.cam.x = w/2
            end
            
            if playerCamera.cam.y < h/2 then
                playerCamera.cam.y = h/2
            end
            
            local mapW = currentWorld.width * currentWorld.tilewidth
            local mapH = currentWorld.height * currentWorld.tileheight
            if playerCamera.cam.x > (mapW - w/2) then
                playerCamera.cam.x = (mapW - w/2)
            end
            
            if playerCamera.cam.y > (mapH - h/2) then
                playerCamera.cam.y = (mapH - h/2)
            end
        end
    end
end

return playerCamera