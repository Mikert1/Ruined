-- Rain. F7 turns it on and off (keyboard.lua); rain.set(true / false) does the same from code.
--
-- Drops fall over the view and land on the ground right below where they appear: a little splash on land
-- (a bigger one on the dirt path than in the grass), a ring on the lakes. Their streaks lean a little with
-- the wind, and the wind also pushes slow "curtains" of heavier rain across the view. While it rains the light
-- turns darker and cooler, and puddles slowly form on the dirt path, with rings where drops fall in them.
-- Starting and stopping take a few seconds: the first drops come before the light changes, the light comes
-- back after the last ones, and the puddles take a while to dry up.
-- The sound is the rain all around (rain_wash), which plays everywhere, plus the rain on the ground close by,
-- which depends on what that ground is: rain_grass on grass, rain_water on the lakes (see SOUNDS).
local rain = {}

local water = require("src/gameplay/water")

-- rain.png, built by .claude/tools/rain/rain_build.py: 16x16 cells, one row per kind of sprite
local CELL = 16
local SHEET = "assets/textures/world/rain.png"
local STREAK_LENGTHS = { 2, 3, 4, 5, 6, 8, 10, 12 } -- row 0, head (lowest pixel) at cell pixel 11, 14
local STREAK_HEAD_X, STREAK_HEAD_Y = 11, 14
local SPLASH_VARIANTS, SPLASH_FRAMES = 3, 5          -- row 1, impact point at cell pixel 8, 11
local SPLASH_X, SPLASH_Y = 8, 11
local RING_VARIANTS, RING_FRAMES = 2, 7              -- row 2 (one ring, a double ring), centre at 8, 8
local PUDDLE_RING_FRAMES = 4                         -- row 3, centre at 8, 8
local PUDDLE_SHAPES = 4                              -- row 4 the puddles, row 5 their water only, centre 8, 8

-- how it falls (sizes in map pixels)
local SLANT = 0.25              -- px to the right for every px down (the wind), the same as the streak sprites
local DROPS = 30                -- drops landing per second on 100x100 px in full rain
local FINE = 24                 -- fine, far-away drops per second on 100x100 px (they make no splash)
local FALL_SPEED = { 330, 430 } -- px per second down the screen
local FALL_FROM = { 40, 150 }   -- how high above its landing point a drop appears
local SPLASH_TIME = 0.035       -- seconds per splash frame
local RING_TIME = 0.06          -- seconds per ring frame (lakes and puddles)
local MAX_DROPS = 2500          -- safety limit

-- starting and stopping
local START_TIME, STOP_TIME = 6, 5 -- seconds from no rain to full rain and back
local LIGHT_LAG = 3                -- the light follows the rain this many seconds behind (time constant)
local PUDDLE_FILL = 25             -- seconds of full rain until the puddles are there
local PUDDLE_DRY = 100             -- seconds without rain until they are gone
local PUDDLE_CHANCE = 0.45         -- share of the plain dirt-path cells that get a puddle

-- the light while it rains: the view is multiplied by tint (darker, cooler), a thin haze goes over it, and the
-- edges of the screen get a little darker (vignette: how much darker the corners get)
rain.look = {
    tint = { 0.70, 0.76, 0.86 },
    haze = { 0.56, 0.63, 0.72, 0.10 },
    vignette = 0.25,
}

-- sound: the loops (built by .claude/tools/rain/rain_sound.py) and their loudness in full rain. The wash is the
-- rain all around and plays everywhere. The others are the rain on the ground close by, one per kind of ground
-- (surface): each plays by how much of the ground within SURFACE_RADIUS of the player is that kind, so walking
-- from the meadow to the lake fades the grass into the water. Another kind (stone, a roof, leaves overhead) is
-- a loop here plus a line in surfaceAt.
local SOUNDS = {
    wash = { file = "assets/audio/rain_wash.ogg", volume = 0.25 },
    grass = { file = "assets/audio/rain_grass.ogg", volume = 0.18, surface = "grass" },
    water = { file = "assets/audio/rain_water.ogg", volume = 0.36, surface = "water" },
}
local SURFACE_RADIUS = 160 -- map px around the player whose ground counts for the close-by sounds
local SOUND_NAMES = {}     -- the names in SOUNDS, sorted, for the debug overlay
for name in pairs(SOUNDS) do
    SOUND_NAMES[#SOUND_NAMES + 1] = name
end
table.sort(SOUND_NAMES)

local image = love.graphics.newImage(SHEET)
image:setFilter("nearest", "nearest") -- pixel art, even if this file is loaded before the default filter is set
local sheetData = love.image.newImageData(SHEET) -- to look up the puddles' water pixels
local function quad(col, row)
    return love.graphics.newQuad(col * CELL, row * CELL, CELL, CELL, image:getDimensions())
end
local streakQuads, splashQuads, ringQuads, puddleRingQuads, puddleQuads, puddleMaskQuads = {}, {}, {}, {}, {}, {}
for i = 1, #STREAK_LENGTHS do
    streakQuads[i] = quad(i - 1, 0)
end
for v = 1, SPLASH_VARIANTS do
    splashQuads[v] = {}
    for f = 1, SPLASH_FRAMES do
        splashQuads[v][f] = quad((v - 1) * SPLASH_FRAMES + f - 1, 1)
    end
end
for v = 1, RING_VARIANTS do
    ringQuads[v] = {}
    for f = 1, RING_FRAMES do
        ringQuads[v][f] = quad((v - 1) * RING_FRAMES + f - 1, 2)
    end
end
for f = 1, PUDDLE_RING_FRAMES do
    puddleRingQuads[f] = quad(f - 1, 3)
end
for s = 1, PUDDLE_SHAPES do
    puddleQuads[s] = quad(s - 1, 4)
    puddleMaskQuads[s] = quad(s - 1, 5)
end

-- the vignette: black, more see-through towards the middle (a smooth gradient, stretched over the view)
local vignette
do
    local data = love.image.newImageData(64, 64)
    data:mapPixel(function(x, y)
        local dx, dy = (x + 0.5) / 32 - 1, (y + 0.5) / 32 - 1
        local d = math.sqrt(dx * dx + dy * dy) / math.sqrt(2)
        local t = math.max(0, math.min(1, (d - 0.35) / 0.65))
        return 0, 0, 0, t * t * (3 - 2 * t)
    end)
    vignette = love.graphics.newImage(data)
    vignette:setFilter("linear", "linear")
end

-- drawn into a stencil, only the solid pixels count
local maskShader = love.graphics.newShader([[
    vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
        if (Texel(tex, texture_coords).a < 0.5) discard;
        return vec4(1.0);
    }
]])

local airBatch = love.graphics.newSpriteBatch(image, 4096, "stream")    -- splashes and falling drops
local groundBatch = love.graphics.newSpriteBatch(image, 1024, "stream") -- puddles and rings

rain.on = false   -- is it raining (or starting to)?
rain.amount = 0   -- 0 = dry, 1 = full rain; follows rain.on over START_TIME / STOP_TIME
rain.light = 0    -- how far the light has changed (follows rain.amount, LIGHT_LAG behind)
rain.wet = 0      -- how far the puddles have formed (0 to 1)
local clock = 0
local drops, splashes, rings, puddleRings = {}, {}, {}, {}
local dropDebt, fineDebt = 0, 0
local surfaces, surfaceTimer = {}, 0 -- share of each kind of ground around the player (smoothed), see measureGround
local sources
local ground, pathGids = nil, {} -- the map's ground layer, and which of its tiles are (partly) dirt path
local puddles, puddleAt = {}, {} -- every puddle {x, y, shape}; puddleAt[cx][cy] = the puddle in that cell

local function random(range)
    return range[1] + math.random() * (range[2] - range[1])
end

-- the part of the map that is on screen
local function view()
    local cam = playerCamera.cam
    local x0, y0 = cam:worldCoords(0, 0)
    local x1, y1 = cam:worldCoords(love.graphics.getWidth(), love.graphics.getHeight())
    return x0, y0, x1, y1
end

function rain.set(on)
    rain.on = on and true or false
end

function rain.toggle()
    rain.set(not rain.on)
    return rain.on
end

-- the dirt path tiles, read from the map's terrain set (the "Dirt path" colour): "full" where all four corners
-- are dirt, "edge" where only some are. Maps without it get no puddles.
local function dirtTiles(map)
    local kinds = {}
    for _, tileset in ipairs(map.tilesets) do
        for _, set in ipairs(tileset.wangsets or {}) do
            local dirt
            for i, colour in ipairs(set.colors or {}) do
                if colour.name == "Dirt path" then
                    dirt = i
                end
            end
            if dirt then
                for _, wangtile in ipairs(set.wangtiles) do
                    local w = wangtile.wangid -- corners at 2, 4, 6, 8
                    local n = (w[2] == dirt and 1 or 0) + (w[4] == dirt and 1 or 0) + (w[6] == dirt and 1 or 0)
                        + (w[8] == dirt and 1 or 0)
                    if n > 0 then
                        kinds[tileset.firstgid + wangtile.tileid] = n == 4 and "full" or "edge"
                    end
                end
            end
        end
    end
    return kinds
end

-- the same puddles every time: picked and shaped from the cell's position
local function hash(cx, cy)
    return (cx * 73856 + cy * 19349 + cx * cy * 83) % 1000003
end

function rain.load(map)
    drops, splashes, rings, puddleRings = {}, {}, {}, {}
    puddles, puddleAt = {}, {}
    ground = map.layers["ground"]
    if not ground or ground.type ~= "tilelayer" then
        ground = nil
        return
    end
    pathGids = dirtTiles(map)
    for cy = 1, ground.height do
        for cx = 1, ground.width do
            local tile = ground.data[cy] and ground.data[cy][cx]
            if tile and pathGids[tile.gid] == "full" then
                local h = hash(cx, cy)
                if h % 1000 < PUDDLE_CHANCE * 1000 then
                    local p = {
                        x = (cx - 1) * CELL + 8 + (math.floor(h / 1000) % 3) - 1,
                        y = (cy - 1) * CELL + 8 + (math.floor(h / 3000) % 3) - 1,
                        shape = 1 + math.floor(h / 9000) % PUDDLE_SHAPES,
                    }
                    table.insert(puddles, p)
                    puddleAt[cx - 1] = puddleAt[cx - 1] or {}
                    puddleAt[cx - 1][cy - 1] = p
                end
            end
        end
    end
end

-- is the spot (map px) on the dirt path?
local function onPath(x, y)
    if not ground then
        return false
    end
    local row = ground.data[math.floor(y / CELL) + 1]
    local tile = row and row[math.floor(x / CELL) + 1]
    return tile ~= nil and pathGids[tile.gid] ~= nil
end

-- the puddle whose water is at the spot (map px), if any
local function puddleAtSpot(x, y)
    local cx, cy = math.floor(x / CELL), math.floor(y / CELL)
    local p = puddleAt[cx] and puddleAt[cx][cy]
    if not p then
        return nil
    end
    local px, py = math.floor(x) - (p.x - 8), math.floor(y) - (p.y - 8)
    if px < 0 or py < 0 or px >= CELL or py >= CELL then
        return nil
    end
    local _, _, _, a = sheetData:getPixel((p.shape - 1) * CELL + px, 5 * CELL + py)
    return a > 0.5 and p or nil
end

-- is there a puddle's water at the spot (map px)? (the footsteps splash in it)
function rain.puddleAt(x, y)
    return puddleAtSpot(x, y) ~= nil
end

-- how much rain falls at a spot right now: slow curtains of heavier rain drift across with the wind
local function curtain(x, y)
    return 0.55 + 0.45 * love.math.noise(x / 180 - clock * 0.35, y / 140, 1.7)
end

local function spawn(fine, x0, y0, x1, y1)
    if #drops >= MAX_DROPS then
        return
    end
    -- land anywhere a drop can be seen on its way down: it starts up and to the left of where it lands
    local gx = x0 - 2 + math.random() * (x1 - x0 + 4 + FALL_FROM[2] * SLANT)
    local gy = y0 - 2 + math.random() * (y1 - y0 + 4 + FALL_FROM[2])
    if math.random() > curtain(gx, gy) then
        return
    end
    local drop = { x = gx, y = gy, fine = fine }
    if fine then
        drop.speed = random(FALL_SPEED) * 0.8
        drop.z = random(FALL_FROM) * 0.8
        drop.quad = streakQuads[math.random(1, 3)]
        drop.alpha = 0.3 + math.random() * 0.25
    else
        local i = math.random(3, #STREAK_LENGTHS) -- longer streaks are nearer: faster and brighter
        local near = (i - 3) / (#STREAK_LENGTHS - 3)
        drop.speed = FALL_SPEED[1] + (FALL_SPEED[2] - FALL_SPEED[1]) * (0.5 * near + 0.5 * math.random())
        drop.z = random(FALL_FROM)
        drop.quad = streakQuads[i]
        drop.alpha = 0.5 + 0.4 * near + math.random() * 0.1
        drop.big = near > 0.7
    end
    drop.z0 = drop.z
    drops[#drops + 1] = drop
end

local function land(drop)
    if drop.fine then
        return
    end
    local x, y = math.floor(drop.x), math.floor(drop.y)
    if water.isWater(drop.x, drop.y) then
        rings[#rings + 1] = { x = x, y = y, t = 0, v = (drop.big and math.random() < 0.6) and 2 or 1 }
        return
    end
    if rain.wet > 0.3 and puddleAtSpot(x, y) then
        puddleRings[#puddleRings + 1] = { x = x, y = y, t = 0 }
        return
    end
    local v
    if onPath(x, y) then
        -- bare dirt: almost every drop splashes, mostly with a full crown
        if math.random() > 0.9 then
            return
        end
        v = math.random() < 0.8 and math.random(1, 2) or 3
    else
        -- grass hides many splashes, and the rest are mostly small
        if math.random() > 0.65 then
            return
        end
        v = math.random() < 0.45 and math.random(1, 2) or 3
    end
    splashes[#splashes + 1] = { x = x, y = y, t = 0, v = v, flip = math.random() < 0.5 and -1 or 1 }
end

-- what the rain falls on at map pixel x, y: the surface of one of the SOUNDS
local function surfaceAt(x, y)
    if water.isWater(x, y) then
        return "water"
    end
    return "grass" -- everything else (the dirt path too) for now
end

-- how much of the ground around the player is of each kind (shares adding up to 1); nearer ground counts more
local function measureGround()
    local px, py = player.x + 6, player.y - 6
    local total, shares = 0, {}
    for dx = -SURFACE_RADIUS, SURFACE_RADIUS, 16 do
        for dy = -SURFACE_RADIUS, SURFACE_RADIUS, 16 do
            local d = math.sqrt(dx * dx + dy * dy)
            if d <= SURFACE_RADIUS then
                local w = 1 - d / SURFACE_RADIUS
                local kind = surfaceAt(px + dx, py + dy)
                shares[kind] = (shares[kind] or 0) + w
                total = total + w
            end
        end
    end
    for kind, w in pairs(shares) do
        shares[kind] = w / total
    end
    return shares
end

local MUFFLED = { type = "lowpass", volume = 0.6, highgain = 0.2 }
-- inside a house (interiors.lua sets rain.indoors, 0 outside to 1 inside, following its fade): the rain is outside,
-- duller and quieter
local INDOORS = { volume = 0.55, highgain = 0.15 }
rain.indoors = 0
local muffled = nil -- which filter the sources have now

-- the pause menu muffles the rain, and so does being inside; a key for the filter (in steps, so it isn't set again
-- every frame) and the filter
local function filterNow()
    if game.esc == true then
        return "paused", MUFFLED
    end
    local k = math.floor((rain.indoors or 0) * 20 + 0.5) / 20
    if k <= 0 then
        return "none", nil
    end
    return k, { type = "lowpass", volume = 1 - (1 - INDOORS.volume) * k, highgain = 1 - (1 - INDOORS.highgain) * k }
end

-- not every sound driver can filter, so a failure is just ignored
local function setFilter(source, filter)
    pcall(function()
        if filter then
            source:setFilter(filter)
        else
            source:setFilter()
        end
    end)
end

local function updateSound()
    local a = rain.amount
    if a <= 0 then
        if sources then
            for _, s in pairs(sources) do
                s:stop()
            end
        end
        return
    end
    -- the rain close by comes in a little before the rain all around, and fades out a little after it. Between
    -- kinds of ground it crossfades at equal power (square roots of the shares), so the total stays the same.
    local close = a ^ 0.7
    local wanted = {}
    for name, sound in pairs(SOUNDS) do
        if sound.surface then
            wanted[name] = sound.volume * close * math.sqrt(surfaces[sound.surface] or 0)
        else
            wanted[name] = sound.volume * a * a
        end
    end
    if not sources then
        sources = {}
        for name, sound in pairs(SOUNDS) do
            if love.filesystem.getInfo(sound.file) then
                local s = love.audio.newSource(sound.file, "stream")
                s:setLooping(true)
                s:setVolume(0)
                sources[name] = s
            end
        end
    end
    local key, filter = filterNow()
    for name, s in pairs(sources) do
        if not s:isPlaying() then
            -- every shower starts somewhere else in the loops
            s:seek(math.random() * s:getDuration("seconds") * 0.95)
            setFilter(s, filter)
            s:play()
        elseif key ~= muffled then
            setFilter(s, filter)
        end
        s:setVolume(wanted[name])
    end
    muffled = key
end

local function age(list, life, dt)
    for i = #list, 1, -1 do
        local e = list[i]
        e.t = e.t + dt
        if e.t >= life then
            list[i] = list[#list]
            list[#list] = nil
        end
    end
end

function rain.update(dt)
    if game.esc then
        updateSound() -- the pause menu: the drops stand still, the sound plays on, muffled
        return
    end
    if rain.on then
        rain.amount = math.min(1, rain.amount + dt / START_TIME)
    else
        rain.amount = math.max(0, rain.amount - dt / STOP_TIME)
    end
    rain.light = rain.light + (rain.amount - rain.light) * math.min(1, dt / LIGHT_LAG)
    surfaceTimer = surfaceTimer - dt
    if surfaceTimer <= 0 and player and rain.amount > 0 then
        surfaceTimer = 0.25
        local target = measureGround()
        for _, sound in pairs(SOUNDS) do
            local kind = sound.surface
            if kind then
                local now, want = surfaces[kind], target[kind] or 0
                surfaces[kind] = now and now + (want - now) * 0.25 or want -- about a second to follow
            end
        end
    end
    updateSound()
    if rain.amount > 0.05 then
        rain.wet = math.min(1, rain.wet + dt * rain.amount / PUDDLE_FILL)
    else
        rain.wet = math.max(0, rain.wet - dt / PUDDLE_DRY)
    end
    clock = clock + dt
    local x0, y0, x1, y1 = view()
    local area = (x1 - x0 + FALL_FROM[2] * SLANT) * (y1 - y0 + FALL_FROM[2]) / 10000
    local gust = 0.8 + 0.4 * love.math.noise(clock * 0.12, 7.3)
    local density = rain.amount ^ 1.5 * gust / 0.775 -- 0.775: the curtains' average
    dropDebt = dropDebt + DROPS * area * density * dt
    fineDebt = fineDebt + FINE * area * density * dt
    while dropDebt >= 1 do
        dropDebt = dropDebt - 1
        spawn(false, x0, y0, x1, y1)
    end
    while fineDebt >= 1 do
        fineDebt = fineDebt - 1
        spawn(true, x0, y0, x1, y1)
    end
    for i = #drops, 1, -1 do
        local drop = drops[i]
        drop.z = drop.z - drop.speed * dt
        if drop.z <= 0 then
            land(drop)
            drops[i] = drops[#drops]
            drops[#drops] = nil
        end
    end
    age(splashes, SPLASH_FRAMES * SPLASH_TIME, dt)
    age(rings, RING_FRAMES * RING_TIME, dt)
    age(puddleRings, PUDDLE_RING_FRAMES * RING_TIME, dt)
end

-- puddles and rings, drawn with the ground (before trees, buildings and the player, which cover them)
function rain.drawGround()
    local x0, y0, x1, y1 = view()
    local shader = love.graphics.getShader() -- focus mode's grey; the stencils below reset it
    local w = rain.wet
    if w > 0.002 and #puddles > 0 then
        groundBatch:clear()
        for _, p in ipairs(puddles) do
            if p.x > x0 - CELL and p.x < x1 + CELL and p.y > y0 - CELL and p.y < y1 + CELL then
                groundBatch:add(puddleQuads[p.shape], p.x - 8, p.y - 8)
            end
        end
        love.graphics.setColor(1, 1, 1, w * w * (3 - 2 * w))
        love.graphics.draw(groundBatch)
        love.graphics.setColor(1, 1, 1, 1)
        if #puddleRings > 0 then
            -- the rings only show on the puddles' water
            love.graphics.stencil(function()
                love.graphics.setShader(maskShader)
                for _, p in ipairs(puddles) do
                    if p.x > x0 - CELL and p.x < x1 + CELL and p.y > y0 - CELL and p.y < y1 + CELL then
                        love.graphics.draw(image, puddleMaskQuads[p.shape], p.x - 8, p.y - 8)
                    end
                end
                love.graphics.setShader()
            end, "replace", 1)
            love.graphics.setShader(shader)
            love.graphics.setStencilTest("greater", 0)
            groundBatch:clear()
            for _, r in ipairs(puddleRings) do
                local f = math.min(PUDDLE_RING_FRAMES, 1 + math.floor(r.t / RING_TIME))
                groundBatch:add(puddleRingQuads[f], r.x - 8, r.y - 8)
            end
            love.graphics.setColor(1, 1, 1, 0.85)
            love.graphics.draw(groundBatch)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.setStencilTest()
        end
    end
    if #rings > 0 then
        groundBatch:clear()
        for _, r in ipairs(rings) do
            local f = math.min(RING_FRAMES, 1 + math.floor(r.t / RING_TIME))
            groundBatch:add(ringQuads[r.v][f], r.x - 8, r.y - 8)
        end
        water.clip(function()
            love.graphics.setShader(shader)
            love.graphics.draw(groundBatch)
        end, x0, y0, x1, y1)
        love.graphics.setShader(shader)
    end
end

-- the light, the splashes and the falling drops, over everything else in the world
function rain.draw()
    if rain.amount <= 0 and rain.light <= 0.002 and #splashes == 0 and #drops == 0 then
        return
    end
    local shader = love.graphics.getShader()
    love.graphics.setShader()
    local x0, y0, x1, y1 = view()
    local l = rain.light
    local look = rain.look
    if l > 0.002 then
        love.graphics.setBlendMode("multiply", "premultiplied")
        love.graphics.setColor(1 + (look.tint[1] - 1) * l, 1 + (look.tint[2] - 1) * l, 1 + (look.tint[3] - 1) * l, 1)
        love.graphics.rectangle("fill", x0 - 1, y0 - 1, x1 - x0 + 2, y1 - y0 + 2)
        love.graphics.setBlendMode("alpha")
        love.graphics.setColor(look.haze[1], look.haze[2], look.haze[3], look.haze[4] * l)
        love.graphics.rectangle("fill", x0 - 1, y0 - 1, x1 - x0 + 2, y1 - y0 + 2)
        if look.vignette > 0 then
            love.graphics.setColor(1, 1, 1, look.vignette * l)
            love.graphics.draw(vignette, x0, y0, 0, (x1 - x0) / 64, (y1 - y0) / 64)
        end
    end
    airBatch:clear()
    airBatch:setColor(1, 1, 1, 1)
    for _, s in ipairs(splashes) do
        local f = math.min(SPLASH_FRAMES, 1 + math.floor(s.t / SPLASH_TIME))
        if s.flip == 1 then
            airBatch:add(splashQuads[s.v][f], s.x - SPLASH_X, s.y - SPLASH_Y)
        else
            airBatch:add(splashQuads[s.v][f], s.x + SPLASH_X + 1, s.y - SPLASH_Y, 0, -1, 1)
        end
    end
    for _, drop in ipairs(drops) do
        local z = drop.z
        airBatch:setColor(1, 1, 1, drop.alpha * math.min(1, (drop.z0 - z) / 20 + 0.4)) -- fades in as it appears
        airBatch:add(drop.quad, math.floor(drop.x - z * SLANT) - STREAK_HEAD_X, math.floor(drop.y - z) - STREAK_HEAD_Y)
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(airBatch)
    love.graphics.setShader(shader)
end

-- for the debug overlay
function rain.status()
    local sound, ground = "", ""
    for _, name in ipairs(SOUND_NAMES) do
        local s = sources and sources[name]
        if s and s:isPlaying() then
            sound = sound .. string.format(" %s %.2f", name, s:getVolume())
        end
        local kind = SOUNDS[name].surface
        if kind then
            ground = ground .. string.format(" %s %d%%", kind, math.floor((surfaces[kind] or 0) * 100 + 0.5))
        end
    end
    return string.format("Rain: %s (%d%%), drops %d, splashes %d, rings %d, puddles %d%%, ground:%s, sound:%s",
        rain.on and "on" or "off", math.floor(rain.amount * 100 + 0.5), #drops, #splashes, #rings + #puddleRings,
        math.floor(rain.wet * 100 + 0.5), ground, sound == "" and " off" or sound)
end

return rain
