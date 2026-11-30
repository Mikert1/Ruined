local objectsManager = {}
objectsManager.objects = {}
objectsManager.trees = {}

local worldManagement = require("src/gameplay/worldmanager")
local file = require("src/system/data")

-- Save stone: savestone.png is one row of 34x46 frames. Frame 1 is the plain stone. Once it is
-- activated, the next SAVESTONE_LIGHT_FRAMES frames light its runes up one by one, and the frames
-- after those are a soft glow loop that plays while it stays lit.
local SAVESTONE_LIGHT_FRAMES = 20
local SAVESTONE_LIGHT_TIME = 0.12 -- seconds per light-up frame
local SAVESTONE_LOOP_TIME = 0.18 -- seconds per glow-loop frame

local function savestoneQuad(v)
    if not v.active then
        return v.quads[1]
    end
    local frame = math.floor(v.glowTime / SAVESTONE_LIGHT_TIME)
    if frame < SAVESTONE_LIGHT_FRAMES then
        return v.quads[2 + frame]
    end
    local loopFrames = #v.quads - 1 - SAVESTONE_LIGHT_FRAMES
    local loopTime = v.glowTime - SAVESTONE_LIGHT_FRAMES * SAVESTONE_LIGHT_TIME
    return v.quads[2 + SAVESTONE_LIGHT_FRAMES + math.floor(loopTime / SAVESTONE_LOOP_TIME) % loopFrames]
end

-- how far the runes have lit up (0 to 1); the ring around the stone fades in with them
local function savestoneGlow(v)
    return math.min(1, v.glowTime / (SAVESTONE_LIGHT_FRAMES * SAVESTONE_LIGHT_TIME))
end

-- Trees are tile objects on the "trees" object layer in Tiled (tileset trees.png).
-- Their trunk collision comes from each tile's collision box in the tileset,
-- which the STI bump plugin adds automatically. Here we only collect what to draw.
local function loadTrees()
    objectsManager.trees = {}
    local layer = _G.currentWorld.layers["trees"]
    if not layer or not layer.objects then
        return
    end
    for _, object in ipairs(layer.objects) do
        local tile = object.gid and _G.currentWorld.tiles[object.gid]
        if tile then
            local top = object.y - tile.height -- tile objects are anchored at their bottom-left corner
            local baseY = object.y
            local box = tile.objectGroup and tile.objectGroup.objects[1]
            if box then
                baseY = top + box.y + box.height -- bottom of the trunk collision box
            end
            table.insert(objectsManager.trees, {
                image = _G.currentWorld.tilesets[tile.tileset].image,
                quad = tile.quad,
                x = object.x,
                y = top,
                width = tile.width,
                baseY = baseY,
                alpha = 1
            })
        end
    end
    -- trees further down are drawn later, so they overlap the ones behind them
    table.sort(objectsManager.trees, function(a, b) return a.baseY < b.baseY end)
end

function loadObjectsForWorld(world)
    objectsManager.objects = {}
    loadTrees()
    if world == "Snow" then
        objectsManager.objects.tent = {
            type = "static",
            x = 167,
            y = 286,
            width = 46,
            height = 61,
            image = love.graphics.newImage("assets/textures/world/structures/tent/a.png"),
            imageBackground = love.graphics.newImage("assets/textures/world/structures/tent/b.png")
        }
    elseif world == "Mountains" then
        objectsManager.objects.cryonium = {
            type = "animation",
            x = 30,
            y = 100,
            width = 15,
            height = 20,
            image = {},
            animation = {
                frame = 1,
                timer = 0,
                count = 2,
                order = {
                    {
                        frameNumber = 1,
                        timeOnFrame = 0.2
                    },
                    {
                        frameNumber = 2,
                        timeOnFrame = 0.3
                    },
                    {
                        frameNumber = 1,
                        timeOnFrame = 0.1
                    },
                    {
                        frameNumber = 2,
                        timeOnFrame = 0.4
                    },
                    {
                        frameNumber = 1,
                        timeOnFrame = 0.1
                    },
                    {
                        frameNumber = 2,
                        timeOnFrame = 0.7
                    },
                    {
                        frameNumber = 1,
                        timeOnFrame = 0.1
                    },
                    {
                        frameNumber = 2,
                        timeOnFrame = 0.2
                    }
                }
            }
        }
    end
    local saveX, saveY = 0, 0
    for _, layer in ipairs(_G.currentWorld.layers) do
        if layer.name == "wall" then
            correctLayer = layer
            break
        end
    end
    if correctLayer then
        for _, object in ipairs(correctLayer.objects) do
            if object.name == "save" then
                saveX = object.x
                saveY = object.y
                break
            end
        end
    else
        saveX = 0
        saveY = 0
        print("[Warn  ] saveStone not found")
    end
    local sheet = love.graphics.newImage("assets/textures/world/structures/savestone/savestone.png")
    local quads = {}
    for i = 0, sheet:getWidth() / 34 - 1 do
        quads[#quads + 1] = love.graphics.newQuad(i * 34, 0, 34, 46, sheet:getDimensions())
    end
    objectsManager.objects.savestone = {
        type = "interactive",
        subType = "walk",
        name = "save",
        radius = 35,
        x = saveX,
        y = saveY,
        width = 31,
        height = 32,
        active = false,
        timer = 0,
        sheet = sheet,
        quads = quads,
        glowTime = 0, -- seconds since it was activated (drives the light-up animation)
        ellipseCut = 1.2,
        timer = 0
    }
    for k, v in pairs(objectsManager.objects) do
        if v.type == "animation" then
            for i = 1, v.animation.count do
                v.image[i] = love.graphics.newImage("assets/textures/world/structures/" .. k .. "/a" .. i .. ".png")
            end
        end
    end
end

function objectsManager.update(dt)
    -- fade a tree out a bit while the player stands behind it, so the player stays visible
    local px, py = player.x + 6, player.y - 6 -- middle of the player sprite
    for _, tree in ipairs(objectsManager.trees) do
        local behind = player.y < tree.baseY
            and px > tree.x + 4 and px < tree.x + tree.width - 4
            and py > tree.y + 2 and py < tree.baseY
        local target = behind and 0.5 or 1
        tree.alpha = tree.alpha + (target - tree.alpha) * math.min(1, dt * 8)
    end
    for k, v in pairs(objectsManager.objects) do
        if v.type == "animation" then
            v.animation.timer = v.animation.timer + dt
            if v.animation.timer > v.animation.order[v.animation.frame].timeOnFrame then
                v.animation.timer = 0
                v.animation.frame = v.animation.frame + 1
                if v.animation.frame > #v.animation.order then
                    v.animation.frame = 1
                end
            end
            elseif v.type == "interactive" then
            if v.subType == "walk" then
                if objectsManager.checkCollision(player, v) then
                    v.active = true
                    if worldManagement.saved == false then
                        worldManagement.saved = true
                        data = file.save()
                    end
                    v.timer = v.timer - dt
                    if v.timer < 0 then
                        player.health = player.health + 1
                        v.timer = 1
                    end
                else
                    worldManagement.saved = false
                end
            end
            if v.active and v.glowTime then
                v.glowTime = v.glowTime + dt
            end
        end
    end
end

function objectsManager.checkCollision(rect, ellipse)
    local rectCenterX = rect.x + rect.width / 2
    local rectCenterY = rect.y + rect.height / 2

    local ellipseCenterX = ellipse.x + ellipse.width / 2 - ellipse.radius / 2
    local ellipseCenterY = ellipse.y + ellipse.height / 2

    local ellipseDistanceX = math.abs(ellipseCenterX - rectCenterX)
    local ellipseDistanceY = math.abs(ellipseCenterY - rectCenterY)

    if ellipseDistanceX <= (rect.width / 2 + ellipse.radius) and
       ellipseDistanceY <= (rect.height / 2 + ellipse.radius / ellipse.ellipseCut) then

        if ellipseDistanceX <= (rect.width / 2) or
           ellipseDistanceY <= (rect.height / 2) then
            return true
        end

        local cornerDistanceSquared = (ellipseDistanceX - rect.width / 2)^2 +
                                      (ellipseDistanceY - rect.height / 2)^2

        if cornerDistanceSquared <= (ellipse.radius^2) then
            return true
        end
    end

    return nil
end

function objectsManager.subDraw(drawLayer)
    for k, v in pairs(objectsManager.objects) do
        local objectY = v.y + v.height / 2
        if v.type == "interactive" and v.name == "save" and v.active then
            local ellipseCenterX = (v.x + v.width / 2) - v.radius / 2
            local ellipseCenterY = objectY
            local glow = savestoneGlow(v)
            if drawLayer == 1 and objectY < player.y then
            love.graphics.setColor(0, 1, 1, (0 + (-v.timer + 1) / 2) * glow)
            if worldManagement.saved then
                love.graphics.ellipse("line", ellipseCenterX, ellipseCenterY + (-v.timer * 12), v.radius, v.radius / v.ellipseCut)
            end
            love.graphics.setColor(0, 1, 1, 0.5 * glow)
            love.graphics.ellipse("line", ellipseCenterX, ellipseCenterY, v.radius, v.radius / v.ellipseCut)
            elseif drawLayer == 2 and objectY >= player.y then
            love.graphics.setColor(0, 1, 1, (0 + (-v.timer + 1) / 2) * glow)
            if worldManagement.saved then
                love.graphics.ellipse("line", ellipseCenterX, ellipseCenterY + (-v.timer * 12), v.radius, v.radius / v.ellipseCut)
            end
            love.graphics.setColor(0, 1, 1, 0.5 * glow)
            love.graphics.ellipse("line", ellipseCenterX, ellipseCenterY, v.radius, v.radius / v.ellipseCut)
            end
            love.graphics.setColor(1, 1, 1, 1)
        end
    end
end

function objectsManager.draw(drawLayer)
    objectsManager.subDraw(drawLayer)
    for k, v in pairs(objectsManager.objects) do
        local objectY = v.y + v.height / 2
        if v.type == "static" then
            if drawLayer == 1 then
                love.graphics.draw(v.imageBackground, v.x, v.y, 0, 1, 1, v.width / 2, v.height / 2)
            end
            if drawLayer == 1 and objectY < player.y then
                love.graphics.draw(v.image, v.x, v.y, 0, 1, 1, v.width / 2, v.height / 2)
            elseif drawLayer == 2 and objectY >= player.y then
                love.graphics.draw(v.image, v.x, v.y, 0, 1, 1, v.width / 2, v.height / 2)
            end
        elseif v.type == "animation" then
            if drawLayer == 1 and objectY < player.y then
                love.graphics.draw(v.image[v.animation.order[v.animation.frame].frameNumber], v.x, v.y, 0, 1, 1, v.width / 2, v.height / 2)
            elseif drawLayer == 2 and objectY >= player.y then
                love.graphics.draw(v.image[v.animation.order[v.animation.frame].frameNumber], v.x, v.y, 0, 1, 1, v.width / 2, v.height / 2)
            end
        elseif v.type == "interactive" then
            if (drawLayer == 1 and objectY < player.y) or (drawLayer == 2 and objectY >= player.y) then
                love.graphics.draw(v.sheet, savestoneQuad(v), v.x, v.y, 0, 1, 1, v.width / 2, v.height / 2)
            end
        end
    end
    -- trees: behind the player when their trunk base is above the player's feet, in front otherwise
    for _, tree in ipairs(objectsManager.trees) do
        if (drawLayer == 1 and tree.baseY < player.y) or (drawLayer == 2 and tree.baseY >= player.y) then
            love.graphics.setColor(1, 1, 1, tree.alpha)
            love.graphics.draw(tree.image, tree.quad, tree.x, tree.y)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return objectsManager