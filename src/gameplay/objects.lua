local objectsManager = {}
objectsManager.objects = {}
objectsManager.trees = {}

local worldManagement = require("src/gameplay/worldmanager")
local file = require("src/system/data")
local rockthrow = require("src/gameplay/rockthrow")
local focusview = require("src/gameplay/focusview")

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

-- Trees, buildings and props are tile objects on the "trees", "buildings" and "props" object layers in
-- Tiled. Their collision (trunk, walls) comes from each tile's collision boxes with collidable = true,
-- which the STI bump plugin adds automatically. Here we only collect what to draw. The first box (solid
-- or not) is what they are sorted by: the placeholder people on "props" have a box under their feet
-- that isn't solid, so they sort like the player but don't block him.
local SORTED_LAYERS = { "trees", "buildings", "props" }
-- Tile layers whose tiles stand up like objects: the stone wall and the wooden fences, painted in Tiled with the
-- Walls and Fences edge terrains.
-- Each of their tiles is sorted with the player like a tree, by its first collision box (the bump plugin adds
-- the boxes for collision like on any tile layer). The world doesn't draw these layers itself.
local SORTED_TILE_LAYERS = { "stonewall", "fences" }

-- Chimney smoke: a building whose tile has the properties smokeX / smokeY (pixels inside the tile)
-- puffs from there (and from smokeX2 / smokeY2, a second chimney, if it has them). Each puff rises,
-- drifts with the wind, grows through smoke.png and fades out.
local SMOKE_EVERY = { 0.45, 0.75 } -- seconds between puffs (random in this range)
local SMOKE_LIFE = { 2.6, 3.2 }    -- seconds a puff lives
local smokeImage, smokeQuads

local function loadSmoke()
    if smokeImage then
        return
    end
    smokeImage = love.graphics.newImage("assets/textures/world/structures/house/smoke.png")
    smokeQuads = {}
    for i = 0, smokeImage:getWidth() / 8 - 1 do
        smokeQuads[i + 1] = love.graphics.newQuad(i * 8, 0, 8, 8, smokeImage:getDimensions())
    end
end

local function loadTrees()
    objectsManager.trees = {}
    for _, name in ipairs(SORTED_LAYERS) do
        local layer = _G.currentWorld.layers[name]
        if layer and layer.objects then
            for _, object in ipairs(layer.objects) do
                local tile = object.gid and _G.currentWorld.tiles[object.gid]
                if tile then
                    local top = object.y - tile.height -- tile objects are anchored at their bottom-left corner
                    local baseY = object.y
                    local box = tile.objectGroup and tile.objectGroup.objects[1]
                    if box then
                        baseY = top + box.y + box.height -- bottom of the collision box (trunk, walls)
                    end
                    local smoke
                    local props = tile.properties or {}
                    if props.smokeX and props.smokeY then
                        loadSmoke()
                        smoke = { sources = {}, puffs = {} }
                        for _, n in ipairs({ "", "2" }) do -- a second chimney: smokeX2 / smokeY2 (the inn)
                            local sx, sy = props["smokeX" .. n], props["smokeY" .. n]
                            if sx and sy then
                                table.insert(smoke.sources, {
                                    x = object.x + sx, y = top + sy,
                                    timer = n == "" and 0 or math.random() * SMOKE_EVERY[2]
                                })
                            end
                        end
                    end
                    -- skyline: the top of the picture per 2 px column, so it only fades where it really
                    -- covers the player, not when you stand beside it. bottomline (trees): the bottom of the
                    -- picture per 2 px column, so standing beside a trunk under the crown's edge doesn't count
                    local skyline, bottomline
                    if props.skyline then
                        skyline = {}
                        for v in string.gmatch(props.skyline, "%d+") do
                            table.insert(skyline, tonumber(v))
                        end
                    end
                    if props.bottomline then
                        bottomline = {}
                        for v in string.gmatch(props.bottomline, "%d+") do
                            table.insert(bottomline, tonumber(v))
                        end
                    end
                    local entry = {
                        image = _G.currentWorld.tilesets[tile.tileset].image,
                        quad = tile.quad,
                        x = object.x,
                        y = top,
                        width = tile.width,
                        height = tile.height,
                        baseY = baseY,
                        alpha = 1,
                        smoke = smoke,
                        skyline = skyline,
                        bottomline = bottomline,
                        name = object.name, -- e.g. "master": a scene can take a prop off the map (chase.lua)
                        fadeWith = props.fadeWith -- an object's name, resolved at the end of loadTrees
                    }
                    -- a rock (the rocks tileset) can be thrown (rockthrow.lua): its kind is its box's name, and its
                    -- shadow's ellipse (cx, cy, rx, ry in the tile) lets it draw the shadow shrinking under it
                    if box and _G.currentWorld.tilesets[tile.tileset].name == "rocks" then
                        entry.rock = box.name
                        entry.tile = tile.id
                        entry.layer = layer
                        entry.box = { x = box.x, y = box.y, w = box.width, h = box.height }
                        if props.shadow then
                            local e = {}
                            for v in string.gmatch(string.match(props.shadow, "[^;]+"), "[%d%.]+") do
                                table.insert(e, tonumber(v))
                            end
                            entry.shadow = e
                        end
                    end
                    table.insert(objectsManager.trees, entry)
                end
            end
        end
    end
    for _, name in ipairs(SORTED_TILE_LAYERS) do
        local layer = _G.currentWorld.layers[name]
        if layer and layer.type == "tilelayer" then
            local th = _G.currentWorld.tileheight
            for y = 1, layer.height do
                local row = layer.data[y]
                for x = 1, layer.width do
                    local tile = row and row[x]
                    if tile then
                        local tileset = _G.currentWorld.tilesets[tile.tileset]
                        -- tall tiles hang from the bottom of their cell, like in Tiled
                        local left = (x - 1) * _G.currentWorld.tilewidth
                        local top = y * th - tileset.tileheight
                        local box = tile.objectGroup and tile.objectGroup.objects[1]
                        local skyline
                        if tile.properties and tile.properties.skyline then
                            skyline = {}
                            for v in string.gmatch(tile.properties.skyline, "%d+") do
                                table.insert(skyline, tonumber(v))
                            end
                        end
                        table.insert(objectsManager.trees, {
                            image = tileset.image,
                            quad = tile.quad,
                            x = left,
                            y = top,
                            width = tileset.tilewidth,
                            height = tileset.tileheight,
                            baseY = box and top + box.y + box.height or y * th,
                            alpha = 1,
                            skyline = skyline,
                            fade = false, -- low enough that the player's head always shows over it
                            layerName = name, cellX = x - 1, cellY = y - 1, tileId = tile.id -- for a wall that breaks
                        })
                    end
                end
            end
        end
    end
    -- a tile with the property fadeWith (an object's name) also fades while that object does: the inn's porch
    -- posts are their own object, sorted by their plinths, but they fade with the inn when the player is behind it
    for _, tree in ipairs(objectsManager.trees) do
        if tree.fadeWith then
            local name = tree.fadeWith
            tree.fadeWith = nil
            for _, other in ipairs(objectsManager.trees) do
                if other.name == name then
                    tree.fadeWith = other
                    break
                end
            end
        end
    end
    -- trees further down are drawn later, so they overlap the ones behind them
    table.sort(objectsManager.trees, function(a, b) return a.baseY < b.baseY end)
end

-- Objects that stood on the old maps (removed on 2026-12-11), kept for later: the tent on the snow map at (167, 286)
-- and the cryonium on the mountains at (30, 100). To put one on a map, add it in loadObjectsForWorld, e.g.
-- objectsManager.objects.tent = tent(x, y). Keep the key "cryonium": an animation loads its frames from
-- structures/<key>/a1.png, a2.png, ...
local function tent(x, y)
    return {
        type = "static",
        x = x,
        y = y,
        width = 46,
        height = 61,
        image = love.graphics.newImage("assets/textures/world/structures/tent/a.png"),
        imageBackground = love.graphics.newImage("assets/textures/world/structures/tent/b.png")
    }
end

local function cryonium(x, y)
    return {
        type = "animation",
        x = x,
        y = y,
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

-- a thrown rock that came to rest is a normal rock again, sorted in with the others
rockthrow.onRest = function(entry)
    local at = #objectsManager.trees + 1
    for i, tree in ipairs(objectsManager.trees) do
        if tree.baseY > entry.baseY then
            at = i
            break
        end
    end
    table.insert(objectsManager.trees, at, entry)
end

-- Things a scene puts on the map (chase.lua): {baseY, draw = function(self)}, sorted in with the trees, buildings,
-- props and walls by baseY like the player (hidden = true skips one). objectsManager.onGround(): a scene's drawing on
-- the ground, under everything that stands on it (rubble).
objectsManager.actors = {}
objectsManager.onGround = nil

-- Takes the rock the stone's power can throw (not the rubble heaps) nearest to (fx, fy) and within range off the map's
-- props, with its collider: the entry for rockthrow.start, or nil if there is none.
function objectsManager.takeRock(fx, fy, range)
    local best, bestD
    for i, tree in ipairs(objectsManager.trees) do
        if tree.rock and rockthrow.canThrow(tree.rock) then
            local cx, cy = tree.x + tree.box.x + tree.box.w / 2, tree.y + tree.box.y + tree.box.h / 2
            local d = (cx - fx) ^ 2 + (cy - fy) ^ 2
            if not bestD or d < bestD then
                best, bestD = i, d
            end
        end
    end
    if not best or bestD > range ^ 2 then
        return nil
    end
    local entry = table.remove(objectsManager.trees, best)
    -- its collider: the STI bump plugin made one per collidable box of the tile (the rock has one, its footprint)
    if not entry.item then
        local x, y = entry.x + entry.box.x, entry.y + entry.box.y
        for _, item in ipairs(_G.currentWorld.bump_collidables or {}) do
            if item.layer == entry.layer and math.abs(item.x - x) < 0.01 and math.abs(item.y - y) < 0.01
                and item.width == entry.box.w and item.height == entry.box.h then
                entry.item = item
                break
            end
        end
    end
    return entry
end

-- dev key (T): the nearest rock the stone's power can throw (not the rubble heaps) within rockthrow.RANGE of the
-- player's feet is lifted and blasted away from him (see rockthrow.lua). False if there is none.
function objectsManager.throwNearestRock()
    local entry = objectsManager.takeRock(player.x + 6, player.y + 1, rockthrow.RANGE)
    if not entry then
        return false
    end
    rockthrow.start(entry)
    return true
end

function loadObjectsForWorld(world)
    objectsManager.objects = {}
    rockthrow.load()
    loadTrees()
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

-- Someone else the trees fade for, like the player: a scene's actor with seeThrough (the chase's figure, while it must
-- be seen; the user, 2026-12-26: trees covered it when it got up angry). Three points along its body (feet at x, y,
-- height z, tilted r round its feet: it may lie), each a slice 8 px tall that a tree in front of it may cover.
local function bodyPoints(x, y, z, r)
    local s, c = math.sin(r or 0), math.cos(r or 0)
    local points = {}
    for _, t in ipairs({ 0.2, 0.5, 0.85 }) do
        points[#points + 1] = { x + s * 33 * t, y - (z or 0) - c * 33 * t }
    end
    return points
end

-- does this tree's picture cover a slice of a body round (x, y)? (the tree in front of it already checked)
local function coversPoint(tree, x, y)
    if tree.skyline then
        local column = math.floor((x - tree.x) / 2) + 1
        local top = tree.skyline[column]
        local bottom = tree.bottomline and tree.bottomline[column]
        return top ~= nil and y > tree.y + top and (bottom == nil or y - 4 < tree.y + bottom)
    end
    return x > tree.x + 4 and x < tree.x + tree.width - 4 and y > tree.y + 2
end

-- would anything here (a tree, a building, a rock) be drawn over a body with its feet at (x, y), tilted r? (the chase
-- picks where the figure lands with it)
function objectsManager.covered(x, y, r)
    local points = bodyPoints(x, y, 0, r)
    for _, tree in ipairs(objectsManager.trees) do
        if y < tree.baseY and tree.y < y and tree.y + tree.height > y - 40 and tree.x < x + 40
            and tree.x + tree.width > x - 40 then
            for _, p in ipairs(points) do
                if coversPoint(tree, p[1], p[2]) then
                    return true
                end
            end
        end
    end
    return false
end

function objectsManager.update(dt)
    if game.state == 0 and not game.freeze then
        rockthrow.update(dt)
    end
    -- the scene's actors the trees fade for too (seeThrough)
    local seen = {}
    for _, a in ipairs(objectsManager.actors) do
        if a.seeThrough and not a.hidden then
            seen[#seen + 1] = { y = a.baseY or a.y, points = bodyPoints(a.x, a.y, a.z, a.r) }
        end
    end
    -- fade a tree out a bit while the player stands behind it, so the player stays visible
    local px, py = player.x + 6, player.y - 6 -- middle of the player sprite
    for _, tree in ipairs(objectsManager.trees) do
        local behind
        if tree.skyline then
            -- covered: the player's feet are above the base and below the top here, and (with a bottomline)
            -- the picture reaches down to his body here (his head is about 30 px above his feet)
            local column = math.floor((px - tree.x) / 2) + 1
            local top = tree.skyline[column]
            local bottom = tree.bottomline and tree.bottomline[column]
            behind = player.y < tree.baseY and top ~= nil and player.y > tree.y + top + 4
                and (bottom == nil or player.y - 24 < tree.y + bottom)
        else
            behind = player.y < tree.baseY
                and px > tree.x + 4 and px < tree.x + tree.width - 4
                and py > tree.y + 2 and py < tree.baseY
        end
        for _, s in ipairs(seen) do
            if behind then
                break
            end
            if s.y < tree.baseY then
                for _, p in ipairs(s.points) do
                    if coversPoint(tree, p[1], p[2]) then
                        behind = true
                        break
                    end
                end
            end
        end
        tree.behind = behind
        if tree.fadeWith and tree.fadeWith.behind then -- (its value from this frame or the last: either is fine)
            behind = true
        end
        local target = (behind and tree.fade ~= false) and 0.5 or 1
        tree.alpha = tree.alpha + (target - tree.alpha) * math.min(1, dt * 8)
        local smoke = tree.smoke
        if smoke and not game.freeze then
            for _, source in ipairs(smoke.sources) do
                source.timer = source.timer - dt
                if source.timer <= 0 then
                    source.timer = SMOKE_EVERY[1] + math.random() * (SMOKE_EVERY[2] - SMOKE_EVERY[1])
                    table.insert(smoke.puffs, {
                        x = source.x + math.random() * 2 - 1, y = source.y, age = 0,
                        life = SMOKE_LIFE[1] + math.random() * (SMOKE_LIFE[2] - SMOKE_LIFE[1]),
                        rise = 11 + math.random() * 3, drift = 2.5 + math.random() * 2, phase = math.random() * 6.28
                    })
                end
            end
            for i = #smoke.puffs, 1, -1 do
                local puff = smoke.puffs[i]
                puff.age = puff.age + dt
                if puff.age >= puff.life then
                    table.remove(smoke.puffs, i)
                end
            end
        end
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
    if drawLayer == 1 then
        rockthrow.drawGround() -- what thrown rocks left on the ground, their shadows, the rings of power
        if objectsManager.onGround then
            objectsManager.onGround()
        end
    end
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
    -- trees: behind the player when their trunk base is above or at the player's feet, in front otherwise.
    -- Feet exactly on the base line means the player walked up to the trunk or wall from the front (the
    -- collision box stops him there), so he is in front of it.
    -- Only what is in view: the camera's view in map pixels, with a margin (objectsManager.drawAll draws
    -- everything, for pictures of the whole map).
    local x0, y0, x1, y1 = -math.huge, -math.huge, math.huge, math.huge
    if not objectsManager.drawAll and playerCamera and playerCamera.cam then
        local w, h = love.graphics.getDimensions()
        x0, y0 = playerCamera.cam:worldCoords(0, 0)
        x1, y1 = playerCamera.cam:worldCoords(w, h)
        x0, y0, x1, y1 = x0 - 16, y0 - 16, x1 + 16, y1 + 16
    end
    -- rocks being thrown and a scene's actors are sorted in by their foot on the ground, like everything else here
    local moving = {}
    for _, r in ipairs(rockthrow.sorted()) do
        moving[#moving + 1] = { baseY = r.entry.baseY, rock = r }
    end
    for _, a in ipairs(objectsManager.actors) do
        if not a.hidden then
            moving[#moving + 1] = { baseY = a.baseY, actor = a }
        end
    end
    table.sort(moving, function(a, b) return a.baseY < b.baseY end)
    local f = 1
    local seeing = focusview.active() -- in focus mode stones show clear (rockthrow.drawSeen)
    local function inLayer(baseY)
        return (drawLayer == 1 and baseY <= player.y) or (drawLayer == 2 and baseY > player.y)
    end
    local function drawMoving(m)
        if inLayer(m.baseY) then
            if m.rock then
                rockthrow.drawRock(m.rock)
            else
                love.graphics.setColor(1, 1, 1, 1)
                m.actor:draw()
            end
        end
    end
    for _, tree in ipairs(objectsManager.trees) do
        while moving[f] and moving[f].baseY < tree.baseY do
            drawMoving(moving[f])
            f = f + 1
        end
        -- a house fades away while its inside shows (interiors.lua), and what fades with it (the inn's porch)
        local alpha = tree.room and tree.alpha * tree.room.house or tree.alpha
        if inLayer(tree.baseY) and alpha > 0.002 then
            if tree.x < x1 and tree.x + tree.width > x0 and tree.y < y1 and tree.y + tree.height > y0 then
                if tree.glow and tree.glow > 0 then -- held by the stone's power (the chase's wall)
                    rockthrow.drawGlowing(tree.image, tree.quad, tree.x, tree.y, tree.glow, alpha)
                else
                    love.graphics.setColor(1, 1, 1, alpha)
                    love.graphics.draw(tree.image, tree.quad, tree.x, tree.y)
                    if seeing and tree.rock then
                        local k = focusview.at(tree.x + 24, tree.y + 40) * alpha
                        if k > 0.01 then
                            rockthrow.seeRock(tree, k)
                        end
                    end
                end
            end
        end
    end
    for i = f, #moving do
        drawMoving(moving[i])
    end
    love.graphics.setColor(1, 1, 1, 1)
    if drawLayer == 2 then
        rockthrow.drawAir() -- dust, chips, spray and the power's motes, over everything
    end
    -- chimney smoke is high up in the air: always on top
    if drawLayer == 2 then
        for _, tree in ipairs(objectsManager.trees) do
            for _, puff in ipairs(tree.smoke and tree.smoke.puffs or {}) do
                local t = puff.age / puff.life
                local frame = math.min(#smokeQuads, 1 + math.floor(t * #smokeQuads))
                local x = puff.x + puff.drift * puff.age + 1.2 * math.sin(puff.age * 1.7 + puff.phase)
                local y = puff.y - puff.rise * puff.age * (1 - 0.12 * puff.age)
                local alpha = math.min(1, puff.age / 0.2) * math.min(1, (puff.life - puff.age) / (puff.life * 0.4)) * 0.9
                love.graphics.setColor(1, 1, 1, alpha)
                love.graphics.draw(smokeImage, smokeQuads[frame], math.floor(x - 4), math.floor(y - 4))
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

return objectsManager