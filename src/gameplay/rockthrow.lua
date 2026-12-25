-- Throwing rocks with the stone's power. In the story the hero's stone can lift and move normal stone; later this is
-- the ult. For now only a dev key throws the nearest rock (objectsManager.throwNearestRock, T in keyboard.lua):
--   grip  the power takes hold: a cyan ring runs over the ground, the rock trembles, its outline and cracks light up
--   lift  it rises off the ground (the tufts and pebbles at its foot stay, the hollow it lay in shows), crumbs of
--         soil fall from it and loose pebbles float up with it
--   hold  it hangs there, pulls back a little and the power gathers into it (cyan motes fly in)
--   fly   a flash, a shockwave and a screen shake, then it is blasted away from the player, low and fast, with a
--         trail of afterimages and streaks
--   then  it lands, bounces once, skids to a stop in a cloud of dust and is a normal rock again (it can be thrown
--         again). It stops at anything solid (chips fly off) and sinks in water.
-- Cliffs: a rock knows the level of the ground under it (cliffs.levelAt) and its height above it. It flies off the
-- edges of the plateau it is on and falls to the ground below; a cliff only stops it from below, and only while it
-- flies lower than the cliff's top (see solid and relevel).
-- The rock's parts come from rocks_parts.png (rocks_build.py): per tile the stone alone (body), what stays on the
-- ground (tufts, pebbles), the hollow it leaves (scar) and its glow mask (cracks and pits), one row each.
-- Sound: assets/audio/rock_*.ogg (rock_sound.py), see play. Every sound comes from where it happens.
-- Everything here is cosmetic: nothing is hurt yet. Thrown rocks go back to their places when the map is loaded again.
local rockthrow = {}

local cliffs = require("src/gameplay/cliffs")

local RANGE = 160                 -- the furthest a rock can be from the player's feet (px)
-- per kind: how high it lifts (px), how fast it leaves (px/s), how heavy it feels (dust, shake)
-- and its sounds' pitch and loudness (a boulder deeper and louder, a small stone higher and softer)
local KINDS = {
    boulder = { lift = 14, speed = 640, weight = 1.0, pitch = 0.86, volume = 1.0 },
    rock_m  = { lift = 18, speed = 760, weight = 0.6, pitch = 1.0, volume = 0.8 },
    rock_s  = { lift = 22, speed = 880, weight = 0.35, pitch = 1.2, volume = 0.62 },
}
local GRIP_TIME, LIFT_TIME, HOLD_TIME = 0.22, 0.55, 0.32
local HIT_STOP = 0.06             -- the rock hangs still for a moment when it is blasted away (with the flash)
local FLASH = 0.08                -- seconds it flashes white then
local GHOST_LIFE = 0.16           -- its afterimages: one each time it moved GHOST_SPACING of its width, fading
local GHOST_SPACING = 0.6
local PULL_BACK = 3               -- px it pulls back towards the player while the power gathers
local DRAG = 2.6                  -- in the air the speed falls by e^(-DRAG t)
local GRAVITY = 380
local LAUNCH_UP = 40              -- px/s upwards when it leaves, so it flies a low arc
local BOUNCE = 0.28               -- of the landing speed it bounces back up with (only on a hard landing)
local FRICTION = 900              -- px/s^2 while it skids
local CELL, FOOT_Y = 48, 44       -- rocks.png cells; the rock's foot row in its cell
local SINK_TIME, SINK_DEPTH = 1.4, 34 -- in water it goes down this far (px, slowing) in this long (s), seen through
                                      -- the water, then fades in 0.4 s more
local STEP = 4                    -- px: it moves in steps no longer than this, so it never skips over a cliff's edge
local HARD_LANDING = 100          -- px/s down: a landing at least this hard bounces it
-- low walls and fences: a rock flying at least this high (px) passes over them
local LOW_WALLS = { stonewall = 15, fences = 12 }

local GLOW = { 110 / 255, 245 / 255, 1 }   -- the focus glow's cyan (the stone's power)
local SHADOW = { 38 / 255, 37 / 255, 37 / 255, 85 / 255 }
local DUST = { 0.80, 0.72, 0.58 }
local SOIL = { { 58 / 255, 44 / 255, 26 / 255 }, { 76 / 255, 58 / 255, 32 / 255 }, { 92 / 255, 71 / 255, 39 / 255 }, { 112 / 255, 88 / 255, 48 / 255 } }
local PEBBLES = { { 167 / 255, 167 / 255, 156 / 255 }, { 127 / 255, 127 / 255, 119 / 255 }, { 91 / 255, 91 / 255, 86 / 255 } }
local STONE = { { 0.60, 0.58, 0.53 }, { 0.47, 0.45, 0.40 }, { 0.35, 0.34, 0.31 }, { 0.75, 0.73, 0.67 } }
local SPRAY = { { 0.85, 0.95, 0.96 }, { 0.68, 0.86, 0.90 }, { 1, 1, 1 } }
-- leaves knocked off a tree: lighter than the crowns, so they show as they flutter down in front of them
local LEAVES = { { 0.62, 0.80, 0.34 }, { 0.50, 0.73, 0.29 }, { 0.70, 0.82, 0.42 }, { 0.36, 0.60, 0.24 } }

local DIRS = {
    down = { 0, 1 }, down_right = { 0.7071, 0.7071 }, right = { 1, 0 }, up_right = { 0.7071, -0.7071 },
    up = { 0, -1 }, up_left = { -0.7071, -0.7071 }, left = { -1, 0 }, down_left = { -0.7071, 0.7071 },
}

-- the sounds (assets/audio/rock_<file>.ogg, mono, built by rock_sound.py): how many variants each has, and how loud
-- it plays at most. charge must stay at pitch 1: it peaks HOLD_TIME after it starts, right at the launch. rip
-- tears free GRIP_TIME after it starts, so it is only pitched by the square root of the kind's pitch (a boulder's
-- break comes 0.017 s late, a small stone's 0.02 s early).
local SOUNDS = {
    rip = { files = { "rip" }, volume = 0.9 },        -- the grip starts: the ground strains, it tears free as it lifts
    charge = { files = { "charge" }, volume = 0.9 },  -- the hold starts: the power gathers
    launch = { files = { "launch" }, volume = 1.0 },  -- the blast
    land = { files = { "land1", "land2", "land3" }, volume = 0.85 }, -- a hard landing (it bounces)
    skid = { files = { "skid" }, volume = 0.9 },      -- a soft landing, skidding through the grass
    stone = { files = { "stone" }, volume = 0.9 },    -- it strikes a cliff, a wall, a building, a rock
    wood = { files = { "wood" }, volume = 0.9 },      -- it strikes a tree
    plank = { files = { "plank" }, volume = 0.9 },    -- it strikes planks: a fence, a barrel, a crate, a cart, a stall
    soft = { files = { "soft" }, volume = 0.9 },      -- it strikes something soft: hay, a bush, sacks
    splash = { files = { "splash" }, volume = 0.9 },  -- it falls into water
    buzz = { files = { "buzz" }, volume = 0.9 },      -- (the chase) Kane's own stone shaking in his pouch
}
-- What the things on the map are made of, for the sound a rock makes striking them: whole tilesets, else by the name
-- of the collision box (the names in the tilesets). Everything else is stone (cliffs, walls, buildings, rocks).
local TILESET_STUFF = { trees = "wood", sketch_fences = "plank", sketch_ropebridge = "plank", sketch_footbridge = "plank",
    sketch_pier = "plank" }
local BOX_STUFF = {
    barrel = "plank", bench = "plank", cart = "plank", crate = "plank", crates = "plank", lumber = "plank", post = "plank",
    stall = "plank", wood = "plank", line = "plank", trough = "plank", wheel = "plank", wheelbarrow = "plank",
    ["flower box"] = "plank", ["porch post left"] = "plank", ["porch post right"] = "plank",
    bush = "soft", hay = "soft", sacks = "soft", bed = "soft",
}
local HEAR = 420 -- px from the player where a sound is half as loud (it never goes quite silent on screen)
-- all of them together: at 0.5 the blast is about 18 dB louder than the rain (a boom, not a fright). Turn this up or
-- down to taste
local VOLUME = 0.5

local partsImage, partsQuads, smokeImage, smokeQuads, silhouette, sounds
local stuff, stuffMap -- what each collision box is made of (by its properties table, which its collider shares), per map
local rocks = {}   -- rocks being thrown (grip ... skid, sink)
local beds = {}    -- what lifted rocks left on the ground: tufts, pebbles, the hollow
local resting = {} -- thrown rocks lying somewhere new: their shadow is drawn here, the rest by objects.lua
local fx = {}      -- dust, bits (crumbs, pebbles, chips, spray, leaves), rings, sparks, motes

-- set by objects.lua: puts a rock that came to rest back with the trees, buildings and props
rockthrow.onRest = nil

function rockthrow.load()
    if not partsImage then
        partsImage = love.graphics.newImage("assets/textures/world/rocks_parts.png")
        partsQuads = {}
        local w, h = partsImage:getDimensions()
        for tile = 0, w / CELL - 1 do
            partsQuads[tile] = {}
            for row, name in ipairs({ "body", "ground", "scar", "glow" }) do
                partsQuads[tile][name] = love.graphics.newQuad(tile * CELL, (row - 1) * CELL, CELL, CELL, w, h)
            end
        end
        smokeImage = love.graphics.newImage("assets/textures/world/structures/house/smoke.png")
        smokeQuads = {}
        for i = 0, smokeImage:getWidth() / 8 - 1 do
            smokeQuads[i + 1] = love.graphics.newQuad(i * 8, 0, 8, 8, smokeImage:getDimensions())
        end
        sounds = {}
        for name, sound in pairs(SOUNDS) do
            sounds[name] = {}
            for i, file in ipairs(sound.files) do
                sounds[name][i] = love.audio.newSource("assets/audio/rock_" .. file .. ".ogg", "static")
            end
        end
        -- draws a sprite as one flat colour (its alpha kept): the glow outline, the afterimages, the flash
        silhouette = love.graphics.newShader([[
            vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
                return vec4(color.rgb, color.a * Texel(tex, tc).a);
            }
        ]])
    end
    rocks, beds, resting, fx = {}, {}, {}, {}
end

function rockthrow.canThrow(kind)
    return KINDS[kind] ~= nil
end

rockthrow.RANGE = RANGE

-- ------------------------------------------------------------------ helpers
local function rand(a, b)
    return a + math.random() * (b - a)
end

local function pick(list)
    return list[math.random(#list)]
end

local function ease(p)       -- smooth start and end
    return p * p * (3 - 2 * p)
end

local function easeOutBack(p) -- fast, past the goal a little, settles back
    local c1 = 1.2
    local c3 = c1 + 1
    return 1 + c3 * (p - 1) ^ 3 + c1 * (p - 1) ^ 2
end

local function shake(amount)
    if playerCamera then
        playerCamera.shaker = math.max(playerCamera.shaker, amount)
    end
end

-- the world's look again (focus mode's shader, or none) after drawing something in colour
local function worldLook()
    love.graphics.setShader()
    require("src/gameplay/focusview").resume()
end

local function isWater(x, y)
    return require("src/gameplay/water").isWater(x, y)
end

-- a 1 px ring on whole map pixels
local function pixelRing(cx, cy, rx, ry)
    local n = math.max(12, math.floor((rx + ry) * 3))
    local seen = {}
    for i = 0, n - 1 do
        local a = i / n * 2 * math.pi
        local x = math.floor(cx + math.cos(a) * rx + 0.5)
        local y = math.floor(cy + math.sin(a) * ry + 0.5)
        local key = x * 65536 + y
        if not seen[key] then
            seen[key] = true
            love.graphics.rectangle("fill", x, y, 1, 1)
        end
    end
end

-- a 1 px line on whole map pixels
local function pixelLine(x0, y0, x1, y1)
    x0, y0, x1, y1 = math.floor(x0 + 0.5), math.floor(y0 + 0.5), math.floor(x1 + 0.5), math.floor(y1 + 0.5)
    local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
    for i = 0, n do
        local t = n == 0 and 0 or i / n
        love.graphics.rectangle("fill", math.floor(x0 + (x1 - x0) * t + 0.5), math.floor(y0 + (y1 - y0) * t + 0.5), 1, 1)
    end
end

-- the rock's shadow, the same ellipse rocks_build.py drew, scaled by k round its middle (row spans, cached)
local spanCache = {}
local function shadowSpans(e, k)
    local key = e[1] .. "," .. e[2] .. "," .. e[3] .. "," .. e[4] .. "," .. k
    if spanCache[key] then
        return spanCache[key]
    end
    local cx, cy, rx, ry = e[1], e[2], e[3] * k, math.max(1.2, e[4] * k)
    local spans = {}
    for y = math.floor(cy - ry) - 1, math.floor(cy + ry) + 1 do
        local x0, x1
        for x = math.floor(cx - rx) - 1, math.floor(cx + rx) + 1 do
            if ((x + 0.5 - cx) / rx) ^ 2 + ((y + 0.5 - cy) / ry) ^ 2 <= 1 then
                x0 = x0 or x
                x1 = x
            end
        end
        if x0 then
            spans[#spans + 1] = { y, x0, x1 - x0 + 1 }
        end
    end
    spanCache[key] = spans
    return spans
end

local function drawShadow(entry, x, y, k, alpha)
    if not entry.shadow then
        return
    end
    k = math.floor(k * 20 + 0.5) / 20
    love.graphics.setColor(SHADOW[1], SHADOW[2], SHADOW[3], SHADOW[4] * alpha)
    for _, s in ipairs(shadowSpans(entry.shadow, k)) do
        love.graphics.rectangle("fill", x + s[2], y + s[1], s[3], 1)
    end
end

-- the middle of the rock's footprint (its collision box) on the ground
local function footCentre(r)
    local b = r.entry.box
    return r.x + b.x + b.w / 2, r.y + b.y + b.h / 2
end

-- Plays a sound where (x, y) is on the map: quieter further from the player, panned to the side it is on (a mono
-- source placed round the listener: in front of him, turned towards that side). volume 0..1 of the sound's own
-- loudness, pitch 1 = as built (a little random each time, so no two sound quite the same).
local function play(name, x, y, volume, pitch)
    if not sounds or not player then
        return
    end
    local list = sounds[name]
    local source = list[love.math.random(#list)]:clone()
    local dx, dy = x - (player.x + 6), y - player.y
    local near = 1 / (1 + (dx * dx + dy * dy) / (HEAR * HEAR))
    local pan = math.max(-1, math.min(1, dx / 320)) * 0.7
    source:setRelative(true)
    source:setPosition(pan, 0, -math.sqrt(1 - pan * pan))
    source:setVolume(math.max(0, math.min(1, VOLUME * SOUNDS[name].volume * volume * near)))
    if pitch ~= 1 then
        pitch = pitch * (1 + (love.math.random() - 0.5) * 0.06)
    end
    source:setPitch(pitch)
    source:play()
end

-- what a collider on the map is made of: "wood" (a tree), "plank", "soft" or "stone"
local function stuffOf(other)
    if stuffMap ~= currentWorld then
        stuff, stuffMap = {}, currentWorld
        for _, tileset in ipairs(currentWorld.tilesets) do
            for _, tile in ipairs(tileset.tiles or {}) do
                for _, object in ipairs(tile.objectGroup and tile.objectGroup.objects or {}) do
                    local kind = TILESET_STUFF[tileset.name] or BOX_STUFF[object.name]
                    if kind and object.properties then
                        stuff[object.properties] = kind
                    end
                end
            end
        end
    end
    return stuff[other.properties] or "stone"
end

-- ------------------------------------------------------------------ effects
local function dust(x, y, vx, vy, life, size)
    fx[#fx + 1] = { kind = "dust", x = x, y = y, z = rand(0, 2), vx = vx, vy = vy, rise = rand(4, 10),
        age = 0, life = life or rand(0.45, 0.8), size = size or 0 }
end

local function bit(x, y, z, vx, vy, vz, colour, life, opts)
    local b = { kind = "bit", x = x, y = y, z = z, vx = vx, vy = vy, vz = vz, colour = colour, age = 0,
        life = life or rand(0.6, 1.0), gravity = GRAVITY }
    for k, v in pairs(opts or {}) do
        b[k] = v
    end
    fx[#fx + 1] = b
    return b
end

local function ring(x, y, r0, r1, ratio, life, colour, alpha, delay)
    fx[#fx + 1] = { kind = "ring", x = x, y = y, r0 = r0, r1 = r1, ratio = ratio, age = -(delay or 0), life = life,
        colour = colour, alpha = alpha or 1 }
end

-- streaks of air behind a flying rock (drawn with it, so a tree in front covers them too)
local function streak(r, x, y, dx, dy, length)
    r.streaks[#r.streaks + 1] = { x = x, y = y, dx = dx, dy = dy, length = length, age = 0, life = rand(0.1, 0.16) }
end

-- a small white spark where it struck something
local function star(x, y)
    fx[#fx + 1] = { kind = "star", x = x, y = y, age = 0, life = 0.13 }
end

local function chips(x, y, z, n, dirx, diry, speed)
    for _ = 1, n do
        local a = math.atan2(diry, dirx) + rand(-1.6, 1.6)
        local s = rand(0.3, 1) * speed
        bit(x, y, z, math.cos(a) * s, math.sin(a) * s, rand(50, 130), pick(STONE), rand(0.6, 1.1), { bounce = 0.3 })
    end
end

-- something falls into the water at (cx, cy): rings, spray, a shake and the sound. w: its width, (vx, vy): how fast it
-- went (the spray goes along a little), weight 0..1, volume and pitch of the sound
local function splash(cx, cy, w, vx, vy, weight, volume, pitch)
    ring(cx, cy, w / 2, w / 2 + 20, 0.5, 0.55, SPRAY[1], 0.9)
    ring(cx, cy, w / 2, w / 2 + 12, 0.5, 0.5, SPRAY[2], 0.7, 0.18)
    for _ = 1, 10 + math.floor(10 * weight) do
        local a = rand(0, math.pi * 2)
        local s = rand(20, 80)
        bit(cx + math.cos(a) * w / 3, cy, rand(0, 3), math.cos(a) * s + vx * 0.15, math.sin(a) * s * 0.5 + vy * 0.15,
            rand(60, 150), pick(SPRAY), 2, { splash = true })
    end
    shake(0.1 + 0.15 * weight)
    play("splash", cx, cy, volume, pitch)
end

-- for scenes (chase.lua): the same dust, bits, rings, sparks, splashes, shakes and sounds the throws use
rockthrow.fx = { dust = dust, bit = bit, ring = ring, star = star, chips = chips, splash = splash, shake = shake,
    play = play, rand = rand, pick = pick, STONE = STONE, SOIL = SOIL, PEBBLES = PEBBLES, GLOW = GLOW }

-- ------------------------------------------------------------------ throwing
-- entry: a rock's entry from objectsManager.trees (already taken out of that list). opts (a scene's throw, chase.lua;
-- nil = the dev key's, away from the player): from = {x, y} who throws it (the blast leaves away from there), target =
-- {x, y} where its foot lands (in a high arc), time = its flight time to there (s), hold = seconds it hangs longer
-- before the blast, onLand = function(r, x, y) on its first landing.
function rockthrow.start(entry, opts)
    local kind = KINDS[entry.rock]
    local r = { entry = entry, kind = kind, phase = "grip", t = 0, x = entry.x, y = entry.y, z = 0,
        vx = 0, vy = 0, vz = 0, glow = 0, flash = 0, ghosts = {}, streaks = {}, floaters = {}, dust = 0, landed = 0,
        opts = opts or {} }
    entry.baseY = entry.y + entry.box.y + entry.box.h
    r.item = entry.item
    -- what stays where it lay (only where it has always lain: a rock thrown before left its hollow behind already)
    if not entry.thrown then
        r.bed = { tile = entry.tile, x = entry.x, y = entry.y, scar = 0 }
        beds[#beds + 1] = r.bed
    else
        for i, e in ipairs(resting) do
            if e == entry then
                table.remove(resting, i)
                break
            end
        end
    end
    local cx, cy = footCentre(r)
    r.level = cliffs.levelAt(cx, cy)
    -- a rock lying right on a cliff's edge, its foot a little way down the face (like the one on the hills' south
    -- edge), is up on top: its place on the ground moves up onto the top and its height up by as much (zBase), so it
    -- is drawn where it lay
    r.zBase = 0
    local edge = r.level + 1
    if cliffs.stateAt(edge, cx, cy) == "face" and cliffs.stateAt(edge, cx, cy - cliffs.HEIGHT / 2) == "top" then
        local d = 1
        while cliffs.stateAt(edge, cx, cy - d) == "face" do
            d = d + 1
        end
        r.level, r.y, r.z, r.zBase = edge, r.y - d, d, d
        cy = cy - d
        if r.item and world:hasItem(r.item) then
            r.item.y = r.item.y - d
            world:update(r.item, r.item.x, r.item.y)
        end
    end
    ring(cx, cy, entry.box.w / 2 + 1, entry.box.w / 2 + 16, 0.45, 0.45, GLOW, 0.85)
    -- the ground strains while it trembles and it tears free as it lifts; a rock thrown before only lay on the grass
    play("rip", cx, cy, kind.volume * (r.bed and 1 or 0.6), math.sqrt(kind.pitch))
    for side = -1, 1, 2 do
        dust(cx + side * (entry.box.w / 2), cy + 1, side * rand(6, 12), rand(-2, 2), rand(0.4, 0.6))
    end
    rocks[#rocks + 1] = r
    return r -- its phase says how far it is ("grip", "lift", "hold", "fly", "skid", "sink", "done")
end

local function startLift(r)
    local cx, cy = footCentre(r)
    local w = r.entry.box.w
    ring(cx, cy, w / 2 + 2, w / 2 + 22, 0.45, 0.55, GLOW, 0.5)
    for i = 1, 4 do
        local a = (i - 0.5) / 4 * math.pi * 2
        dust(cx + math.cos(a) * w / 2, cy + math.sin(a) * 2, math.cos(a) * rand(14, 26), math.sin(a) * rand(4, 8))
    end
    -- loose pebbles round its foot float up with it
    for _ = 1, 3 + math.floor(3 * r.kind.weight) do
        local px, py = cx + rand(-w / 2 - 5, w / 2 + 5), cy + rand(0, 4)
        r.floaters[#r.floaters + 1] = bit(px, py, 0, 0, 0, 0, pick(PEBBLES), 99,
            { hover = rand(3, 9), phase = rand(0, 6.28), held = true, level = r.level })
    end
end

local function launch(r)
    local cx, cy = footCentre(r)
    local o = r.opts
    local px, py = player.x + 6, player.y + 1
    if o.from then
        px, py = o.from[1], o.from[2]
    end
    local dx, dy = cx - px, cy - py
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 4 then
        local v = DIRS[player.dir] or DIRS.down
        dx, dy, d = v[1], v[2], 1
    end
    dx, dy = dx / d, dy / d
    if o.target then
        -- at a target: the speed that covers the distance in the flight time with the air's drag, and the climb that
        -- brings it down from where it hangs right then
        local tx, ty = o.target[1] - cx, o.target[2] - cy
        local D = math.max(1, math.sqrt(tx * tx + ty * ty))
        local T = o.time or 0.6
        dx, dy = tx / D, ty / D
        local speed = D * DRAG / (1 - math.exp(-DRAG * T))
        r.vx, r.vy, r.vz = dx * speed, dy * speed, (GRAVITY * T * T / 2 - r.z) / T
    else
        r.vx, r.vy, r.vz = dx * r.kind.speed, dy * r.kind.speed, LAUNCH_UP
    end
    r.dirx, r.diry = dx, dy
    r.phase = "fly"
    r.t = 0
    r.stop = HIT_STOP
    r.flash = FLASH
    local w = r.entry.box.w
    -- the blast: a shockwave over the ground, a quick white burst round the rock, dust thrown out all round
    ring(cx, cy, w / 2, w / 2 + 44, 0.5, 0.32, GLOW, 1)
    ring(cx, cy - r.z - 6, 2, 16 + w / 2, 0.8, 0.16, { 1, 1, 1 }, 0.9)
    for i = 1, 8 do
        local a = (i - 0.5) / 8 * math.pi * 2
        dust(cx + math.cos(a) * w / 2, cy + math.sin(a) * 3, math.cos(a) * rand(40, 70) - dx * 20,
            math.sin(a) * rand(18, 30) - dy * 20, rand(0.45, 0.7))
    end
    -- the push comes from the player: a faint pulse at his feet
    ring(px, py, 3, 14, 0.45, 0.3, GLOW, 0.45)
    -- the floating pebbles are blown away with it
    for _, b in ipairs(r.floaters) do
        b.held, b.hover = nil, nil
        b.vx, b.vy, b.vz = dx * rand(120, 240) + rand(-30, 30), dy * rand(120, 240) + rand(-30, 30), rand(20, 70)
        b.life, b.age, b.bounce = rand(0.7, 1.1), 0, 0.3
    end
    r.floaters = {}
    shake(0.3 + 0.3 * r.kind.weight)
    play("launch", cx, cy, 0.75 + 0.25 * r.kind.volume, r.kind.pitch)
end

local function sink(r)
    r.phase = "sink"
    r.t = 0
    r.z, r.vz = 0, 0
    local cx, cy = footCentre(r)
    splash(cx, cy, r.entry.box.w, r.vx, r.vy, r.kind.weight, r.kind.volume, r.kind.pitch)
    r.vx, r.vy = 0, 0
end

-- the rock is still: it is a normal rock again where it lies
local function rest(r)
    r.phase = "done"
    local e = r.entry
    e.x, e.y = math.floor(r.x + 0.5), math.floor(r.y + 0.5)
    e.baseY = e.y + e.box.y + e.box.h
    e.image, e.quad = partsImage, partsQuads[e.tile].body
    e.thrown = true
    e.alpha = 1
    if r.item then
        r.item.x, r.item.y = e.x + e.box.x, e.y + e.box.y
        world:update(r.item, r.item.x, r.item.y)
    end
    resting[#resting + 1] = e
    if rockthrow.onRest then
        rockthrow.onRest(e)
    end
end

-- gone into the water: away from the world for good (until the map is loaded again)
local function sunk(r)
    r.phase = "done"
    if r.item then
        if world:hasItem(r.item) then
            world:remove(r.item)
        end
        local list = currentWorld.bump_collidables or {}
        for i = #list, 1, -1 do
            if list[i] == r.item then
                table.remove(list, i)
            end
        end
    end
    local cx, cy = footCentre(r)
    ring(cx, cy, 2, 9, 0.5, 0.5, SPRAY[2], 0.6)
    ring(cx + 2, cy, 1, 6, 0.5, 0.45, SPRAY[1], 0.5, 0.35)
end

-- a scene's shortcut (chase.lua, a retry that starts after a throw): the rock lies at (x, y) (its tile's top-left) as if
-- it had been thrown there, its hollow left where it lay. entry: as for rockthrow.start
function rockthrow.place(entry, x, y)
    if not entry.thrown then
        beds[#beds + 1] = { tile = entry.tile, x = entry.x, y = entry.y, scar = 1 }
    end
    rest({ entry = entry, x = x, y = y, item = entry.item })
end

-- What stops a rock: only what is solid on the map (not the player or the enemies, it has no effect on them yet). A
-- cliff (a collision box of a tile on the layer of level N) stops it only from below: while it is on lower ground and
-- flies lower than that cliff's top, (N - its level) * HEIGHT. So a rock on a plateau flies off all its edges, and a
-- rock high enough flies over a lower plateau. The low walls and fences only stop what flies lower than they are high.
-- What it already overlaps when a step starts never stops it (it fell next to a wall or dropped onto a cliff's
-- foot), so it can't get stuck in it.
local moving = { level = 0, z = 0, inside = {} }

local function solid(item, other)
    if type(other) ~= "table" or other.layer == nil or other.properties == nil or moving.inside[other] then
        return nil
    end
    local name = other.layer.name
    local level = cliffs.levelOf(name)
    if level then
        if moving.level >= level or moving.z >= (level - moving.level) * cliffs.HEIGHT then
            return nil
        end
    elseif LOW_WALLS[name] and moving.z >= LOW_WALLS[name] then
        return nil
    end
    return "touch"
end

-- a few crumbs of soil and pebbles go over the edge with a rock that slid off it (x, y on the ground below)
local function edgeCrumbs(r, x, y, z, edgeY)
    local w = r.entry.box.w
    for _ = 1, 3 + math.floor(4 * r.kind.weight) do
        bit(x + rand(-w / 2, w / 2), y + rand(-1, 1), z + rand(0, 3), r.vx * rand(0.2, 0.5) + rand(-6, 6),
            r.vy * rand(0.2, 0.5) + rand(-3, 3), rand(0, 20), pick(rand(0, 1) < 0.6 and SOIL or PEBBLES), rand(0.9, 1.3),
            { bounce = 0.25 })
    end
    dust(x, edgeY, r.vx * 0.1, r.vy * 0.05 - 4, rand(0.4, 0.6))
end

-- After a step: did the rock go over an edge of its ground, or up onto higher ground? The map draws higher ground
-- shifted up by its height, so over a south face or a side edge, the ground right under the rock is HEIGHT further down
-- the map one level lower: its position on the ground moves down by HEIGHT and its height above the ground goes up by
-- as much, and it is drawn exactly where it was. Its shadow drops onto the low ground and it falls the whole drop.
-- Over a north edge (a face we never see, which the map leaves out) only its level changes. Flying high enough over a
-- lower plateau's face or side it goes up onto it the same way, and a rock that slid up the stairs is on the higher
-- level once it is on the top. px, py: the middle of its footprint before the step.
local function relevel(r, px, py)
    local H = cliffs.HEIGHT
    local b = r.entry.box
    local cx, cy = footCentre(r)
    local level, y0 = r.level, r.y
    if level > 0 and cliffs.stateAt(level, cx, cy) ~= "top" then
        local north = cy < py and cliffs.stateAt(level, cx, py) == "top"
        if north then
            r.level = math.min(level - 1, cliffs.levelAt(cx, cy))
        else
            local low = r.z < 3
            repeat
                r.level = r.level - 1
                r.y, r.z, cy = r.y + H, r.z + H, cy + H
            until r.level == 0 or cliffs.stateAt(r.level, cx, cy) == "top"
            if low then
                edgeCrumbs(r, cx, cy, r.z, py)
            end
        end
        if r.phase == "skid" then
            r.phase, r.vz = "fly", 0
        end
    end
    while r.z >= H and cliffs.stateAt(r.level + 1, cx, cy - H) == "top" do
        r.level = r.level + 1
        r.y, r.z, cy = r.y - H, r.z - H, cy - H
    end
    while r.z < H and cliffs.stateAt(r.level + 1, cx, cy) == "top" do
        r.level = r.level + 1
    end
    if r.y ~= y0 and r.item and world:hasItem(r.item) then
        r.item.x, r.item.y = r.x + b.x, r.y + b.y
        world:update(r.item, r.item.x, r.item.y)
    end
end

-- the map items a rock's collision box overlaps now
local function overlapping(item)
    local set = {}
    local x, y, w, h = world:getRect(item)
    local items, n = world:queryRect(x, y, w, h)
    for i = 1, n do
        set[items[i]] = true
    end
    return set
end

-- move the rock over the ground, in short steps; the collision when it hit something (or the map's edge)
local function move(r, dt)
    local b = r.entry.box
    local mapW = currentWorld.width * currentWorld.tilewidth
    local mapH = currentWorld.height * currentWorld.tileheight
    local steps = math.max(1, math.ceil(math.max(math.abs(r.vx), math.abs(r.vy)) * dt / STEP))
    local step = dt / steps
    for _ = 1, steps do
        local px, py = footCentre(r)
        local wx, wy = r.x + b.x + r.vx * step, r.y + b.y + r.vy * step
        local gx, gy = math.max(0, math.min(mapW - b.w, wx)), math.max(0, math.min(mapH - b.h, wy))
        local ax, ay, cols, len = gx, gy, nil, 0
        if r.item and world:hasItem(r.item) then
            moving.level, moving.z, moving.inside = r.level, r.z, overlapping(r.item)
            ax, ay, cols, len = world:move(r.item, gx, gy, solid)
            r.item.x, r.item.y = ax, ay
        end
        r.x, r.y = ax - b.x, ay - b.y
        relevel(r, px, py)
        r.entry.baseY = r.y + b.y + b.h
        if len > 0 then
            return cols[1]
        end
        if gx ~= wx or gy ~= wy then
            local nx = gx == wx and 0 or (wx < gx and 1 or -1)
            local ny = gy == wy and 0 or (wy < gy and 1 or -1)
            return { normal = { x = nx, y = ny } }
        end
    end
end

-- it hit something solid: chips fly, it bounces back a little and drops
local function hit(r, col)
    local speed = math.sqrt(r.vx * r.vx + r.vy * r.vy)
    local nx, ny = col.normal.x, col.normal.y
    if nx ~= 0 then
        r.vx = -r.vx * 0.22
    end
    if ny ~= 0 then
        r.vy = -r.vy * 0.22
    end
    if speed > 60 then
        local cx, cy = footCentre(r)
        local hx, hy = cx - nx * r.entry.box.w / 2, cy - ny * r.entry.box.h / 2
        local hard = math.min(1, speed / 600)
        chips(hx, hy, r.z + 6, math.floor(4 + 8 * hard), nx, ny, 50 + speed * 0.2)
        star(hx, hy - r.z - 6)
        for _ = 1, 3 + math.floor(3 * hard) do
            dust(hx + rand(-3, 3), hy + rand(-1, 2), nx * rand(10, 30) + rand(-10, 10), ny * rand(5, 15) + rand(-5, 5))
        end
        -- a tree it struck drops some leaves
        local other = col.other
        if type(other) == "table" and other.layer and other.layer.name == "trees" then
            for _ = 1, 4 + math.floor(8 * hard) do
                bit(hx + rand(-22, 22), hy + rand(-6, 2), rand(28, 70), rand(-8, 8), rand(-3, 3), rand(-4, 8), pick(LEAVES),
                    rand(2.2, 2.9), { gravity = 34, sway = rand(0, 6.28), leaf = true })
            end
        end
        shake(math.min(0.7, 0.15 + speed / 900 * (0.4 + 0.6 * r.kind.weight)))
        -- the map's edge has nothing to strike (no sound)
        if type(other) == "table" then
            play(stuffOf(other), hx, hy, r.kind.volume * math.min(1, 0.35 + speed / 600), r.kind.pitch)
        end
    end
end

local function land(r)
    local cx, cy = footCentre(r)
    if isWater(cx, cy) then
        sink(r)
        return
    end
    local w = r.entry.box.w
    local down = -r.vz
    r.z = 0
    r.landed = r.landed + 1
    if r.landed == 1 and r.opts.onLand then
        r.opts.onLand(r, cx, cy)
    end
    if down > HARD_LANDING then
        -- how hard: about 1 for the landing after a throw, more after a fall off a cliff
        local hard = math.min(2, down / 130)
        r.vz = down * BOUNCE
        r.vx, r.vy = r.vx * 0.55, r.vy * 0.55
        for _ = 1, math.floor((3 + 6 * r.kind.weight) * hard) do
            local a = rand(0, math.pi * 2)
            dust(cx + math.cos(a) * w / 2, cy + math.sin(a) * 2, (math.cos(a) * rand(15, 35)) * hard + r.vx * 0.15,
                math.sin(a) * rand(6, 12) * hard + r.vy * 0.15, rand(0.5, 0.85), (r.kind.weight > 0.8 or hard > 1.3) and 1 or 0)
        end
        chips(cx, cy, 2, math.floor((2 + 3 * r.kind.weight) * hard), r.dirx, r.diry, 90 * hard)
        shake(math.min(0.8, (0.12 + 0.3 * r.kind.weight) * hard))
        play("land", cx, cy, r.kind.volume * math.min(1, 0.7 * hard), r.kind.pitch * (1.05 - 0.05 * hard))
    else
        r.vz = 0
        r.phase = "skid"
        local speed = math.sqrt(r.vx * r.vx + r.vy * r.vy)
        play("skid", cx, cy, r.kind.volume * math.min(1, 0.3 + speed / 250), r.kind.pitch)
        for side = -1, 1, 2 do
            dust(cx + side * w / 2, cy, side * rand(10, 20), rand(-3, 3))
        end
    end
end

-- ------------------------------------------------------------------ update
local function age(list, dt)
    for i = #list, 1, -1 do
        list[i].age = list[i].age + dt
        if list[i].age >= (list[i].life or GHOST_LIFE) then
            table.remove(list, i)
        end
    end
end

local function updateRock(r, dt)
    r.t = r.t + dt
    r.flash = math.max(0, r.flash - dt)
    age(r.ghosts, dt)
    age(r.streaks, dt)
    local cx, cy = footCentre(r)
    if r.phase == "grip" then
        r.glow = math.min(1, r.t / GRIP_TIME)
        if r.t >= GRIP_TIME then
            r.phase, r.t = "lift", 0
            startLift(r)
        end
    elseif r.phase == "lift" then
        local time = LIFT_TIME + 0.15 * r.kind.weight
        local p = math.min(1, r.t / time)
        r.z = r.zBase + r.kind.lift * easeOutBack(p)
        if r.bed then
            r.bed.scar = math.min(1, (r.z - r.zBase) / 4)
        end
        -- crumbs of soil fall from its underside
        r.dust = r.dust + dt * (10 + 12 * r.kind.weight)
        while r.dust >= 1 do
            r.dust = r.dust - 1
            bit(cx + rand(-r.entry.box.w / 2, r.entry.box.w / 2), cy + rand(-1, 1), math.max(0, r.z - 1), rand(-4, 4), rand(-2, 2), 0,
                pick(SOIL), rand(0.5, 0.9), { bounce = 0 })
        end
        if p >= 1 then
            r.phase, r.t = "hold", 0
            play("charge", cx, cy, 0.7 + 0.3 * r.kind.volume, 1)
        end
    elseif r.phase == "hold" then
        r.z = r.zBase + r.kind.lift + math.sin(r.t * 11) * 0.8
        -- the power gathers: motes fly into the rock from all round
        r.dust = r.dust + dt * 44
        while r.dust >= 1 do
            r.dust = r.dust - 1
            local a = rand(0, math.pi * 2)
            local d = rand(16, 30)
            fx[#fx + 1] = { kind = "mote", rock = r, a = a, d = d, d0 = d, age = 0, life = rand(0.18, 0.28) }
        end
        if r.t >= HOLD_TIME + (r.opts.hold or 0) then
            launch(r)
        end
    elseif r.phase == "fly" or r.phase == "skid" then
        if r.stop and r.stop > 0 then
            r.stop = r.stop - dt
            return
        end
        r.glow = math.max(0, r.glow - dt / 0.35)
        if r.phase == "fly" then
            local drag = math.exp(-DRAG * dt)
            r.vx, r.vy = r.vx * drag, r.vy * drag
        else
            local speed = math.sqrt(r.vx * r.vx + r.vy * r.vy)
            local slower = math.max(0, speed - FRICTION * dt)
            if speed > 0 then
                r.vx, r.vy = r.vx / speed * slower, r.vy / speed * slower
            end
        end
        local col = move(r, dt)
        if col then
            hit(r, col)
        end
        local speed = math.sqrt(r.vx * r.vx + r.vy * r.vy)
        r.speed = speed
        -- afterimages and streaks while it is fast
        local last = r.ghosts[#r.ghosts]
        local gx, gy = r.x, r.y - r.z
        if speed > 220 and (not last or (gx - last.x) ^ 2 + (gy - last.y) ^ 2 >= (r.entry.box.w * GHOST_SPACING) ^ 2) then
            r.ghosts[#r.ghosts + 1] = { x = gx, y = gy, age = 0 }
        end
        cx, cy = footCentre(r)
        if speed > 260 and r.z > 0 then
            for _ = 1, 2 do
                local side = rand(-1, 1) * r.entry.box.w * 0.6
                local sx, sy = cx - r.diry * side - r.dirx * rand(2, 8), cy - r.z - 6 + r.dirx * side * 0.5 + rand(-4, 2)
                streak(r, sx, sy, -r.dirx, -r.diry, math.min(18, speed / 40))
            end
        end
        if r.phase == "fly" then
            r.vz = r.vz - GRAVITY * dt
            r.z = r.z + r.vz * dt
            if r.z < 6 and speed > 200 then
                r.dust = r.dust + dt * 25
            end
            if r.z <= 0 then
                land(r)
            end
        else
            r.dust = r.dust + dt * math.min(30, speed / 8)
            if isWater(cx, cy) then
                sink(r)
                return
            end
            if speed < 4 then
                rest(r)
                return
            end
        end
        while r.dust >= 1 do
            r.dust = r.dust - 1
            dust(cx - r.dirx * r.entry.box.w / 2 + rand(-2, 2), cy + rand(-1, 1), -r.vx * 0.05 + rand(-6, 6), -r.vy * 0.05 + rand(-3, 3),
                rand(0.35, 0.6))
        end
    elseif r.phase == "sink" then
        r.glow = math.max(0, r.glow - dt / 0.2)
        if r.t >= SINK_TIME + 0.4 then
            sunk(r)
        end
    end
end

local function updateFx(dt)
    for i = #fx, 1, -1 do
        local f = fx[i]
        f.age = f.age + dt
        if f.kind == "dust" then
            local drag = math.exp(-3 * dt)
            f.vx, f.vy = f.vx * drag, f.vy * drag
            f.x, f.y = f.x + f.vx * dt, f.y + f.vy * dt
            f.z = f.z + f.rise * dt
        elseif f.kind == "bit" then
            if f.held then
                -- floating up beside the lifted rock
                f.z = f.z + (f.hover - f.z) * math.min(1, dt * 4)
                f.drawZ = f.z + math.sin(f.age * 5 + f.phase) * 0.7
            else
                f.drawZ = nil
                local py = f.y
                f.x, f.y = f.x + f.vx * dt, f.y + f.vy * dt
                -- the pebbles blown away with a rock fall off a cliff's edge like it (see relevel)
                if f.level and f.level > 0 and cliffs.stateAt(f.level, f.x, f.y) ~= "top" then
                    if f.y < py and cliffs.stateAt(f.level, f.x, py) == "top" then
                        f.level = math.min(f.level - 1, cliffs.levelAt(f.x, f.y))
                    else
                        repeat
                            f.level = f.level - 1
                            f.y, f.z = f.y + cliffs.HEIGHT, f.z + cliffs.HEIGHT
                        until f.level == 0 or cliffs.stateAt(f.level, f.x, f.y) == "top"
                        f.life = f.life + 0.4 -- time to fall
                    end
                end
                if f.sway and f.z > 0 then -- a leaf: it rocks from side to side as it comes down
                    f.x = f.x + math.sin(f.age * 5 + f.sway) * 10 * dt
                end
                f.vz = f.vz - f.gravity * dt
                f.z = f.z + f.vz * dt
                if f.z <= 0 then
                    if f.splash then
                        f.age = f.life -- the spray is gone into the water
                    elseif (f.bounce or 0) > 0 and f.vz < -40 then
                        f.z, f.vz = 0, -f.vz * f.bounce
                        f.vx, f.vy = f.vx * 0.5, f.vy * 0.5
                    else
                        f.z, f.vz, f.vx, f.vy = 0, 0, 0, 0 -- lying in the grass
                    end
                end
            end
        elseif f.kind == "mote" then
            local p = math.min(1, f.age / f.life)
            f.d = f.d0 * (1 - p * p)
        end
        if f.age >= f.life then
            table.remove(fx, i)
        end
    end
end

function rockthrow.update(dt)
    for i = #rocks, 1, -1 do
        updateRock(rocks[i], dt)
        if rocks[i].phase == "done" then
            table.remove(rocks, i)
        end
    end
    updateFx(dt)
end

function rockthrow.busy()
    return #rocks
end

-- ------------------------------------------------------------------ drawing
-- on the ground, under everything that stands: the beds, the shadows, the rings
function rockthrow.drawGround()
    if #beds == 0 and #resting == 0 and #rocks == 0 and #fx == 0 then
        return
    end
    for _, b in ipairs(beds) do
        local q = partsQuads[b.tile]
        love.graphics.setColor(1, 1, 1, b.scar)
        love.graphics.draw(partsImage, q.scar, b.x, b.y)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(partsImage, q.ground, b.x, b.y)
    end
    for _, e in ipairs(resting) do
        drawShadow(e, e.x, e.y, 1, 1)
    end
    for _, r in ipairs(rocks) do
        if r.phase ~= "sink" then
            local h = math.max(0, r.z)
            drawShadow(r.entry, math.floor(r.x + 0.5), math.floor(r.y + 0.5), 1 - 0.3 * math.min(1, h / 24), 1 - 0.45 * math.min(1, h / 24))
        end
    end
    love.graphics.setShader()
    for _, f in ipairs(fx) do
        if f.kind == "ring" and f.age >= 0 then
            local p = f.age / f.life
            local rx = f.r0 + (f.r1 - f.r0) * (1 - (1 - p) ^ 2)
            local c = f.colour
            love.graphics.setColor(c[1], c[2], c[3], f.alpha * (1 - p) ^ 1.5)
            pixelRing(f.x, f.y, rx, rx * f.ratio)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    worldLook()
end

-- where the rock is drawn: on the ground under it, raised by its height, trembling while the power takes hold and
-- pulled back towards the player while it gathers
local function drawPosition(r)
    local x, y = r.x, r.y - r.z
    if r.phase == "grip" then
        x = x + ((math.floor(r.t * 30) % 2 == 0) and 0 or 1)
    elseif r.phase == "hold" then
        local p = ease(math.min(1, r.t / HOLD_TIME))
        local cx, cy = footCentre(r)
        local dx, dy = cx - (player.x + 6), cy - (player.y + 1)
        local d = math.max(1, math.sqrt(dx * dx + dy * dy))
        x, y = x - dx / d * PULL_BACK * p, y - dy / d * PULL_BACK * p
        if p > 0.5 and math.floor(r.t * 40) % 2 == 0 then
            x = x + (math.random() < 0.5 and -1 or 1)
        end
    end
    return math.floor(x + 0.5), math.floor(y + 0.5)
end

local function drawSilhouette(q, x, y, colour, alpha)
    love.graphics.setColor(colour[1], colour[2], colour[3], alpha)
    love.graphics.draw(partsImage, q, x, y)
end

-- any sprite held by the power (g 0-1): a cyan outline round it, the sprite with the world's look, a cyan sheen over
-- it (the stone wall the figure breaks, its flying stones: objects.lua, wallbreak.lua)
function rockthrow.drawGlowing(image, quad, x, y, g, alpha)
    alpha = alpha or 1
    love.graphics.setShader(silhouette)
    for _, o in ipairs({ { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.22 * g * alpha)
        love.graphics.draw(image, quad, x + o[1], y + o[2])
    end
    for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.85 * g * alpha)
        love.graphics.draw(image, quad, x + o[1], y + o[2])
    end
    worldLook()
    love.graphics.setColor(1, 1, 1, alpha)
    love.graphics.draw(image, quad, x, y)
    love.graphics.setShader(silhouette)
    love.graphics.setBlendMode("add")
    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.28 * g * alpha)
    love.graphics.draw(image, quad, x, y)
    love.graphics.setBlendMode("alpha")
    love.graphics.setColor(1, 1, 1, 1)
    worldLook()
end

-- In focus mode the stone's power lets him see stone: a stone stays clear in the grey, in its own colours and without
-- the mist, with a cyan rim round it and its cracks faintly lit, brighter on the look's heartbeat. k: how much of the
-- look is on it (focusview.at); glowQuad: its cracks (rocks_parts.png row 3), if it has them; ox, oy: the draw's
-- origin; rim: false when the power's outline is already round it
function rockthrow.drawSeen(image, quad, x, y, k, glowQuad, ox, oy, rim)
    local beat = math.min(1, require("src/gameplay/focusview").beat())
    ox, oy = ox or 0, oy or 0
    if rim ~= false then
        love.graphics.setShader(silhouette)
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.1 * k)
        for _, o in ipairs({ { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
            love.graphics.draw(image, quad, x + o[1], y + o[2], 0, 1, 1, ox, oy)
        end
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], (0.42 + 0.3 * beat) * k)
        for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            love.graphics.draw(image, quad, x + o[1], y + o[2], 0, 1, 1, ox, oy)
        end
    end
    love.graphics.setShader()
    love.graphics.setColor(1, 1, 1, k)
    love.graphics.draw(image, quad, x, y, 0, 1, 1, ox, oy)
    if glowQuad then
        love.graphics.setBlendMode("add")
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], (0.14 + 0.3 * beat) * k)
        love.graphics.draw(image, glowQuad, x, y, 0, 1, 1, ox, oy)
        love.graphics.setBlendMode("alpha")
    end
    love.graphics.setColor(1, 1, 1, 1)
    worldLook()
end

-- a rock lying on the map (objects.lua), in focus mode: its stone alone (rocks_parts.png) over the tile, clear
function rockthrow.seeRock(entry, k)
    local q = partsQuads and partsQuads[entry.tile]
    if q then
        rockthrow.drawSeen(partsImage, q.body, entry.x, entry.y, k, q.glow)
    end
end

-- one thrown rock, sorted with the trees and the player by its foot (objects.lua calls this)
function rockthrow.drawRock(r)
    local q = partsQuads[r.entry.tile]
    local x, y = drawPosition(r)
    -- the glow: brighter towards white just before it is blasted away
    local g = r.glow
    if r.phase == "grip" and r.t < GRIP_TIME * 0.6 then
        g = g * ((math.floor(r.t * 24) % 2 == 0) and 1 or 0.55)
    elseif r.phase == "lift" or r.phase == "hold" then
        g = 0.85 + 0.15 * math.sin(r.t * 9)
    end
    local white = 0
    if r.phase == "hold" then
        white = math.min(1, r.t / HOLD_TIME) ^ 2 * 0.7
    end
    local glowColour = { GLOW[1] + (1 - GLOW[1]) * white, GLOW[2] + (1 - GLOW[2]) * white, 1 }
    -- streaks of air and afterimages behind it while it flies
    love.graphics.setShader()
    for _, f in ipairs(r.streaks) do
        local p = f.age / f.life
        love.graphics.setColor(1, 1, 1, 0.65 * (1 - p))
        local len = f.length * (1 - p * 0.5)
        pixelLine(f.x, f.y, f.x + f.dx * len, f.y + f.dy * len)
    end
    love.graphics.setShader(silhouette)
    for _, gh in ipairs(r.ghosts) do
        drawSilhouette(q.body, math.floor(gh.x + 0.5), math.floor(gh.y + 0.5), GLOW, 0.34 * (1 - gh.age / GHOST_LIFE))
    end
    if g > 0 then
        for _, o in ipairs({ { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 } }) do
            drawSilhouette(q.body, x + o[1], y + o[2], glowColour, 0.22 * g)
        end
        for _, o in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            drawSilhouette(q.body, x + o[1], y + o[2], glowColour, 0.9 * g)
        end
    end
    worldLook()
    if r.phase == "sink" then
        -- going down into the water, slowing as it goes, seen through it (water.drawSunk), fading at the end
        local p = math.min(1, r.t / SINK_TIME)
        local down = math.floor((1 - (1 - p) ^ 2) * SINK_DEPTH + 0.5)
        local waterline = math.floor(r.y + FOOT_Y + 0.5) - 1
        require("src/gameplay/water").drawSunk(function(tint)
            if tint then
                love.graphics.setColor(tint[1], tint[2], tint[3], tint[4])
            else
                love.graphics.setColor(1, 1, 1, 1)
            end
            love.graphics.draw(partsImage, q.body, x, y + down)
        end, x + CELL / 2, waterline, CELL / 2 + 4, 80, 1 - math.max(0, (r.t - SINK_TIME) / 0.4))
        love.graphics.setColor(1, 1, 1, 1)
        return
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(partsImage, q.body, x, y)
    -- in focus mode it shows clear (its cracks lit by the look only if the power isn't already lighting them)
    local seen = require("src/gameplay/focusview").at(x + CELL / 2, y + FOOT_Y + r.z)
    if seen > 0.01 then
        rockthrow.drawSeen(partsImage, q.body, x, y, seen, g <= 0 and q.glow or nil, 0, 0, g <= 0)
    end
    love.graphics.setShader()
    if g > 0 then
        -- its cracks and pits light up
        love.graphics.setBlendMode("add")
        love.graphics.setColor(glowColour[1], glowColour[2], glowColour[3], g)
        love.graphics.draw(partsImage, q.glow, x, y)
        love.graphics.setBlendMode("alpha")
    end
    if r.flash > 0 then
        love.graphics.setShader(silhouette)
        drawSilhouette(q.body, x, y, { 1, 1, 1 }, 0.85 * r.flash / FLASH)
    end
    love.graphics.setColor(1, 1, 1, 1)
    worldLook()
end

-- the rocks being thrown, sorted by their foot like objects.lua sorts the trees
function rockthrow.sorted()
    local list = {}
    for _, r in ipairs(rocks) do
        list[#list + 1] = r
    end
    table.sort(list, function(a, b) return a.entry.baseY < b.entry.baseY end)
    return list
end

-- in the air, over everything: dust, crumbs, pebbles, chips, spray and the motes of power
function rockthrow.drawAir()
    if #fx == 0 then
        return
    end
    for _, f in ipairs(fx) do
        if f.kind == "dust" then
            local p = f.age / f.life
            local frame = math.min(#smokeQuads, 1 + f.size + math.floor(p * (#smokeQuads - f.size)))
            love.graphics.setColor(DUST[1], DUST[2], DUST[3], 0.75 * (1 - p) * math.min(1, f.age / 0.06))
            love.graphics.draw(smokeImage, smokeQuads[frame], math.floor(f.x - 4 + 0.5), math.floor(f.y - f.z - 6 + 0.5))
        elseif f.kind == "bit" then
            local p = f.age / f.life
            local c = f.colour
            local a = f.held and 1 or math.min(1, (1 - p) * 3)
            love.graphics.setColor(c[1], c[2], c[3], a)
            local x, y = math.floor(f.x + 0.5), math.floor(f.y - (f.drawZ or f.z) + 0.5)
            if f.leaf then
                -- a leaf turns as it falls: flat (2x1) or on its edge (1x2), lying flat once down
                if f.z > 0 and math.sin(f.age * 9 + f.sway) < 0 then
                    love.graphics.rectangle("fill", x, y, 1, 2)
                else
                    love.graphics.rectangle("fill", x, y, 2, 1)
                end
            else
                love.graphics.rectangle("fill", x, y, 1, 1)
            end
        end
    end
    love.graphics.setShader()
    for _, f in ipairs(fx) do
        if f.kind == "star" then
            local p = f.age / f.life
            local x, y = math.floor(f.x + 0.5), math.floor(f.y + 0.5)
            local arm = p < 0.35 and 3 or (p < 0.7 and 2 or 1)
            love.graphics.setColor(1, 1, 1, 1 - p * 0.6)
            love.graphics.rectangle("fill", x, y, 1, 1)
            love.graphics.setColor(1, 1, 0.92, 0.85 * (1 - p))
            love.graphics.rectangle("fill", x - arm, y, arm, 1)
            love.graphics.rectangle("fill", x + 1, y, arm, 1)
            love.graphics.rectangle("fill", x, y - arm, 1, arm)
            love.graphics.rectangle("fill", x, y + 1, 1, arm)
        elseif f.kind == "mote" and f.rock.phase == "hold" then
            local r = f.rock
            local x, y = drawPosition(r)
            local cx, cy = x + r.entry.box.x + r.entry.box.w / 2, y + r.entry.box.y - 4
            local p = math.min(1, f.age / f.life)
            for k = 3, 0, -1 do -- a tail behind it, fading, then its white-hot head
                local d = f.d + k * (1.5 + 3 * p)
                local mx, my = cx + math.cos(f.a) * d, cy + math.sin(f.a) * d * 0.7
                if k == 0 then
                    love.graphics.setColor(0.9, 1, 1, 1)
                else
                    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.75 - k * 0.2)
                end
                love.graphics.rectangle("fill", math.floor(mx + 0.5), math.floor(my + 0.5), 1, 1)
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    worldLook()
end

function rockthrow.status()
    return "rocks: " .. #rocks .. " thrown, " .. #resting .. " moved, " .. #beds .. " hollows, " .. #fx .. " effects"
end

return rockthrow
