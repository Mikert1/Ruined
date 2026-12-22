-- Breaking the stone wall (the chase, chase.lua). Cells of the `stonewall` tile layer burst: their tiles and colliders
-- go, the wall on each side of the hole shows a broken end, wall stones lie where it stood and stones fly out of it.
-- The pieces are in walls_broken.png (16x32 cells like the wall's, see .claude/tools/wall/wall_build.py):
-- 0 an east-west run broken on its east side, 1 on its west side, 2 a north-south run broken at its south end (its
-- section shows), 3 broken at its north end, 4-6 rubble, 7-9 loose stones (small, middle, big; middle (8, 24)), 10 a
-- slab torn out of the face. Nothing of it is saved: loading the map again puts the wall back.
local wallbreak = {}

local objectsManager = require("src/gameplay/objects")
local rockthrow = require("src/gameplay/rockthrow")
local cliffs = require("src/gameplay/cliffs")
local water = require("src/gameplay/water")

local GRAVITY = 380
local SHADOW = { 38 / 255, 37 / 255, 37 / 255, 85 / 255 }

local image, quads
local rubble = {}  -- stones lying on the ground: {quad, x, y}
local stones = {}  -- stones flying out of the wall (actors in objectsManager.actors)
local fading = {}  -- wall tiles still glowing from the power after the burst (their glow fades)
local GLOW = { 110 / 255, 245 / 255, 1 } -- the stone's power: the figure breaks the wall with it
local GLOW_FADE = 0.7 -- s

function wallbreak.load()
    if not image then
        image = love.graphics.newImage("assets/textures/world/sketch/walls_broken.png")
        quads = {}
        for i = 0, image:getWidth() / 16 - 1 do
            quads[i] = love.graphics.newQuad(i * 16, 0, 16, 32, image:getDimensions())
        end
    end
    for _, s in ipairs(stones) do
        s.gone = true
    end
    rubble, stones, fading = {}, {}, {}
end

local function rand(a, b)
    return a + math.random() * (b - a)
end

-- Something flying over the ground ({x, y, z, level}: its feet on the ground, its height over it, the cliff level of
-- that ground) has just moved from (px, py). Over the edge of its ground it drops to the level below, like a thrown
-- rock (rockthrow.lua, relevel): the map draws higher ground shifted up by its height, so its feet move down the map
-- by cliffs.HEIGHT a level and its height goes up by as much: it is drawn where it was, and falls the whole drop.
-- Over a north edge (never seen) only its level changes. True if it went over a south or side edge.
function wallbreak.overEdge(a, px, py)
    if not a.level or a.level <= 0 or cliffs.stateAt(a.level, a.x, a.y) == "top" then
        return false
    end
    if a.y < py and cliffs.stateAt(a.level, a.x, py) == "top" then
        a.level = math.min(a.level - 1, cliffs.levelAt(a.x, a.y))
        return false
    end
    repeat
        a.level = a.level - 1
        a.y, a.z = a.y + cliffs.HEIGHT, a.z + cliffs.HEIGHT
    until a.level == 0 or cliffs.stateAt(a.level, a.x, a.y) == "top"
    return true
end

-- the wall's tile entry (objectsManager.trees) in a cell, and its index
local function wallEntry(cx, cy)
    for i, e in ipairs(objectsManager.trees) do
        if e.layerName == "stonewall" and e.cellX == cx and e.cellY == cy then
            return e, i
        end
    end
end

local function removeActor(a)
    for i, other in ipairs(objectsManager.actors) do
        if other == a then
            table.remove(objectsManager.actors, i)
            return
        end
    end
end

-- a stone flying out of the wall: it flies, drops, bounces once or twice and lies where it stops (as rubble)
local function flyingStone(x, y, z, vx, vy, vz, piece)
    local s = { x = x, y = y, z = z, vx = vx, vy = vy, vz = vz, piece = piece, baseY = y, bounces = 0,
        level = cliffs.levelAt(x, y), glow = 1 }
    function s.draw(self)
        local dx, dy = math.floor(self.x - 8 + 0.5), math.floor(self.y - 24 - self.z + 0.5)
        if self.sinking then -- in the water: seen through it as it goes down
            water.drawSunk(function(tint)
                love.graphics.setColor(tint and tint[1] or 1, tint and tint[2] or 1, tint and tint[3] or 1,
                    tint and tint[4] or 1)
                love.graphics.draw(image, quads[self.piece], dx, dy)
            end, self.x, math.floor(self.y + 0.5), 12, 40, 1 - math.max(0, (self.sinking - 0.9) / 0.3))
            love.graphics.setColor(1, 1, 1, 1)
            return
        end
        if self.glow > 0 then -- still held by the power that tore it out
            rockthrow.drawGlowing(image, quads[self.piece], dx, dy, self.glow)
        else
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(image, quads[self.piece], dx, dy)
        end
    end
    stones[#stones + 1] = s
    objectsManager.actors[#objectsManager.actors + 1] = s
    return s
end

-- The cells {cx, cy} (cell coordinates, from 0) burst towards (dirx, diryy). opts: instant (no stones flying, no dust,
-- for a retry that starts after the burst), power (px/s the stones leave with, 220 by default), from = {x, y} (where
-- the blow comes from: the dust and the stones start there). Returns the middle of the hole on the ground.
function wallbreak.burst(cells, dirx, diry, opts)
    opts = opts or {}
    local fx = rockthrow.fx
    local hole = {}
    local sx, sy, n = 0, 0, 0
    for _, c in ipairs(cells) do
        hole[c[1] .. "," .. c[2]] = true
        local e, i = wallEntry(c[1], c[2])
        if e then
            table.remove(objectsManager.trees, i)
        end
        -- its colliders: the bump plugin's boxes of the tile, all inside the cell
        local x0, y0 = c[1] * 16, c[2] * 16
        local list = currentWorld.bump_collidables or {}
        for k = #list, 1, -1 do
            local item = list[k]
            if item.layer and item.layer.name == "stonewall" and item.x >= x0 - 0.01 and item.x < x0 + 16
                and item.y >= y0 - 0.01 and item.y < y0 + 16 then
                if world:hasItem(item) then
                    world:remove(item)
                end
                table.remove(list, k)
            end
        end
        sx, sy, n = sx + x0 + 8, sy + y0 + 8, n + 1
        -- wall stones lying where it stood
        rubble[#rubble + 1] = { quad = quads[4 + math.random(0, 2)], x = x0, y = y0 - 16 }
    end
    -- the wall on each side of the hole: a broken end
    for _, c in ipairs(cells) do
        for _, side in ipairs({ { 0, -1, 2 }, { 0, 1, 3 }, { -1, 0, 0 }, { 1, 0, 1 } }) do
            local nx, ny = c[1] + side[1], c[2] + side[2]
            if not hole[nx .. "," .. ny] then
                local e = wallEntry(nx, ny)
                if e and not e.broken then
                    e.broken = true
                    e.image, e.quad = image, quads[side[3]]
                end
                if e and not opts.instant then -- the broken ends glow a moment with the power
                    e.glow = math.max(e.glow or 0, 0.6)
                    fading[#fading + 1] = e
                end
            end
        end
    end
    local hx, hy = sx / n, sy / n
    if opts.instant then
        for _ = 1, 3 + 2 * n do -- the stones that flew out lie in front of the hole
            local d = rand(10, 40)
            rubble[#rubble + 1] = { quad = quads[7 + math.random(0, 2)], x = hx + dirx * d + rand(-10, 10) - 8,
                y = hy + diry * d + rand(-8, 8) - 24 }
        end
        return hx, hy
    end
    local power = opts.power or 220
    -- stones fly out towards the blow's direction, chips and dust with them
    for _ = 1, 5 + 3 * n do
        local a = math.atan2(diry, dirx) + rand(-0.7, 0.7)
        local s = power * rand(0.45, 1.1)
        local piece = 7 + (math.random() < 0.25 and 2 or math.random(0, 1))
        flyingStone(hx + rand(-6, 6), hy + rand(-6, 6), rand(2, 14), math.cos(a) * s, math.sin(a) * s * 0.7, rand(40, 140), piece)
    end
    if math.random() < 0.8 then
        local a = math.atan2(diry, dirx) + rand(-0.3, 0.3)
        flyingStone(hx, hy, 8, math.cos(a) * power * 0.7, math.sin(a) * power * 0.5, 90, 10)
    end
    fx.chips(hx, hy, 8, 14, dirx, diry, power * 0.8)
    for _ = 1, 10 + 4 * n do
        local a = math.atan2(diry, dirx) + rand(-1.4, 1.4)
        local s = rand(20, 70)
        fx.dust(hx + rand(-8, 8), hy + rand(-8, 8), math.cos(a) * s, math.sin(a) * s * 0.6, rand(0.6, 1.1), 1)
    end
    for _ = 1, 6 do
        fx.dust(hx + rand(-10, 10), hy + rand(-4, 4), rand(-12, 12), rand(-6, 6), rand(0.9, 1.4), 1)
    end
    fx.ring(hx, hy, 4, 34, 0.5, 0.35, { 0.85, 0.8, 0.7 }, 0.5)
    -- the power that broke it: a cyan shockwave over the ground, a white flash in the hole, sparks of light
    fx.ring(hx, hy, 6, 52, 0.5, 0.4, GLOW, 1)
    fx.ring(hx, hy, 2, 20, 0.5, 0.18, { 1, 1, 1 }, 0.9)
    fx.star(hx, hy - 10)
    for _ = 1, 10 do
        local a = math.atan2(diry, dirx) + rand(-1.2, 1.2)
        local sp = rand(40, 120)
        fx.bit(hx + rand(-4, 4), hy + rand(-4, 4), rand(4, 16), math.cos(a) * sp, math.sin(a) * sp * 0.6, rand(-10, 30),
            GLOW, rand(0.25, 0.45), { gravity = 0 })
    end
    fx.shake(0.7)
    fx.play("land", hx, hy, 1, 0.8)
    fx.play("stone", hx, hy, 1, 0.9)
    return hx, hy
end

-- the stones in the air: they fly, drop and stop; one that stopped lies there as rubble
function wallbreak.update(dt)
    for i = #fading, 1, -1 do
        local e = fading[i]
        e.glow = math.max(0, (e.glow or 0) - dt / GLOW_FADE)
        if e.glow <= 0 then
            table.remove(fading, i)
        end
    end
    for i = #stones, 1, -1 do
        local s = stones[i]
        if s.gone then
            table.remove(stones, i)
        elseif s.sinking then -- going down in the water, slowing, then gone
            s.sinking = s.sinking + dt
            s.z = -20 * (1 - (1 - math.min(1, s.sinking / 0.9)) ^ 2)
            if s.sinking >= 1.2 then
                removeActor(s)
                table.remove(stones, i)
            end
        else
            s.glow = math.max(0, s.glow - dt / GLOW_FADE)
            local drag = math.exp(-1.2 * dt)
            s.vx, s.vy = s.vx * drag, s.vy * drag
            local px, py = s.x, s.y
            s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
            if wallbreak.overEdge(s, px, py) then
                s.bounces = math.max(s.bounces, 1) -- it falls far: one bounce at the bottom at most
            end
            s.vz = s.vz - GRAVITY * dt
            s.z = s.z + s.vz * dt
            s.baseY = s.y
            if s.z <= 0 then
                s.z = 0
                if water.isWater(s.x, s.y) then
                    rockthrow.fx.splash(s.x, s.y, 4, s.vx, s.vy, 0, 0.3, 1.4)
                    s.sinking, s.glow = 0, 0
                elseif s.vz < -60 and s.bounces < 2 then
                    s.vz = -s.vz * 0.3
                    s.vx, s.vy = s.vx * 0.5, s.vy * 0.5
                    s.bounces = s.bounces + 1
                    rockthrow.fx.dust(s.x, s.y, s.vx * 0.1, s.vy * 0.1, rand(0.3, 0.5))
                    if s.bounces == 1 and s.piece >= 9 then
                        rockthrow.fx.play("skid", s.x, s.y, 0.5, 1.3)
                    end
                else
                    rubble[#rubble + 1] = { quad = quads[s.piece], x = s.x - 8, y = s.y - 24 }
                    removeActor(s)
                    table.remove(stones, i)
                end
            end
        end
    end
end

-- what lies on the ground (rubble) and the shadows of the stones in the air, under everything that stands
function wallbreak.drawGround()
    if not image then
        return
    end
    love.graphics.setColor(1, 1, 1, 1)
    for _, r in ipairs(rubble) do
        love.graphics.draw(image, r.quad, math.floor(r.x + 0.5), math.floor(r.y + 0.5))
    end
    love.graphics.setColor(SHADOW)
    for _, s in ipairs(stones) do
        if s.z > 0 then
            love.graphics.rectangle("fill", math.floor(s.x - 2 + 0.5), math.floor(s.y + 0.5), 4, 1)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
end

-- stones in the air (for a scene that checks what they hit): {x, y, z, vx, vy}
function wallbreak.flying()
    return stones
end

return wallbreak
