-- The master, walking round the well in the village square near the spawn for now (his new sprite, 2026-12-26): the
-- loop uses all 8 directions. When the player comes close he stops and turns to face him, so walking round him shows
-- how he stands. While the chase plays he isn't here (it has its own people).
-- assets/textures/entities/master/master.png is laid out like the player's sheet: 32x40 frames, a row per direction,
-- column 1 = standing, columns 2-7 = the walk (6 frames of 0.08 s, his left foot down on 1, the right one on 4).

local master = {}

local MAP = "prototype"
local ROWS = { "down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left" }
local FRAME_TIME = 0.08
-- the player's pace per row (px/s: 100 sideways, 80 up and down), so his feet fit his steps
local PACE = { 80, 98.7, 100, 98.7, 80, 98.7, 100, 98.7 }
-- the corners of his loop round the well and the old man (the middle of his feet), against the clock
local ROUTE = {
    { 835, 2014 }, { 905, 2014 }, { 935, 1990 }, { 935, 1952 }, { 910, 1932 }, { 835, 1932 }, { 810, 1952 }, { 810, 1994 },
}
local NEAR, AWAY = 30, 56    -- he stops when the player is this close, and only again after he was this far away
local STAY = 3               -- he walks on when the player has stood still beside him this long (s)
local TURN = math.rad(28)    -- standing, he turns once the player is this far off the way he faces (over 22.5: no flickering)

local image
local quads = {}
local row = 3
local goal = 2               -- the corner he walks to
local walking = true
local step = 0               -- time into the walk's cycle
local still = 0              -- how long the player has stood still beside him
local seen = false           -- he has already stopped for the player this time
local lastX, lastY

local actor = { x = ROUTE[1][1], y = ROUTE[1][2], baseY = ROUTE[1][2] }

-- the rows run from down (90 degrees on the screen) towards right (0), 45 degrees each
local function rowOf(dx, dy)
    return math.floor((math.pi / 2 - math.atan2(dy, dx)) / (math.pi / 4) + 0.5) % 8 + 1
end

local function face(dx, dy)
    local off = (math.pi / 2 - math.atan2(dy, dx) - (row - 1) * math.pi / 4 + math.pi) % (2 * math.pi) - math.pi
    if math.abs(off) > TURN then
        row = rowOf(dx, dy)
    end
end

local function walk(dt)
    local dx, dy = ROUTE[goal][1] - actor.x, ROUTE[goal][2] - actor.y
    local left = math.sqrt(dx * dx + dy * dy)
    if left > 0.01 then
        row = rowOf(dx, dy)
    end
    local go = PACE[row] * dt
    if go >= left then
        actor.x, actor.y = ROUTE[goal][1], ROUTE[goal][2]
        goal = goal % #ROUTE + 1
    else
        actor.x, actor.y = actor.x + dx / left * go, actor.y + dy / left * go
    end
    actor.baseY = actor.y
    step = (step + dt) % (6 * FRAME_TIME)
end

function actor.draw()
    if not image then
        image = love.graphics.newImage("assets/textures/entities/master/master.png")
        image:setFilter("nearest", "nearest")
        for r = 1, #ROWS do
            quads[r] = {}
            for c = 0, 6 do
                quads[r][c] = love.graphics.newQuad(c * 32, (r - 1) * 40, 32, 40, image:getDimensions())
            end
        end
    end
    local frame = walking and math.floor(step / FRAME_TIME) % 6 + 1 or 0
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(player.shadow, actor.x - 6, actor.y - 1)
    love.graphics.draw(image, quads[row][frame], actor.x, actor.y, 0, 1, 1, 16, 38) -- the soles (row 38) on the shadow, like the player
end

function master.update(dt)
    if require("src/gameplay/worldmanager").thisWorld ~= MAP or require("src/gameplay/chase").active then
        return
    end
    -- keeps him in the list of people drawn with the trees and buildings: a scene replaces that list, and empties it
    -- when it stops
    local actors = require("src/gameplay/objects").actors
    local there = false
    for _, a in ipairs(actors) do
        there = there or a == actor
    end
    if not there then
        actors[#actors + 1] = actor
    end
    if game.state ~= 0 or game.freeze then
        return
    end

    local px, py = player.x + 6, player.y + 1 -- the middle of the player's feet
    local dx, dy = px - actor.x, py - actor.y
    local far = math.sqrt(dx * dx + dy * dy)
    still = (px == lastX and py == lastY) and still + dt or 0
    lastX, lastY = px, py
    if far > AWAY then
        seen = false
    end
    if walking and far < NEAR and not seen then
        walking, seen, still = false, true, 0
    elseif not walking and (far > AWAY or still > STAY) then
        walking, step = true, 0
    end
    if walking then
        walk(dt)
    else
        face(dx, dy)
    end
end

-- for tests
function master.facing()
    return ROWS[row]
end
function master.where()
    return actor, walking, math.floor(step / FRAME_TIME) % 6 + 1
end

return master
