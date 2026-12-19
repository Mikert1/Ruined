local worldManagement = {}

-- load assets
local sti, bump
local camera, story, shader, gui, stone, boss, file, objectsManager, water, cliffs, rain, footsteps, interiors

function worldManagement.loadAssets()
    bump = require 'src/library/bump'
    sti = require 'src/library/sti'
    camera = require 'src/library/cam'
    shader = require("src/system/shaders")
    gui = require("src/gui/gui")
    stone = require("src/entities/enemies/stone")
    boss = require("src/entities/enemies/boss")
    file = require("src/system/data")
    story = require("src/gameplay/story")
    objectsManager = require("src/gameplay/objects")
    water = require("src/gameplay/water")
    cliffs = require("src/gameplay/cliffs")
    rain = require("src/gameplay/rain")
    footsteps = require("src/gameplay/footsteps")
    interiors = require("src/gameplay/interiors")
end

-- The maps, by the name saves use (data.world): the file, the window title and where the map sits on the
-- minimap. The old maps (village, mountains, forrest, snow) were removed on 2026-12-11. prototype is the map of the
-- prototype story (Kane's village, the hills, the master's place); until 2026-12-12 it was called naamloos.
local MAPS = {
    prototype = { file = "assets/maps/prototype.lua", title = "Ruined | Prototype", minimap = { x = 100, y = 50 } },
}
-- maps that were renamed, by their old name: a save made there loads on the new name at its own place
local RENAMED = {
    naamloos = "prototype",
}
-- new games, and saves from maps that no longer exist, start on this map at its spawn point
local START_MAP = "prototype"

-- load variables
local playerCircleRadius
local lightPositions
local lightRadii
function worldManagement.load()
    worldManagement.thisWorld = "Title"
    worldManagement.saved = false
    _G.world = bump.newWorld(16)
    worldManagement.maps = {}
    for name, map in pairs(MAPS) do
        worldManagement.maps[name] = sti(map.file, { "bump" })
    end
    _G.currentWorld = worldManagement.maps[START_MAP]
    currentWorld:bump_init(world)

    playerCircleRadius = 10
    lightPositions = {{0, 0}, {0, 0}}
    lightRadii = {0, 0}
    ellipseXScale = 1.0
    ellipseYScale = 0.8
    local MAX_LIGHTS = 3
    shader.light:send("ellipseXScale", ellipseXScale)
    shader.light:send("ellipseYScale", ellipseYScale)
    shader.light:send("numLights", #lightPositions)
    shader.light:send("lightPositions", unpack(lightPositions))
    shader.light:send("lightRadii", unpack(lightRadii))
end

-- load non-worldManagement functions
local function checkCollision(rect1, rect2)
    local rect1_right = rect1.x + rect1.width
    local rect1_bottom = rect1.y + rect1.height

    local rect2_right = rect2.x + rect2.width
    local rect2_bottom = rect2.y + rect2.height

    if rect1.x < rect2_right and
        rect1_right > rect2.x and
        rect1.y < rect2_bottom and
        rect1_bottom > rect2.y then
        return true
    end
    return false
end

local function findLayer(name)
    for _, layer in ipairs(_G.currentWorld.layers) do
        if layer.name == name then
            return layer
        end
    end
end

function drawLayer(name)
    local layer = findLayer(name)
    if layer then
        for _, object in pairs(layer.objects) do
            love.graphics.setColor(1, 0, 0)
            love.graphics.rectangle("line", object.x, object.y, object.width, object.height)
            love.graphics.setColor(1, 1, 1)
        end
    end
end

local function playerWalkingOn()
    -- painted lakes: the water tiles under the player's feet
    if water.isWater(player.x + player.width / 2, player.y + player.height / 2) then
        return "water"
    end
    -- stairs tiles on the cliff layers
    if cliffs.isStairs(player.x + player.width / 2, player.y + player.height / 2) then
        return "stairs"
    end
    -- rectangles on "water" and "stairs" object layers (the old maps had those)
    local layers = {
        "water",
        "stairs"
    }
    for _, layerName in ipairs(layers) do
        local correctLayer = findLayer(layerName)
        if correctLayer then
            for _, object in pairs(correctLayer.objects) do
                if checkCollision(player, object) then
                    return layerName
                end
            end
        end
    end
end

-- a map whose custom property "dark" is on (in Tiled: Map > Map Properties) is dark except for a light around the
-- player (inDarkness, drawDarkness). The old forest map was dark like that.
local function isDark()
    return currentWorld.properties ~= nil and currentWorld.properties.dark == true
end

-- where new games and saves from removed maps start: the point object named "spawn" (on any object layer of the
-- map, in Tiled) marks the middle of the player's feet
local function spawnPoint()
    for _, layer in ipairs(currentWorld.layers) do
        if layer.type == "objectgroup" then
            for _, object in ipairs(layer.objects) do
                if object.name == "spawn" then
                    return object.x - player.width / 2, object.y - player.height / 2
                end
            end
        end
    end
    print("[Warn  ] this map has no spawn point, starting in its middle")
    return currentWorld.width * currentWorld.tilewidth / 2, currentWorld.height * currentWorld.tileheight / 2
end

-- the map's layout number (the int property "layout" in Tiled). Saves remember it: a save made on another layout
-- starts at the spawn point, so a rebuilt map never puts the player inside a house or in the river.
function worldManagement.layout(map)
    map = map or currentWorld
    return map.properties and map.properties.layout
end

-- load worldManagement functions
function worldManagement.teleport(loc)
    -- the colliders of every layer of the map we leave (bump_init adds the next map's)
    if currentWorld.bump_collidables then
        for _, layer in ipairs(_G.currentWorld.layers) do
            currentWorld:bump_removeLayer(layer.name)
        end
    end
    enemymanager:load()
    if loc == "start" then
        -- the saved map; a new game (no map yet), a save from a removed map or from an older layout of the map starts
        -- at the spawn point
        local name = RENAMED[data.world] or data.world
        local atSpawn = MAPS[name] == nil
        if atSpawn then
            if name ~= nil then
                print("[Warn  ] the map \"" .. tostring(name) .. "\" no longer exists, starting at the spawn point")
            end
            name = START_MAP
        elseif data.layout ~= worldManagement.layout(worldManagement.maps[name]) then
            print("[Info  ] the map \"" .. name .. "\" was rebuilt since this save, starting at the spawn point")
            atSpawn = true
        end
        currentWorld = worldManagement.maps[name]
        love.window.setTitle(MAPS[name].title)
        gui.mapWorld = { x = MAPS[name].minimap.x, y = MAPS[name].minimap.y }
        local x, y = data.x, data.y
        if atSpawn then
            x, y = spawnPoint()
        end
        player.x, player.y = world:move(player, x, y)
        worldManagement.thisWorld = name
        playerCircleRadius = 10
    end
    currentWorld:bump_init(world)
    water.load(currentWorld)
    cliffs.load(currentWorld)
    rain.load(currentWorld)
    footsteps.load(currentWorld)
    loadObjectsForWorld(worldManagement.thisWorld)
    interiors.load(currentWorld) -- houses you can walk into: their walls' colliders, their insides (interiors.lua)
    worldManagement.spawn()
    playerCamera.cam:lookAt(player.x - 6, player.y - 8)
end

function worldManagement.spawn()
    local correctLayer
    
    for _, layer in ipairs(_G.currentWorld.layers) do
        if layer.name == "enemies" then
            correctLayer = layer
        end
    end
    
    if correctLayer then
        for _, object in ipairs(correctLayer.objects) do
            if object.name == "stone" then
                local newStone = stone.new(object.x, object.y, object.properties.calorLVL)
                table.insert(enemymanager.activeEnemies, newStone)
            end
            if object.name == "boss" then
                local newBoss = boss.new(object.x, object.y, object.properties.calorLVL)
                table.insert(enemymanager.activeEnemies, newBoss)
            end
        end
    end
end

local function talk(name)
    story.id = data.storyProgress[name]
    story.npc.interactionAvalible = false
    story.npc.interaction = true
    story.dialogue.position = 0
    game.state = 2.1
    story.currentStory = 
    story.dialogue.npc[story.npc.whoID][story.id + 1].dialogue[1] or
    story.dialogue.npc[story.npc.whoID][story.id].dialogue[1]
    story.arrayLength = 
    #story.dialogue.npc[story.npc.whoID][story.id + 1].dialogue or
    #story.dialogue.npc[story.npc.whoID][story.id].dialogue
    story.skiped = true
end

function drawNpcLayer()
    local correctLayer = nil
    if story.npcs.john.collider.world == worldManagement.thisWorld then
        correctLayer = story.npcs.john.collider
    end

    if correctLayer then
        love.graphics.setColor(0, 0.8, 0)
        love.graphics.rectangle("line", correctLayer.x, correctLayer.y, correctLayer.width, correctLayer.height)
        love.graphics.setColor(1, 1, 1)
    end
end

local function checkNpc(dt)
    story.npc.interactionAvalible = false
    for name, npc in pairs(story.npcs) do
        if npc.collider.world == worldManagement.thisWorld then
            if checkCollision(player, npc.collider) then
                if story.npc.interaction == false then
                    story.npc.who = name
                    story.npc.whoID = name
                    story.npc.interactionAvalible = true
                    if love.keyboard.isDown(controls.keys.interact) or (controller.joysticks and controller.joysticks:isGamepadDown("a")) then
                        if story.npc.interactionHold >= 0.25 then
                            talk(name)
                            game.freeze = true
                            story.npc.interactionHold = 0
                        else
                            if story.skiped == false then
                                story.npc.interactionHold = story.npc.interactionHold + dt
                            end
                        end
                    else
                        if story.npc.interactionHold > 0 then
                            story.npc.interactionHold = story.npc.interactionHold - dt / 4
                        else
                            story.npc.interactionHold = 0
                        end
                    end
                end
            end
        end
    end
end

local function inDarkness(dt)
    if playerCircleRadius < 100 then
        playerCircleRadius = playerCircleRadius + dt * 50
        if playerCircleRadius > 100 then
            playerCircleRadius = 100
        end 
    end
    lightPositions[1] = {playerCamera.cam:cameraCoords(player.x + 6, player.y - 8)}
    lightRadii[1] = playerCircleRadius * playerCamera.globalScale
    -- if saveStone.active == true then
    --     lightPositions[2] = {playerCamera.cam:cameraCoords(saveStone.x + 13.5, saveStone.y + 31)}
    --     lightRadii[2] = saveStone.radius * playerCamera.globalScale
    -- else
    --     lightPositions[2] = {0, 0}
    --     lightRadii[2] = 0
    -- end


    shader.light:send("numLights", #lightPositions)
    shader.light:send("lightPositions", unpack(lightPositions))
    shader.light:send("lightRadii", unpack(lightRadii))
end

function worldManagement.update(dt)
    currentWorld:update(dt)
    water.update(dt)
    if isDark() then
        inDarkness(dt)
    end
    local ground = playerWalkingOn()
    player.isSwimming = false
    if ground == "stairs" then
        player.speedMultiplier = 5
    elseif ground == "water" then
        player.isSwimming = true
        player.speedMultiplier = 6,666666666666667
    end
    checkNpc(dt)
end


function worldManagement:draw()
    if currentWorld.layers["ground"] then
        currentWorld:drawLayer(currentWorld.layers["ground"])
    end
    water.draw() -- the moving part of the lakes, on top of their floor
    if currentWorld.layers["walls"] then
        currentWorld:drawLayer(currentWorld.layers["walls"])
    end
    if currentWorld.layers["groundL2"] then
        currentWorld:drawLayer(currentWorld.layers["groundL2"])
    end
    if currentWorld.layers["objective1"] then
        currentWorld:drawLayer(currentWorld.layers["objective1"])
    end
    love.graphics.setColor(1, 1, 1)
    cliffs.draw() -- the cliff levels, interleaved per row (see cliffs.lua)
    rain.drawGround() -- rings where the rain falls on the lakes
    -- things lying flat on the ground or the water (the bridge): under everything that stands
    if currentWorld.layers["flat"] then
        currentWorld:drawLayer(currentWorld.layers["flat"])
    end
    objectsManager.draw(1)
end

-- place names (F5): the point objects of the "labels" layer, named after the place. Drawn on the screen after the
-- camera is detached, so they stay sharp and readable at any zoom.
function worldManagement:drawLabels()
    local layer = currentWorld.layers["labels"]
    if not keys.f5 or not layer or not layer.objects then
        return
    end
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()
    for _, object in ipairs(layer.objects) do
        local x, y = playerCamera.cam:cameraCoords(object.x, object.y)
        local text = object.name or ""
        local tw, th = font:getWidth(text), font:getHeight()
        if x > -tw and x < w + tw and y > -th and y < h + th then
            x, y = math.floor(x - tw / 2), math.floor(y - th / 2)
            love.graphics.setColor(0.08, 0.08, 0.1, 0.75)
            love.graphics.rectangle("fill", x - 4, y - 2, tw + 8, th + 4)
            love.graphics.setColor(1, 0.94, 0.78)
            love.graphics.print(text, x, y)
        end
    end
    love.graphics.setColor(1, 1, 1)
end

function worldManagement:draw2dLayer()
    objectsManager.draw(2)
end

function worldManagement:drawDarkness()
    if isDark() then
        love.graphics.setShader(shader.light)
        love.graphics.setColor(0, 0, 0)
        love.graphics.rectangle("fill", 0, 0, currentWorld.width * currentWorld.tilewidth, currentWorld.height * currentWorld.tileheight)
        love.graphics.setColor(1, 1, 1)
        love.graphics.setShader()
    end
end

return worldManagement