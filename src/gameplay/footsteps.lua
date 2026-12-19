-- Footsteps (since 2026-12-13): one sound per footfall, when a foot comes down in the walk animation (the frames in
-- its `steps`: 1 and 4 of the 6-frame walk, every 0.24 s), by what is under the player's feet: grass, tall grass and
-- wheat, the dirt paths, ploughed soil, planks (the pier, the footbridge, the rope bridge), stone (the stone bridge,
-- the cliff stairs), the floor inside a house (interiors.lua; dry, so no wet layer there). Swimming strokes, wading
-- in and stepping out of the water. In the rain a wet layer goes over each step, as loud as the ground is wet, and on
-- the path a foot in a puddle splashes.
--
-- The sounds are sheets (assets/audio/step_<sheet>.ogg) built by .claude/tools/steps/step_sound.py: each holds its
-- variants one after another, each in a slot of SLOT seconds, starting PAD into it. Keep SHEETS and PAD in step with
-- the script. A step picks a random variant (never the one it played last), with a little pitch and loudness of its
-- own, a hair to the left or right by the foot.
local water = require("src/gameplay/water")
local cliffs = require("src/gameplay/cliffs")
local rain = require("src/gameplay/rain")
local interiors = require("src/gameplay/interiors")

local footsteps = {}

-- all of them. 0.6 (grass about -35 dB A-weighted) stole all the attention (the user, 2026-12-13): they are meant to
-- stay in the background. 0.15 (12 dB quieter, grass about -47 dB) was still a little loud; 0.075 is 6 dB under that
-- (grass about -53 dB; the old grass.wav loop was about -51)
local VOLUME = 0.075
local PAD, LEAD = 0.06, 0.004 -- where a variant starts in its slot, and how much of the silence before it is kept
local PAN = 0.05             -- how far left or right a foot is heard
local LOUDNESS_JITTER = 3    -- dB, from step to step

-- the sheets: how many variants, the slot (s), how loud, how much the pitch wanders from step to step (+-)
local SHEETS = {
    grass = { count = 10, slot = 0.5, volume = 1.0, jitter = 0.05 },
    tallgrass = { count = 10, slot = 0.5, volume = 1.0, jitter = 0.05 },
    dirt = { count = 10, slot = 0.5, volume = 0.9, jitter = 0.05 },
    soil = { count = 10, slot = 0.5, volume = 1.0, jitter = 0.05 },
    wood = { count = 10, slot = 0.5, volume = 0.8, jitter = 0.015 }, -- planks barely: a pitch wandering is a tune
    stone = { count = 10, slot = 0.5, volume = 1.0, jitter = 0.03 },
    swim = { count = 6, slot = 0.75, volume = 1.0, jitter = 0.04 },
    water_in = { count = 3, slot = 1.1, volume = 0.8, jitter = 0.03 },
    water_out = { count = 3, slot = 1.1, volume = 1.0, jitter = 0.03 },
    wet_grass = { count = 8, slot = 0.5, volume = 1.0, jitter = 0.05 },
    wet_soil = { count = 8, slot = 0.5, volume = 1.0, jitter = 0.05 },
    wet_hard = { count = 8, slot = 0.5, volume = 1.0, jitter = 0.04 },
    puddle = { count = 8, slot = 0.5, volume = 1.0, jitter = 0.05 },
}

-- the grounds: the step's sheet and the wet layer over it in the rain (puddles: a puddle on it splashes instead)
local GROUNDS = {
    grass = { sheet = "grass", wet = "wet_grass" },
    tallgrass = { sheet = "tallgrass", wet = "wet_grass" },
    dirt = { sheet = "dirt", wet = "wet_soil", puddles = true },
    soil = { sheet = "soil", wet = "wet_soil" },
    wood = { sheet = "wood", wet = "wet_hard" },
    stone = { sheet = "stone", wet = "wet_hard" },
}
-- the Ground terrain colours (a water corner that isn't swum in is the bank: wet earth)
local TERRAINS = { ["Grass"] = "grass", ["Tall grass"] = "tallgrass", ["Dirt path"] = "dirt", ["Water"] = "soil",
    ["Deep water"] = "soil" }
-- what you walk on over the ground: dry tiles on the "flat" layer, by tileset
local FLAT = { sketch_bridge = "stone", sketch_footbridge = "wood", sketch_pier = "wood", sketch_ropebridge = "wood" }
-- the crop fields on groundL2, by the row of their tile in sketch_crops: wheat, cabbages, ploughed
local CROP_ROWS = { [0] = "tallgrass", [1] = "grass", [2] = "soil" }

local sources = {}     -- sheet name: its variants (static sources, cloned to play)
local last = {}        -- sheet name: the variant it played last
local groundLayer, cropLayer
local cornersOf = {}   -- ground gid: the grounds of its corners, top-left, top-right, bottom-right, bottom-left
local cropOf = {}      -- crop gid: its ground
local flats = {}       -- dry flat tiles: their rectangle, ground and picture (to walk only on their solid pixels)
local lastFrame, wasSwimming, side = nil, nil, 1
local strokeHold, inOutWait = 0, 0
local lastGround = "-"

-- a sheet cut into its variants
local function cut(name, sheet)
    local ok, data = pcall(love.sound.newSoundData, "assets/audio/step_" .. name .. ".ogg")
    if not ok then
        return {}
    end
    local rate, channels, depth = data:getSampleRate(), data:getChannelCount(), data:getBitDepth()
    local bytes = depth / 8 * channels
    local slot = math.floor(sheet.slot * rate + 0.5)
    local from = math.floor((PAD - LEAD) * rate + 0.5)
    local length = slot - from
    local hasFFI, ffi = pcall(require, "ffi")
    local list = {}
    for i = 0, sheet.count - 1 do
        local start = i * slot + from
        if start + length > data:getSampleCount() then
            break
        end
        local part = love.sound.newSoundData(length, rate, depth, channels)
        if hasFFI and part.getFFIPointer then
            ffi.copy(part:getFFIPointer(), ffi.cast("uint8_t*", data:getFFIPointer()) + start * bytes, length * bytes)
        else
            for j = 0, length * channels - 1 do
                part:setSample(j, data:getSample(start * channels + j))
            end
        end
        list[#list + 1] = love.audio.newSource(part, "static")
    end
    return list
end

local function play(name, volume, pan)
    local list, sheet = sources[name], SHEETS[name]
    if not list or #list == 0 or volume <= 0 then
        return
    end
    -- a random variant, never the last one
    local i = love.math.random(#list)
    if #list > 1 and last[name] then
        i = love.math.random(#list - 1)
        if i >= last[name] then
            i = i + 1
        end
    end
    last[name] = i
    local s = list[i]:clone()
    local jitter = 10 ^ ((love.math.random() - 0.5) * LOUDNESS_JITTER / 20)
    s:setVolume(math.max(0, math.min(1, VOLUME * sheet.volume * volume * jitter)))
    s:setPitch(1 + (love.math.random() - 0.5) * 2 * sheet.jitter)
    s:setRelative(true)
    s:setPosition(pan, 0, -math.sqrt(1 - pan * pan))
    s:play()
end

-- the path of a tileset's picture (STI keeps the pictures by path)
local function imagePath(image)
    local sti = require("src/library/sti")
    for path, cached in pairs(sti.cache or {}) do
        if cached == image then
            return path
        end
    end
end

function footsteps.load(map)
    if next(sources) == nil then
        for name, sheet in pairs(SHEETS) do
            sources[name] = cut(name, sheet)
        end
    end
    lastFrame, wasSwimming = nil, nil
    cornersOf, cropOf, flats = {}, {}, {}
    groundLayer = map.layers["ground"]
    if groundLayer and groundLayer.type ~= "tilelayer" then
        groundLayer = nil
    end
    cropLayer = map.layers["groundL2"]
    if cropLayer and cropLayer.type ~= "tilelayer" then
        cropLayer = nil
    end
    for _, tileset in ipairs(map.tilesets) do
        -- the terrain colours of every ground tile's corners
        for _, set in ipairs(tileset.wangsets or {}) do
            local grounds, any = {}, false
            for i, colour in ipairs(set.colors or {}) do
                grounds[i] = TERRAINS[colour.name]
                any = any or grounds[i] ~= nil
            end
            if any then
                for _, wangtile in ipairs(set.wangtiles) do
                    local w = wangtile.wangid -- corners at 8 (top-left), 2, 4, 6
                    cornersOf[tileset.firstgid + wangtile.tileid] = {
                        grounds[w[8]] or "grass", grounds[w[2]] or "grass", grounds[w[4]] or "grass", grounds[w[6]] or "grass" }
                end
            end
        end
        if tileset.name == "sketch_crops" then
            for id = 0, tileset.tilecount - 1 do
                cropOf[tileset.firstgid + id] = CROP_ROWS[math.floor(id / tileset.columns)]
            end
        end
    end
    -- dry tiles on the flat layer: you walk on their solid pixels
    local flat = map.layers["flat"]
    local pictures = {}
    for _, object in ipairs(flat and flat.objects or {}) do
        local tile = object.gid and map.tiles[object.gid]
        local tileset = tile and map.tilesets[tile.tileset]
        local ground = tileset and FLAT[tileset.name]
        if ground and tile.properties and tile.properties.dry then
            local path = imagePath(tileset.image)
            if path and pictures[path] == nil then
                local ok, data = pcall(love.image.newImageData, path)
                pictures[path] = ok and data or false
            end
            local qx, qy = tile.quad:getViewport()
            -- tile objects hang from their bottom-left corner
            flats[#flats + 1] = { x = object.x, y = object.y - tile.height, w = tile.width, h = tile.height,
                ground = ground, data = path and pictures[path] or nil, qx = qx, qy = qy }
        end
    end
end

-- what is under the feet at a map point (and true inside a house: dry, no rain on it)
local function groundAt(x, y)
    local floor = interiors.floorAt(x, y)
    if floor then
        return floor, true
    end
    for _, f in ipairs(flats) do
        if x >= f.x and x < f.x + f.w and y >= f.y and y < f.y + f.h then
            if not f.data then
                return f.ground
            end
            local _, _, _, a = f.data:getPixel(f.qx + math.floor(x - f.x), f.qy + math.floor(y - f.y))
            if a > 0.5 then
                return f.ground
            end
        end
    end
    if cliffs.isStairs(x, y) then
        return "stone"
    end
    local cx, cy = math.floor(x / 16), math.floor(y / 16)
    local crop = cropLayer and cropLayer.data[cy + 1] and cropLayer.data[cy + 1][cx + 1]
    if crop and cropOf[crop.gid] then
        return cropOf[crop.gid]
    end
    local tile = groundLayer and groundLayer.data[cy + 1] and groundLayer.data[cy + 1][cx + 1]
    local corners = tile and cornersOf[tile.gid]
    if corners then
        local right, bottom = x - cx * 16 >= 8, y - cy * 16 >= 8
        return corners[bottom and (right and 3 or 4) or (right and 2 or 1)]
    end
    return "grass"
end
footsteps.groundAt = groundAt

local function step(x, y)
    local ground, indoors = groundAt(x, y)
    local g = GROUNDS[ground] or GROUNDS.grass
    lastGround = ground
    -- softer while he gets going (he speeds up from 5 to 10 over half a second; the stairs hold him at 5)
    local pace = 0.8 + 0.2 * math.max(0, math.min(1, ((player.speedMultiplier or 10) - 5) / 5))
    side = -side
    local pan = side * PAN
    local inPuddle = g.puddles and rain.wet > 0.3 and rain.puddleAt(x, y)
    play(g.sheet, pace * (inPuddle and 0.6 or 1), pan)
    if inPuddle then
        play("puddle", pace * math.min(1, (rain.wet - 0.3) / 0.4), pan)
    elseif not indoors then
        -- the ground is wet while it rains and stays wet while the puddles dry
        local wet = math.max(rain.wet, rain.amount)
        if wet > 0.02 then
            play(g.wet, pace * wet, pan)
        end
    end
end

function footsteps.update(dt)
    strokeHold = math.max(0, strokeHold - dt)
    inOutWait = math.max(0, inOutWait - dt)
    if not player or player.isDead or not player.anim then
        lastFrame = nil
        return
    end
    local x, y = player.x + player.width / 2, player.y + player.height / 2
    -- into the water, out of it (not again within 0.6 s, when walking along the shore in and out)
    local swimming = player.isSwimming == true
    if wasSwimming ~= nil and swimming ~= wasSwimming and inOutWait <= 0 then
        play(swimming and "water_in" or "water_out", 1, 0)
        inOutWait = 0.6
        if swimming then
            strokeHold = 0.35
        end
    end
    wasSwimming = swimming
    local anim = player.anim
    local frame = (anim.isWalk or anim.isSwim) and anim.position or nil
    if frame and frame ~= lastFrame then
        if anim.isWalk and anim.steps[frame] then
            step(x, y)
        elseif anim.isSwim and strokeHold <= 0 then
            -- a stroke with each arm while he swims, one soft one a cycle while he treads water
            if player.isMoving and (frame == 1 or frame == 3) then
                side = -side
                play("swim", 1, side * PAN)
                lastGround = "water"
            elseif not player.isMoving and frame == 1 then
                play("swim", 0.45, 0)
                lastGround = "water"
            end
        end
    end
    lastFrame = frame
end

-- for the debug overlay (Tab)
function footsteps.status()
    return string.format("steps: %s, wet %d%%", lastGround, math.floor(math.max(rain.wet, rain.amount) * 100 + 0.5))
end

return footsteps
