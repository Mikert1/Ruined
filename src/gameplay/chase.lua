-- The chase, its opening (the sketch: .claude/tools/referance/Scene 3 The chase (sketch).md). The master meets Kane at
-- the gate of his place, gives him the stone and warns him never to put a stone in his body. On the training ground a
-- boulder comes over the east wall at Kane and the master pushes him out of its way. They take cover behind the wall,
-- the master tells him to keep the stone safe, and the wall bursts on him: the figure walks through the hole. "RUN!" The figure chases Kane through the yard until he is out of the gate, then runs along the inside of
-- the wall level with him while he runs round on the road. Too slow, standing still or the wrong way, and it breaks
-- through the wall beside him and has him (the scene goes back to "RUN!"). Round in time, on the road beside the west
-- wall, the wall bursts beside him too and the figure comes out at him: he is cooked, he thinks. Then the master comes
-- running across the yard, faster and faster, and dropkicks it into the gorge at full speed. They cross the rope bridge.
-- Dev keys (keyboard.lua): F1 plays it from the start, shift + F1 from "RUN!".
-- The master and the figure are the sketch's drawings (not final; the master will be replaced): the master is only
-- moved and tilted, he gets no frames of his own. Kane's poses here (lying, crouching) are his own frames, moved.
local chase = {}
chase.active = false

local objectsManager = require("src/gameplay/objects")
local rockthrow = require("src/gameplay/rockthrow")
local wallbreak = require("src/gameplay/wallbreak")
local cliffs = require("src/gameplay/cliffs")
local water = require("src/gameplay/water")

-- ------------------------------------------------------------------ the staging (map px; a person's x, y = his feet)
-- Kane comes along the road to the gate, the master waits for him in front of it: Kane on the left facing him, the
-- master on his right, between him and the boulder. The boulder comes down where Kane stood, in front of the
-- gateway's west half, so its east half stays open (the way out after "RUN!")
local KANE_ROAD, KANE_GATE, MASTER_GATE = { { 1760, 432 }, { 1846, 432 } }, { 1848, 410 }, { 1880, 402 }
local BOULDER = { 2110, 328 }                                 -- the boulder outside the east wall that comes at him
local THROW_AT, THROW_TIME = { 1850, 402 }, 0.65              -- where it lands (where he stood), its flight (s)
local KANE_DOWN, MASTER_DOWN = { 1820, 442 }, { 1833, 435 }   -- where the master's push puts them (on the road)
local KANE_COVER, MASTER_COVER = { 2036, 318 }, { 2036, 287 } -- behind the east wall, the master by the cells that burst
local FIGURE_START, FIGURE_WALL, FIGURE_IN = { 2168, 214 }, { 2074, 289 }, { 2042, 289 }
-- where the wall's stones throw him: past the stone sword, north of the boulder (he lies 33 px long, his head west)
local MASTER_HIT = { 1974, 255 }
local EAST_HOLE = { { 128, 17 }, { 128, 18 } }                -- wall cells (column, row, from 0)
-- Kane's way round: out of the gate, along the road, north beside the west wall to the turn to the bridge
local ROUTE = { { 2036, 318 }, { 1880, 342 }, { 1876, 362 }, { 1878, 400 }, { 1872, 432 }, { 1624, 432 }, { 1624, 290 } }
local KICK, KICK_DRAG = { -340, -90 }, 0.5                    -- px/s: the dropkick sends it over the road into the river
local BRIDGE_END = 1240                                       -- Kane west of this (on the rope bridge): the end

-- The yard inside the walls (their middle lines: Kane is in it while his feet are), and the figure's way round inside
-- them, about 32 px in from the walls: once he is out, it runs along that level with him, out in the yard where he
-- sees all of it (right behind the wall it stood too close to it)
local YARD = { x0 = 1672, x1 = 2056, y0 = 88, y1 = 380 }
local LOOP = { x0 = 1704, x1 = 2024, y0 = 120, y1 = 344 }
-- The walls it breaks through to get him: the hole is two cells, kept 2 cells from the corners, the gate's pillars and
-- the east hole (so the wall on each side of it is a straight run, which has broken ends); within 40 px of the gate
-- or the east hole (`gap`, along the wall) it goes through that instead. n: out of the yard.
local WALLS = {
    south = { row = 23, ranges = { { 106, 111 }, { 120, 125 } }, gap = 1876, n = { 0, 1 } }, -- the gate's east half (the boulder is in front of the west half)
    north = { row = 5, ranges = { { 106, 125 } }, n = { 0, -1 } },
    west = { col = 104, ranges = { { 7, 20 } }, n = { -1, 0 } },
    east = { col = 128, ranges = { { 7, 14 }, { 20, 20 } }, gap = 288, n = { 1, 0 } },
}

-- The race. Kane's way round is about 635 px: at KANE_PACE (a good run; he walks 100 px/s sideways, 80 up and down)
-- and REACT s to take in "RUN!", he gets to its end about 7.5 s after it, and he has BUDGET s more. Once he can't make
-- it any more even at a good pace from where he is (going back to his way first if he left it: what is more than
-- OFF_ROUTE px off it counts), it gets him: the wrong way, or standing still, is the end of him. The screen's edges
-- darken when he is less than DANGER_SPAN s from that.
local KANE_PACE, REACT, BUDGET, OFF_ROUTE = 90, 0.4, 1.6, 40
local DANGER_SPAN = 1.4
-- The figure stands in the east hole FIGURE_WAIT s, then chases him through the yard a little slower than he walks
-- (CHASE_SPEED px/s; up and down everyone goes 0.8 as fast). Once he is out it runs along the inside of the wall level
-- with him (up to SHADOW_SPEED: it never gets ahead of him and stops when he stops). Going for him it runs STRIKE_SPEED.
local FIGURE_WAIT, CHASE_SPEED, SHADOW_SPEED, STRIKE_SPEED, FIGURE_ACCEL = 1.0, 85, 125, 260, 400
local CATCH = 11                                              -- px: it has him
-- Round in time: AMBUSH_AT px before the end of his way (on the west road, the figure level with him) the west wall
-- bursts beside him. He flinches FLINCH px back and freezes; it comes out and walks at him (FIGURE_STALK px/s) and rears
-- up in front of him, STAND_OFF px from his feet: to his right and a little behind him, so its feet are behind his and
-- the kick sends it over his head (he stays down until it is past), not through him; the hole is on that line. The
-- master is up MASTER_DELAY s after the burst and already running at it while it comes at Kane, picking up speed
-- (MASTER_ACCEL px/s^2, up to MASTER_TOP); once he is REVEAL px from where he leaps, the camera pulls back to show him
-- coming. He leaps LEAP px before his feet meet it and flies through the hole at full speed (LEAP_TIME s, no slow
-- motion), so the kick lands just as it has reached Kane and starts to rear up.
local AMBUSH_AT, FLINCH, FIGURE_STALK = 10, 8, 24
local STAND_OFF = { 22, -10 }
local MASTER_DELAY, MASTER_TOP, MASTER_ACCEL, REVEAL = 0.1, 260, 320, 190
local LEAP_TIME = 0.3
local LEAP = MASTER_TOP * LEAP_TIME

local fx = rockthrow.fx
local GLOW = { 110 / 255, 245 / 255, 1 }

-- ------------------------------------------------------------------ helpers
local function lerp(a, b, t)
    return a + (b - a) * t
end

local function dist(ax, ay, bx, by)
    return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
end

-- a path's segments, and its length
local function segments(path)
    local segs, total = {}, 0
    for i = 1, #path - 1 do
        local a, b = path[i], path[i + 1]
        local len = dist(a[1], a[2], b[1], b[2])
        segs[i] = { a = a, b = b, len = len, start = total }
        total = total + len
    end
    return segs, total
end

-- the point d px along a path
local function pointAt(segs, d)
    for _, s in ipairs(segs) do
        if d <= s.start + s.len then
            local t = math.max(0, (d - s.start) / s.len)
            return lerp(s.a[1], s.b[1], t), lerp(s.a[2], s.b[2], t)
        end
    end
    local last = segs[#segs].b
    return last[1], last[2]
end

-- how far along the path the point nearest to (x, y) is, looking only near segment `seg` (so a stretch of the road
-- beside the yard never counts while he is in the yard); and how far (x, y) is from it
local function project(segs, x, y, seg)
    local best, bestD, bestSeg
    for i = math.max(1, seg - 1), math.min(#segs, seg + 1) do
        local s = segs[i]
        local dx, dy = s.b[1] - s.a[1], s.b[2] - s.a[2]
        local t = math.max(0, math.min(1, ((x - s.a[1]) * dx + (y - s.a[2]) * dy) / (s.len * s.len)))
        local d = (s.a[1] + dx * t - x) ^ 2 + (s.a[2] + dy * t - y) ^ 2
        if not bestD or d < bestD then
            best, bestD, bestSeg = s.start + t * s.len, d, i
        end
    end
    return best, bestSeg, math.sqrt(bestD)
end

local routeSegs, routeLen = segments(ROUTE)

-- ------------------------------------------------------------------ pictures
local masterImage, masterQuad, figureImage, figureQuads, silhouette

local function loadImages()
    if masterImage then
        return
    end
    -- the master: the sketch's drawing (props.png, cell 22), without its drawn shadow, which would tilt with him
    local data = love.image.newImageData("assets/textures/world/sketch/props.png")
    local cell = love.image.newImageData(48, 48)
    cell:paste(data, 0, 0, 22 * 48, 0, 48, 48)
    cell:mapPixel(function(_, _, r, g, b, a)
        if a < 0.8 then
            return 0, 0, 0, 0
        end
        return r, g, b, a
    end)
    masterImage = love.graphics.newImage(cell)
    masterQuad = love.graphics.newQuad(0, 0, 48, 48, 48, 48)
    figureImage = love.graphics.newImage("assets/textures/entities/figure/figure.png")
    figureQuads = {}
    for i = 0, figureImage:getWidth() / 48 - 1 do
        figureQuads[i + 1] = love.graphics.newQuad(i * 48, 0, 48, 48, figureImage:getDimensions())
    end
    silhouette = love.graphics.newShader([[
        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
            return vec4(color.rgb, color.a * Texel(tex, tc).a);
        }
    ]])
end

-- ------------------------------------------------------------------ the people
-- a person drawn from a 48x48 cell with the feet at (24, 43): x, y the feet on the ground, z height, r tilt (round the
-- feet), alpha, flash (s of white)
local function person(image, quad)
    local a = { x = 0, y = 0, z = 0, r = 0, baseY = 0, image = image, quad = quad, alpha = 1, flash = 0 }
    function a.draw(self)
        local x, y = math.floor(self.x + 0.5), math.floor(self.y + 0.5)
        love.graphics.setColor(1, 1, 1, self.alpha)
        love.graphics.draw(player.shadow, x - 6, y - 1)
        local q = type(self.quad) == "function" and self.quad() or self.quad
        local dy = math.floor(self.y - self.z + 0.5)
        love.graphics.draw(self.image, q, x, dy, self.r, 1, 1, 24, 43)
        if self.flash > 0 then
            love.graphics.setShader(silhouette)
            love.graphics.setColor(1, 1, 1, math.min(1, self.flash / 0.08))
            love.graphics.draw(self.image, q, x, dy, self.r, 1, 1, 24, 43)
            love.graphics.setShader()
            require("src/gameplay/focusview").resume()
        end
        love.graphics.setColor(1, 1, 1, 1)
    end
    return a
end

local master, figure, stoneItem
local eyes = 1 -- the figure's eyes: 1 lit, 2 dim, 3 dark

local function makeCast()
    loadImages()
    master = person(masterImage, masterQuad)
    figure = person(figureImage, function() return figureQuads[eyes] end)
    figure.hidden = true
    -- the stone the master gives him: a small dark stone with a point of the power's light in it
    stoneItem = { x = 0, y = 0, z = 0, baseY = 0, hidden = true }
    function stoneItem.draw(self)
        local x, y = math.floor(self.x + 0.5), math.floor(self.y - self.z + 0.5)
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.35)
        love.graphics.rectangle("fill", x - 2, y - 1, 5, 4)
        love.graphics.setColor(0.33, 0.38, 0.46, 1)
        love.graphics.rectangle("fill", x - 1, y, 3, 2)
        love.graphics.setColor(0.8, 1, 1, 1)
        love.graphics.rectangle("fill", x, y, 1, 1)
        love.graphics.setColor(1, 1, 1, 1)
    end
    objectsManager.actors = { master, figure, stoneItem }
    objectsManager.onGround = wallbreak.drawGround
end

-- Kane: the player. His feet's middle, and putting him somewhere (the scene moves him itself while it has him)
local function kane()
    return player.x + 6, player.y + 1
end

local function kaneAt(x, y)
    player.x, player.y = x - 6, y - 1
    if world:hasItem(player) then
        world:update(player, player.x, player.y)
    end
end

local function kaneAnim(kind, dir)
    player.pose = nil
    player.setDir(dir)
    local want, old = player.animations[kind .. "_" .. dir], player.anim
    if want ~= old then
        if want.isWalk and old and old.isWalk then
            want.position, want.timer = old.position, old.timer -- turning while walking: the same step
        elseif want.isWalk then
            want:gotoFrame(1)
        end
        player.anim = want
    end
    player.isMoving = kind == "walk"
end

local DIR_ROW = { down = 1, down_right = 2, right = 3, up_right = 4, up = 5, up_left = 6, left = 7, down_left = 8 }

-- part of his standing frame for a direction: rows y0 .. y0 + h - 1
local function frameQuad(dir, y0, h)
    return love.graphics.newQuad(0, (DIR_ROW[dir] - 1) * 40 + y0, 32, h, player.spriteSheet:getDimensions())
end

-- lying on his side, his head to the west: his standing frame turned
local function lie()
    player.pose = { image = player.sheet, quad = frameQuad("left", 0, 40), r = -math.pi / 2, ox = 16, oy = 26, dx = 2, dy = 4,
        noShadow = false }
    player.isMoving = false
end

-- crouching: his body 4 px lower over his boots, the knees bent under it
local function crouch(dir)
    player.pose = { image = player.sheet, ox = 16, parts = {
        { quad = frameQuad(dir, 33, 7), oy = 30.5 - 33 },
        { quad = frameQuad(dir, 0, 31), oy = 30.5, dy = 4 },
    } }
    player.isMoving = false
end

-- ------------------------------------------------------------------ the script's clock
-- The script runs as tasks (coroutines), each resumed once a frame. A retry starts the stage over from inside a task:
-- resetTasks() stops every task running now at its next step (the tasks spawned after it run on).
local tasks = {}
local generation = 0
local frameDt, frameReal, clock = 0, 0, 0

local function spawn(fn)
    tasks[#tasks + 1] = { co = coroutine.create(fn), gen = generation }
end

local function resetTasks()
    generation = generation + 1
end

local function wait(t)
    local s = 0
    while s < t do
        coroutine.yield()
        s = s + frameDt
    end
end

local function waitReal(t)
    local s = 0
    while s < t do
        coroutine.yield()
        s = s + frameReal
    end
end

local function waitUntil(f)
    while not f() do
        coroutine.yield()
    end
end

-- fn(p) every frame for t s of the scene's time, p from 0 to 1
local function during(t, fn)
    local s = 0
    while s < t do
        fn(s / t)
        coroutine.yield()
        s = s + frameDt
    end
    fn(1)
end

-- someone walks along points at a speed (px/s); Kane with his walk. The figure's walk stops once the race moves it.
local function walk(who, points, speed)
    for _, p in ipairs(points) do
        while true do
            if who ~= "kane" and who.inRace then
                return
            end
            local x, y
            if who == "kane" then
                x, y = kane()
            else
                x, y = who.x, who.y
            end
            local d = dist(x, y, p[1], p[2])
            if d < 0.5 then
                break
            end
            local step = math.min(d, speed * frameDt)
            local nx, ny = x + (p[1] - x) / d * step, y + (p[2] - y) / d * step
            if who == "kane" then
                kaneAnim("walk", player.dirFromVector(p[1] - x, p[2] - y))
                kaneAt(nx, ny)
                player.anim:update(frameDt)
            else
                who.x, who.y = nx, ny
                who.z = math.abs(math.sin(clock * 11)) * 0.9 -- a step's bob
            end
            coroutine.yield()
        end
    end
    if who == "kane" then
        kaneAnim("idle", player.dir)
    else
        who.z = 0
    end
end

-- ------------------------------------------------------------------ time, camera, lines, the screen
local slowTarget, slowRate, stopTimer = 1, 8, 0

local function slow(target, rate)
    slowTarget, slowRate = target, rate or 8
end

local function hitStop(t)
    stopTimer = math.max(stopTimer, t)
end

local function look(x, y, rate, zoom)
    playerCamera.focus = { x = x, y = y, rate = rate or 4 }
    if zoom then
        playerCamera.zoomMul = zoom
    end
end

local function cut(x, y) -- the camera there at once
    look(x, y)
    playerCamera.baseX, playerCamera.baseY = x, y
    playerCamera.cam:lookAt(x, y)
end

local line           -- what is being said: {who, text, t, cps, hold, big, stopAt, shown, done}
local fade = { a = 0, target = 0, speed = 2 }
local caption        -- a small line at the bottom of the screen
local danger, dangerShown = 0, 0
local phase          -- "opening", "run", "strike" (too late: it goes for him), "caught", "west" (round in time: the
                     -- wall bursts beside him, the master's dropkick), "bridge", "end"
local race

local function say(who, text, opts)
    opts = opts or {}
    line = { who = who, text = text, t = 0, cps = opts.cps or 30, hold = opts.hold or 1.0, big = opts.big,
        stopAt = opts.stopAt, shown = 0 }
    return line
end

local function waitLine()
    local l = line
    waitUntil(function() return line ~= l or l.done end)
end

local function fadeTo(a, seconds)
    fade.target, fade.speed = a, 1 / math.max(0.01, seconds)
end

-- ------------------------------------------------------------------ setting the stage
local function reloadMap()
    -- loading the map again puts everything back: the walls, the master's prop, the boulder
    require("src/gameplay/worldmanager").teleport("reload")
    wallbreak.load()
    for _, e in ipairs(objectsManager.trees) do
        if e.name == "master" then
            -- he is played by the scene's master now
            for i, other in ipairs(objectsManager.trees) do
                if other == e then
                    table.remove(objectsManager.trees, i)
                    break
                end
            end
            break
        end
    end
    makeCast()
end

local function takeControl()
    player.scripted, player.noMove = true, true
    player.isMoving = false
end

local function giveControl()
    player.scripted, player.noMove, player.pose = false, false, nil
end

-- the wall cells tremble (their tiles jitter a pixel) for t s, dust trickling from the joints
local function tremble(cells, t)
    local entries = {}
    for _, e in ipairs(objectsManager.trees) do
        for _, c in ipairs(cells) do
            if e.layerName == "stonewall" and e.cellX == c[1] and math.abs(e.cellY - c[2]) <= 1 then
                entries[#entries + 1] = { e = e, x = e.x }
            end
        end
    end
    fx.play("rip", cells[1][1] * 16 + 8, cells[1][2] * 16 + 8, 0.7, 0.75)
    local s = 0
    while s < t do
        for _, j in ipairs(entries) do
            j.e.x = j.x + (math.random() < 0.5 and -1 or (math.random() < 0.5 and 1 or 0))
        end
        if math.random() < 0.3 then
            local c = cells[math.random(#cells)]
            fx.dust(c[1] * 16 + 4, c[2] * 16 + math.random(0, 15), -fx.rand(4, 10), fx.rand(-2, 2), fx.rand(0.4, 0.7))
        end
        coroutine.yield()
        s = s + frameDt
    end
    for _, j in ipairs(entries) do
        j.e.x = j.x
    end
end

-- ------------------------------------------------------------------ the race (after "RUN!")
local caught, ambush, strike, stageRun

local function inYard(x, y)
    return x > YARD.x0 and x < YARD.x1 and y > YARD.y0 and y < YARD.y1
end

-- what the figure walks round: the map's solid things (not the player, not the scene's people)
local function mapSolid(item)
    return type(item) == "table" and item.layer ~= nil and item.properties ~= nil
end

-- its feet's box at (x, y) is in something solid
local function blocked(x, y)
    local _, len = world:queryRect(x - 5, y - 2, 10, 3, mapSolid)
    return len > 0
end

-- nothing solid between two points, for something as wide as the figure
local function clear(x1, y1, x2, y2)
    local d = dist(x1, y1, x2, y2)
    if d < 1 then
        return true
    end
    local ox, oy = -(y2 - y1) / d * 4, (x2 - x1) / d * 4
    for k = -1, 1 do
        local _, len = world:querySegment(x1 + ox * k, y1 - 1 + oy * k, x2 + ox * k, y2 - 1 + oy * k, mapSolid)
        if len > 0 then
            return false
        end
    end
    return true
end

-- how far someone is from a point, up and down counting 1 / 0.8: everyone walks 0.8 as fast up and down (the view is
-- foreshortened), Kane too
local function gap(a, tx, ty)
    return math.sqrt((tx - a.x) ^ 2 + ((ty - a.y) / 0.8) ^ 2)
end

-- Someone moves towards (tx, ty) at v px/s (up and down 0.8 of that). With `solid` the map's solid things stop him and
-- he slides along them. Returns how far he still has to go.
local function moveTowards(a, tx, ty, v, dt, solid)
    local d = gap(a, tx, ty)
    if d < 0.01 then
        return 0
    end
    local step = math.min(d, v * dt)
    local nx, ny = a.x + (tx - a.x) / d * step, a.y + (ty - a.y) / d * step
    if solid and not blocked(a.x, a.y) and blocked(nx, ny) then
        -- along whichever way is free, with the whole step
        local sx = a.x + (tx > a.x and 1 or -1) * math.min(math.abs(tx - a.x), step)
        local sy = a.y + (ty > a.y and 1 or -1) * math.min(math.abs(ty - a.y), step * 0.8)
        if math.abs(tx - a.x) > 0.5 and not blocked(sx, a.y) then
            nx, ny = sx, a.y
        elseif math.abs(ty - a.y) > 0.5 and not blocked(a.x, sy) then
            nx, ny = a.x, sy
        else
            nx, ny = a.x, a.y
        end
    end
    a.x, a.y = nx, ny
    return d - step
end

-- the figure's speed: up to `top`, speeding up at FIGURE_ACCEL; it slows down as it gets where it goes, so it never
-- runs past it (and it stops when he stops)
local function figureSpeed(top, left, dt)
    local want = math.min(top, left * 6)
    race.fv = want > race.fv and math.min(want, race.fv + FIGURE_ACCEL * dt) or want
    figure.z = math.abs(math.sin(clock * (7 + race.fv / 14))) * math.min(1.5, race.fv / 60) -- its steps
    return race.fv
end

-- the way he went (the figure follows it where it can't see him)
local function recordTrail(kx, ky)
    local trail = race.trail
    local last = trail[#trail]
    if not last or dist(last[1], last[2], kx, ky) >= 2 then
        trail[#trail + 1] = { kx, ky }
    end
end

-- Where it goes to get him: straight at him when nothing solid is between them, else to the newest point of the way he
-- went that it can see (so the hut or the boulder never keep it from him)
local function chaseTarget(kx, ky, v)
    local trail = race.trail
    if clear(figure.x, figure.y, kx, ky) then
        race.ki = #trail
        return kx, ky
    end
    race.scan = race.scan - frameDt
    if race.scan <= 0 then
        race.scan = 0.1
        for j = #trail, math.max(race.ki + 1, #trail - 150), -1 do
            if clear(figure.x, figure.y, trail[j][1], trail[j][2]) then
                race.ki = j
                break
            end
        end
    end
    -- on along it past the points it reaches this step (so it never stops at one: it would crawl)
    race.ki = math.max(1, math.min(race.ki, #trail))
    local reach = (v or 0) * frameDt + 2
    while race.ki < #trail and dist(figure.x, figure.y, trail[race.ki][1], trail[race.ki][2]) < reach do
        race.ki = race.ki + 1
    end
    local p = trail[race.ki]
    return p[1], p[2]
end

local function startRace()
    phase = "run"
    local kx, ky = kane()
    race = { seg = 1, t = 0, trail = { { kx, ky } }, ki = 1, scan = 0, fv = 0, mv = 0, left = 0, mode = "wait" }
    giveControl()
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
end

local function updateRace(dt)
    local kx, ky = kane()
    local p, seg, off = project(routeSegs, kx, ky, race.seg)
    race.seg = seg
    race.t = race.t + dt
    recordTrail(kx, ky)
    local inside = inYard(kx, ky)
    -- how late he is: when he would get to the end at a good pace from here (back to his way first, if he left it),
    -- against when he has to be there
    local arriveK = race.t + (routeLen - p + math.max(0, off - OFF_ROUTE)) / KANE_PACE
    local due = REACT + routeLen / KANE_PACE + BUDGET
    race.left = due - arriveK
    danger = math.max(0, math.min(1, (arriveK - (due - DANGER_SPAN)) / DANGER_SPAN))
    if arriveK > due then
        strike()
        return
    end
    -- the figure: it stands in the hole a moment, then goes for him in the yard; once he is out it runs along the
    -- inside of the wall level with him
    if race.t > FIGURE_WAIT then
        figure.inRace = true -- (its walk in through the hole stops)
        local tx, ty, v
        if inside then
            -- (it slows down only as it gets to him, not at each point of his way it follows)
            v = figureSpeed(CHASE_SPEED, gap(figure, kx, ky), dt)
            tx, ty = chaseTarget(kx, ky, v)
            race.mode = "chase"
        else
            tx, ty = math.max(LOOP.x0, math.min(LOOP.x1, kx)), math.max(LOOP.y0, math.min(LOOP.y1, ky))
            v = figureSpeed(SHADOW_SPEED, gap(figure, tx, ty), dt)
            race.mode = "beside"
        end
        moveTowards(figure, tx, ty, v, dt, true)
    end
    if dist(kx, ky, figure.x, figure.y) < CATCH then
        caught()
        return
    end
    -- round in time: on the west road, almost at the turn to the bridge, with it level with him behind the wall
    if not inside and p >= routeLen - AMBUSH_AT and figure.x <= LOOP.x0 + 4 and math.abs(figure.y - ky) < 24 then
        ambush()
        return
    end
    -- the camera: on him, leaning a little towards it
    local w = math.max(0, 1 - dist(kx, ky, figure.x, figure.y) / 360) * 0.3
    look(kx + (figure.x - kx) * w, ky - 10 + (figure.y - ky) * w, 6, 1)
end

-- caught: it has him; the scene goes back to "RUN!"
caught = function()
    phase = "caught"
    takeControl()
    danger = 1
    spawn(function()
        slow(0.4, 10)
        local kx, ky = kane()
        local x0, y0 = figure.x, figure.y
        during(0.18, function(p)
            figure.x, figure.y = lerp(x0, kx + 5, p), lerp(y0, ky - 2, p)
        end)
        figure.flash = 0.1
        fx.shake(0.5)
        fx.play("soft", kx, ky, 1, 0.6)
        lie()
        waitReal(0.35)
        fadeTo(1, 0.6)
        waitReal(0.9)
        slow(1, 99)
        fadeTo(0, 0.5)
        stageRun() -- this task stops here (resetTasks)
    end)
end

-- where a kick from (x, y) at height z lands it: worked out like its flight (drag, gravity, the gorge's ledges)
local function kickLanding(x, y, z, vx, vy)
    local a, vz, h = { x = x, y = y, z = z, level = cliffs.levelAt(x, y) }, 70, 1 / 60
    for _ = 1, 300 do
        local drag = math.exp(-KICK_DRAG * h)
        vx, vy = vx * drag, vy * drag
        local px, py = a.x, a.y
        a.x, a.y = a.x + vx * h, a.y + vy * h
        wallbreak.overEdge(a, px, py)
        vz = vz - 380 * h
        a.z = a.z + vz * h
        if a.z <= 0 then
            break
        end
    end
    return a.x, a.y
end

-- the kick: into the river below (the hole can be anywhere along the west wall: the first of a few ways that lands it
-- in the water)
local function aimKick(x, y, z)
    for _, vy in ipairs({ KICK[2], -120, -60, -150, -30, -180, 0, -210, 30, -240 }) do
        local lx, ly = kickLanding(x, y, z, KICK[1], vy)
        if water.isWater(lx, ly) then
            return KICK[1], vy
        end
    end
    return KICK[1], KICK[2]
end

-- The kick: it flies off over the road and down the gorge into the river, the master drops onto the road, and Kane
-- is up again
local function kick()
    hitStop(0.12)
    danger = 0
    figure.flash = 0.14
    fx.shake(0.9)
    fx.play("soft", figure.x, figure.y, 1, 0.55)
    fx.play("land", figure.x, figure.y, 0.8, 1.25)
    fx.ring(figure.x, figure.y, 3, 26, 0.5, 0.25, { 1, 1, 1 }, 0.8)
    fx.star(figure.x + 4, figure.y - 16)
    for _ = 1, 6 do
        fx.dust(figure.x + fx.rand(-4, 4), figure.y, fx.rand(-60, -20), fx.rand(-20, 0), fx.rand(0.4, 0.7))
    end
    slow(1, 6)
    playerCamera.zoomRate = 4
    -- he stays down until it has flown past him, over his head; then he is up and his own again
    spawn(function()
        local kx, t = kane(), 0
        while figure.x > kx - 8 and t < 0.5 do
            t = t + frameReal
            coroutine.yield()
        end
        kaneAnim("idle", "right")
        giveControl()
    end)
    -- it flies off over the road and down into the gorge, ledge after ledge (wallbreak.overEdge), tumbling
    local z0 = math.max(figure.z, 6)
    local kvx, kvy = aimKick(figure.x, figure.y, z0)
    spawn(function()
        local vx, vy, vz = kvx, kvy, 70
        figure.level = cliffs.levelAt(figure.x, figure.y)
        figure.z = z0
        while true do
            local drag = math.exp(-KICK_DRAG * frameDt)
            vx, vy = vx * drag, vy * drag
            local px, py = figure.x, figure.y
            figure.x, figure.y = figure.x + vx * frameDt, figure.y + vy * frameDt
            wallbreak.overEdge(figure, px, py)
            figure.r = figure.r - 9 * frameDt
            vz = vz - 380 * frameDt
            figure.z = figure.z + vz * frameDt
            if figure.z <= 0 then
                break
            end
            coroutine.yield()
        end
        -- down below: on its back, or into the river
        figure.z = 0
        local turn = figure.r % (2 * math.pi)
        figure.r = (turn < math.pi) and math.pi / 2 or -math.pi / 2
        if water.isWater(figure.x, figure.y) then
            fx.splash(figure.x, figure.y, 16, vx, vy, 1, 1, 0.75)
            during(0.7, function(p)
                figure.alpha = 1 - p
                figure.z = -6 * p
            end)
            figure.hidden = true
        else
            fx.play("land", figure.x, figure.y, 0.9, 0.7)
            fx.shake(0.25)
            for side = -1, 1, 2 do
                fx.dust(figure.x + side * 8, figure.y, side * 16, -2, 0.7, 1)
            end
            eyes = 3 -- its eyes go dark
        end
    end)
    -- the master drops onto the road and is up again
    local x1, y1, z1 = master.x, master.y, master.z
    during(0.28, function(p)
        master.x, master.y = lerp(x1, x1 - 10, p), lerp(y1, y1 + 4, p)
        master.z = lerp(z1, 0, p * p)
        master.r = lerp(1.3, 0, p)
    end)
    fx.dust(master.x - 4, master.y, -12, 2, 0.5)
    fx.dust(master.x + 4, master.y, 12, 2, 0.5)
    fx.play("skid", master.x, master.y, 0.6, 1.1)
    race.trail = {}
    phase = "bridge"
    playerCamera.focus = nil
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
end

-- He made it round: the west wall bursts right beside him and the figure comes out at him. He flinches back and
-- freezes; it walks at him, the edges of the screen beat, the camera closes in, and right in front of him it rears up
-- to strike: he is cooked, he thinks. But the master, up again when the wall went, is already running across the
-- yard, faster and faster (the camera pulls back to show him coming), and he flies through the hole at full speed and
-- dropkicks it just as it rears up.
ambush = function()
    phase = "west"
    local kx, ky = kane()
    local w = WALLS.west
    -- the hole's middle on the line it will stand on in front of him (the master flies through it along that line)
    local r0 = math.max(w.ranges[1][1], math.min(w.ranges[1][2], math.floor((ky + STAND_OFF[2]) / 16 + 0.5) - 1))
    local hx, hy = wallbreak.burst({ { w.col, r0 }, { w.col, r0 + 1 } }, -1, 0, { power = 230 })
    hitStop(0.06)
    takeControl()
    danger = 1
    local beat = {}
    race.beat = beat
    -- he flinches back from it and freezes there, crouching, facing it
    spawn(function()
        kaneAnim("idle", "right")
        during(0.16, function(p)
            kaneAt(lerp(kx, kx - FLINCH, 1 - (1 - p) ^ 2), ky)
        end)
        crouch("right")
    end)
    -- it: out of the hole through the dust, its eyes flaring; then slowly at him; right in front of him it rears up
    spawn(function()
        local fx0, fy0 = figure.x, figure.y
        figure.flash = 0.15
        during(0.45, function(p)
            local e = 1 - (1 - p) ^ 2
            figure.x, figure.y = lerp(fx0, hx - 16, e), lerp(fy0, hy, e)
            figure.z = math.sin(p * math.pi) * 1.5
        end)
        wait(0.3)
        local rearing = false
        while not beat.leap do
            local kx2, ky2 = kane()
            local tx, ty = kx2 + STAND_OFF[1], ky2 + STAND_OFF[2]
            if not rearing and gap(figure, tx, ty) > 0.5 then
                moveTowards(figure, tx, ty, FIGURE_STALK, frameDt, false)
                figure.z = math.abs(math.sin(clock * 5)) * 0.8
                figure.r = lerp(figure.r, -0.12, math.min(1, frameDt * 4))
            else
                -- right in front of him: it rears up to strike, slowly, and trembles there
                rearing = true
                figure.z = math.min(4, figure.z + 6 * frameDt)
                figure.r = math.min(0.2, figure.r + 0.5 * frameDt)
                if figure.z >= 4 then
                    figure.r = 0.2 + fx.rand(-0.04, 0.04)
                end
            end
            coroutine.yield()
        end
    end)
    -- the master: up when the wall goes, and after it, faster and faster (between the training posts or north of
    -- them), to where he leaps from: LEAP px before his feet meet it
    spawn(function()
        wait(MASTER_DELAY)
        during(0.2, function(t) master.r = lerp(-1.5, 0, t) end)
        local v, puff = 0, 0
        local via = { 1800, hy >= 300 and 313 or 272 }
        while true do
            v = math.min(MASTER_TOP, v + MASTER_ACCEL * frameDt)
            local lx, ly = figure.x + 7 + LEAP, figure.y
            local past = master.x <= via[1] + 2
            local left = moveTowards(master, past and lx or via[1], past and ly or via[2], v, frameDt, false)
            beat.masterLeft = past and left or left + gap({ x = via[1], y = via[2] }, lx, ly)
            local s = v / MASTER_TOP
            master.z = math.abs(math.sin(clock * (9 + 8 * s))) * (0.8 + 0.8 * s)
            master.r = -0.2 * s -- leaning into his run
            puff = puff - frameDt
            if puff <= 0 then
                puff = 0.08
                fx.dust(master.x + 4, master.y, 18 * s, fx.rand(-3, 3), 0.25 + 0.2 * s)
            end
            if past and left < 1 then
                break
            end
            coroutine.yield()
        end
        -- the leap: at full speed, feet first, through the hole
        beat.leap = true
        local mx0, my0, mz0, mr0 = master.x, master.y, master.z, master.r
        during(LEAP_TIME, function(p)
            -- his feet (the point he turns round) at its side, at its middle
            master.x, master.y = lerp(mx0, figure.x + 7, p), lerp(my0, figure.y - 1, p)
            master.z = lerp(mz0, 0, p) + math.sin(p * math.pi) * 10 + (11 + figure.z) * p
            master.r = lerp(mr0, 1.3, math.min(1, p * 1.5))
        end)
        kick()
    end)
    -- the camera: on him and it, closing in slowly; when the master is near, back and over to the hole, so you see
    -- him coming
    spawn(function()
        playerCamera.zoomRate = 1.5
        while not beat.leap do
            local kx2, ky2 = kane()
            if beat.masterLeft and beat.masterLeft < REVEAL then
                playerCamera.zoomRate = 4
                look(lerp((kx2 + figure.x) / 2, hx + 40, 0.6), (ky2 + hy) / 2 - 12, 5, 1.2)
            else
                look((kx2 + figure.x) / 2, (ky2 + figure.y) / 2 - 12, 3, 1.55)
            end
            coroutine.yield()
        end
    end)
end

-- Too late, or the wrong way: it goes for him. In the yard it runs at him. Outside it breaks through the wall between
-- them, right beside him (or comes out of the gate or the east hole, when one is right there). The master is too far.
strike = function()
    phase = "strike"
    danger = 1
    figure.inRace = true
    local kx, ky = kane()
    local s = { stage = "run" }
    race.strike, race.ki, race.scan, race.mode = s, 0, 0, "strike"
    if inYard(kx, ky) then
        return
    end
    -- the side of the yard he is beyond (at a corner, the one he is further beyond)
    local side, over
    for _, o in ipairs({ { "west", YARD.x0 - kx }, { "east", kx - YARD.x1 }, { "north", YARD.y0 - ky },
        { "south", ky - YARD.y1 } }) do
        if not over or o[2] > over then
            side, over = o[1], o[2]
        end
    end
    local wall = WALLS[side]
    local along = wall.row and kx or ky -- where he is along that wall
    local mid
    if wall.gap and math.abs(along - wall.gap) <= 40 then
        mid = wall.gap
    else
        -- two cells with their middle where he is, as near as the wall allows
        local want, c = math.floor(along / 16 + 0.5) - 1, nil
        for _, r in ipairs(wall.ranges) do
            local cc = math.max(r[1], math.min(r[2], want))
            if not c or math.abs(cc - want) < math.abs(c - want) then
                c = cc
            end
        end
        mid = (c + 1) * 16
        s.cells = wall.row and { { c, wall.row }, { c + 1, wall.row } } or { { wall.col, c }, { wall.col, c + 1 } }
    end
    -- the hole's (or the gap's) middle on the wall's line, and a step in from it and out of it
    local lx = wall.row and mid or wall.col * 16 + 8
    local ly = wall.row and wall.row * 16 + 8 or mid
    s.n = wall.n
    s.inX, s.inY = lx - wall.n[1] * 16, ly - wall.n[2] * 16
    s.outX, s.outY = lx + wall.n[1] * 16, ly + wall.n[2] * 16
    s.stage = "to"
end

local function updateStrike(dt)
    local kx, ky = kane()
    local s = race.strike
    race.t = race.t + dt
    recordTrail(kx, ky)
    danger = 1
    race.mode = "strike: " .. s.stage
    if s.stage == "to" then
        -- to the wall, inside it, level with him
        if moveTowards(figure, s.inX, s.inY, STRIKE_SPEED, dt, false) < 0.5 then
            if s.cells then
                s.stage = "break"
                spawn(function()
                    figure.flash = 0.12
                    tremble(s.cells, 0.12)
                    wallbreak.burst(s.cells, s.n[1], s.n[2], { power = 230 })
                    s.stage = "out"
                end)
            else
                s.stage = "out"
            end
        end
    elseif s.stage == "out" then
        if moveTowards(figure, s.outX, s.outY, STRIKE_SPEED, dt, false) < 0.5 then
            s.stage = "run"
        end
    elseif s.stage == "run" then
        local tx, ty = chaseTarget(kx, ky, STRIKE_SPEED)
        moveTowards(figure, tx, ty, STRIKE_SPEED, dt, true)
    end
    figure.z = s.stage == "break" and 0 or math.abs(math.sin(clock * 16)) * 1.5
    if dist(kx, ky, figure.x, figure.y) < CATCH then
        caught()
        return
    end
    look((kx + figure.x) / 2, (ky + figure.y) / 2 - 10, 6, 1.2)
end

-- the master follows Kane over the bridge, a little behind him on the way he went
local function updateBridge(dt)
    local kx, ky = kane()
    local trail = race.trail
    local last = trail[#trail]
    if not last or dist(last[1], last[2], kx, ky) >= 2 then
        trail[#trail + 1] = { kx, ky }
    end
    -- the point on his trail 26 px behind him
    local tx, ty, back = kx, ky, 0
    for i = #trail, 2, -1 do
        back = back + dist(trail[i][1], trail[i][2], trail[i - 1][1], trail[i - 1][2])
        tx, ty = trail[i - 1][1], trail[i - 1][2]
        if back >= 26 then
            break
        end
    end
    local d = dist(master.x, master.y, tx, ty)
    if d > 0.5 then
        local step = math.min(d, 115 * dt)
        master.x, master.y = master.x + (tx - master.x) / d * step, master.y + (ty - master.y) / d * step
        master.z = math.abs(math.sin(clock * 12)) * 1
    else
        master.z = 0
    end
    if kx < BRIDGE_END and phase == "bridge" then
        phase = "end"
        spawn(function()
            fadeTo(1, 1.2)
            waitReal(1.3)
            caption = { text = "to be continued", t = 0 }
            waitReal(1.8)
            caption = nil
            chase.stop()
            fadeTo(0, 0.6)
        end)
    end
end

-- ------------------------------------------------------------------ the scene
-- "RUN!": the stage as it is right after the east wall burst, at once (a retry, or shift + F1)
stageRun = function()
    resetTasks()
    line, caption = nil, nil
    reloadMap()
    local entry = objectsManager.takeRock(BOULDER[1], BOULDER[2], 30)
    if entry then
        rockthrow.place(entry, THROW_AT[1] - (entry.box.x + entry.box.w / 2), THROW_AT[2] - (entry.box.y + entry.box.h / 2))
    end
    wallbreak.burst(EAST_HOLE, -1, 0, { instant = true })
    master.x, master.y, master.r = MASTER_HIT[1], MASTER_HIT[2], -1.5
    figure.hidden, figure.x, figure.y, figure.alpha, figure.r = false, FIGURE_IN[1], FIGURE_IN[2], 1, 0
    eyes = 1
    takeControl()
    kaneAt(KANE_COVER[1], KANE_COVER[2])
    kaneAnim("idle", "right")
    cut(KANE_COVER[1] - 10, KANE_COVER[2] - 14)
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    danger, dangerShown = 0, 0
    say(master, "RUN!", { big = true, cps = 99, hold = 1.0 })
    startRace()
end

local function opening()
    phase = "opening"
    reloadMap()
    takeControl()
    -- the master waits in the gateway; Kane comes up the road to him
    master.x, master.y = MASTER_GATE[1], MASTER_GATE[2]
    kaneAt(KANE_ROAD[1][1], KANE_ROAD[1][2])
    kaneAnim("idle", "right")
    cut(1830, 410)
    playerCamera.zoomMul = 1.3
    look((KANE_GATE[1] + MASTER_GATE[1]) / 2, (KANE_GATE[2] + MASTER_GATE[2]) / 2 - 14, 2, 1.45)
    walk("kane", { KANE_ROAD[2], KANE_GATE }, 80)
    kaneAnim("idle", "right")
    wait(0.3)
    say(master, "Kane. Good, you came.", { hold = 0.6 })
    waitLine()
    say(master, "Here.", { hold = 0.3 })
    waitLine()
    -- the stone: from his hand into Kane's
    do
        local kx, ky = kane()
        stoneItem.hidden = false
        during(0.5, function(p)
            stoneItem.x, stoneItem.y = lerp(master.x - 2, kx + 2, p), lerp(master.y, ky, p)
            stoneItem.z = lerp(12, 10, p) + math.sin(p * math.pi) * 6
            stoneItem.baseY = stoneItem.y + 1
        end)
        stoneItem.hidden = true
        fx.ring(kx, ky, 2, 12, 0.5, 0.35, GLOW, 0.7)
    end
    wait(0.4)
    say(master, "We don't have much time.", { hold = 0.7 })
    waitLine()
    say(master, "I need you to never put a stone in your body.", { cps = 26, hold = 1.2 })
    waitLine()
    wait(0.6)

    -- a boulder outside the east wall is taken by the power; the figure, out of sight behind the pines, throws it
    local entry = objectsManager.takeRock(BOULDER[1], BOULDER[2], 30)
    local landed = false
    local rock = rockthrow.start(entry, { from = FIGURE_START, target = THROW_AT, time = THROW_TIME, hold = 0.45,
        onLand = function(r, x, y)
            landed = true
            hitStop(0.07)
            slow(1, 10)
            fx.shake(0.6)
            look((x + MASTER_DOWN[1]) / 2, y - 12, 4, 1.3)
        end })
    spawn(function()
        wait(0.2)
        say(master, "!", { cps = 99, hold = 0.8 })
        wait(0.15)
        kaneAnim("idle", "right") -- Kane looks up too
    end)
    -- the camera drifts over to the light behind the wall
    look(lerp(KANE_GATE[1], BOULDER[1], 0.55), lerp(KANE_GATE[2], BOULDER[2], 0.55) - 22, 2.2, 1.3)
    waitUntil(function() return rock.phase == "fly" end)

    -- it comes: slow, and the master throws himself at Kane
    slow(0.3, 7)
    look(KANE_GATE[1] + 4, KANE_GATE[2] - 14, 9, 1.6)
    local mx0, my0 = master.x, master.y
    during(0.22, function(p)
        master.x, master.y = lerp(mx0, KANE_GATE[1] + 9, p * p), lerp(my0, KANE_GATE[2] - 3, p * p)
        master.r = -0.4 * p
    end)
    fx.play("soft", KANE_GATE[1], KANE_GATE[2], 0.8, 0.8)
    local kx0, ky0 = kane()
    lie()
    local mx1, my1 = master.x, master.y
    during(0.3, function(p)
        local e = 1 - (1 - p) ^ 2
        kaneAt(lerp(kx0, KANE_DOWN[1], e), lerp(ky0, KANE_DOWN[2], e))
        master.x, master.y = lerp(mx1, MASTER_DOWN[1], e), lerp(my1, MASTER_DOWN[2], e)
        master.r = lerp(-0.4, -1.45, e)
    end)
    fx.play("skid", KANE_DOWN[1], KANE_DOWN[2], 0.5, 1.2)
    for side = -1, 1, 2 do
        fx.dust(KANE_DOWN[1] + side * 8, KANE_DOWN[2], side * 14, 2, 0.5)
    end
    waitUntil(function() return landed end)

    -- up again, and behind the wall
    wait(0.45)
    crouch("right")
    spawn(function()
        during(0.25, function(p) master.r = lerp(-1.45, 0, p) end)
    end)
    wait(0.3)
    kaneAnim("idle", "right")
    say(master, "Take cover!", { hold = 0.4 })
    -- in through the gate (past the boulder's east side) and over to the east wall; Kane a moment after him, taking
    -- it in
    spawn(function() walk(master, { { 1876, 420 }, { 1876, 358 }, { 2004, 304 }, MASTER_COVER }, 105) end)
    -- the camera goes with them, on the two of them, until Kane is in cover
    local running = true
    spawn(function()
        while running do
            local kx, ky = kane()
            look((kx * 2 + master.x) / 3, (ky * 2 + master.y) / 3 - 14, 5, 1.3)
            coroutine.yield()
        end
    end)
    wait(0.55)
    walk("kane", { { 1874, 426 }, { 1874, 354 }, { 1990, 326 }, KANE_COVER }, 100)
    running = false
    crouch("left")
    look(KANE_COVER[1] + 22, (KANE_COVER[2] + MASTER_COVER[2]) / 2 - 22, 2.5, 1.45)

    -- the figure comes out from behind the pines and walks slowly to the wall while he talks
    figure.hidden, figure.x, figure.y = false, FIGURE_START[1], FIGURE_START[2]
    local talk = 5.6
    local talkStart = clock
    spawn(function()
        local way = dist(FIGURE_START[1], FIGURE_START[2], 2120, 262) + dist(2120, 262, FIGURE_WALL[1], FIGURE_WALL[2])
        walk(figure, { { 2120, 262 }, FIGURE_WALL }, way / talk)
    end)
    wait(0.3)
    say(master, "Stay down.", { hold = 0.9 })
    waitLine()
    say(master, "Whatever happens...", { hold = 0.5 })
    waitLine()
    -- the last line is cut off by the wall right as the figure gets there
    local warning = "...you keep that stone safe. With your life."
    local stopAt = #"...you keep that stone safe. With your li"
    waitUntil(function() return clock - talkStart >= talk - stopAt / 24 end)
    say(master, warning, { cps = 24, stopAt = stopAt })
    spawn(function()
        waitUntil(function() return line and line.shown >= 14 end)
        tremble(EAST_HOLE, (stopAt - 14) / 24)
    end)
    waitUntil(function() return line and line.shown >= stopAt end)

    -- the wall bursts on him, the figure walks through
    line = nil
    figure.x, figure.y = FIGURE_WALL[1], FIGURE_WALL[2]
    wallbreak.burst(EAST_HOLE, -1, 0, { power = 240 })
    hitStop(0.05)
    slow(0.25, 12)
    look(2028, 268, 8, 1.7)
    kaneAnim("idle", "right")
    crouch("right")
    spawn(function() walk(figure, { FIGURE_IN }, 34) end)
    local mx2, my2 = master.x, master.y
    fx.play("soft", mx2, my2, 0.9, 0.7)
    during(0.45, function(p)
        local e = 1 - (1 - p) ^ 2
        master.x, master.y = lerp(mx2, MASTER_HIT[1], e), lerp(my2, MASTER_HIT[2], e)
        master.z = math.sin(p * math.pi) * 10
        master.r = lerp(0, -1.5, e)
    end)
    fx.dust(MASTER_HIT[1], MASTER_HIT[2], -10, 0, 0.6)
    fx.play("skid", MASTER_HIT[1], MASTER_HIT[2], 0.6, 0.9)
    waitReal(0.7)
    slow(1, 5)
    kaneAnim("idle", "right")
    say(master, "RUN!", { big = true, cps = 99, hold = 1.0 })
    startRace()
end

function chase.start(fromRun)
    if not currentWorld or not player then
        return
    end
    chase.active = true
    resetTasks()
    tasks, line, caption = {}, nil, nil
    danger, dangerShown = 0, 0
    fade.a, fade.target = 0, 0
    clock = 0
    slow(1, 99)
    game.timeScale = 1
    if fromRun then
        spawn(stageRun)
    else
        spawn(opening)
    end
end

function chase.stop()
    chase.active = false
    phase = nil
    giveControl()
    playerCamera.focus = nil
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    game.timeScale = 1
    slow(1, 99)
    danger = 0
    line = nil
    -- the map as it was (the walls whole, the master back at his place); he stays where he is
    require("src/gameplay/worldmanager").teleport("reload")
    objectsManager.actors = {}
    objectsManager.onGround = nil
    wallbreak.load()
end

function chase.update(dt, realDt)
    -- the fade runs on real time, and also after the scene has stopped (the screen comes back from black)
    if fade.a < fade.target then
        fade.a = math.min(fade.target, fade.a + fade.speed * realDt)
    elseif fade.a > fade.target then
        fade.a = math.max(fade.target, fade.a - fade.speed * realDt)
    end
    if not chase.active then
        return
    end
    frameDt, frameReal = dt, realDt
    clock = clock + dt
    -- slow motion and hit stops run on real time
    if stopTimer > 0 then
        stopTimer = stopTimer - realDt
        game.timeScale = 0.02
    else
        game.timeScale = game.timeScale + (slowTarget - game.timeScale) * math.min(1, slowRate * realDt)
        if math.abs(game.timeScale - slowTarget) < 0.01 then
            game.timeScale = slowTarget
        end
    end
    local list = tasks
    tasks = {}
    for _, t in ipairs(list) do
        if t.gen == generation then
            local ok, err = coroutine.resume(t.co)
            if not ok then
                error(debug.traceback(t.co, err))
            end
            if coroutine.status(t.co) ~= "dead" and t.gen == generation then
                tasks[#tasks + 1] = t
            end
        end
    end
    if not chase.active then
        return
    end
    if phase == "run" then
        updateRace(dt)
    elseif phase == "strike" then
        updateStrike(dt)
    elseif phase == "bridge" or phase == "end" then
        updateBridge(dt)
    end
    wallbreak.update(dt)
    -- the people's feet are what they sort by
    for _, a in ipairs({ master, figure, stoneItem }) do
        if a ~= stoneItem then
            a.baseY = a.y
        end
        a.flash = math.max(0, (a.flash or 0) - realDt)
    end
    if line then
        line.t = line.t + dt
        local limit = line.stopAt or #line.text
        line.shown = math.min(limit, math.floor(line.t * line.cps))
        if line.shown >= #line.text and line.t >= #line.text / line.cps + line.hold then
            line.done = true
            line = nil
        end
    end
    if phase ~= "run" and phase ~= "strike" and phase ~= "caught" and phase ~= "west" then
        danger = 0
    end
    dangerShown = dangerShown + (danger - dangerShown) * math.min(1, realDt * 3)
end

-- ------------------------------------------------------------------ on the screen
local fonts = {}
local function fontOf(size)
    size = math.max(8, math.floor(size + 0.5))
    if not fonts[size] then
        fonts[size] = love.graphics.newFont("assets/fonts/berylium bd.otf", size)
    end
    return fonts[size]
end

local vignette, vignetteW, vignetteH
local function vignetteMesh(w, h)
    if vignette and vignetteW == w and vignetteH == h then
        return vignette
    end
    local ix, iy = w * 0.24, h * 0.26
    local verts = {
        { 0, 0, 0, 0, 1, 1, 1, 1 }, { w, 0, 0, 0, 1, 1, 1, 1 }, { w, h, 0, 0, 1, 1, 1, 1 }, { 0, h, 0, 0, 1, 1, 1, 1 },
        { ix, iy, 0, 0, 1, 1, 1, 0 }, { w - ix, iy, 0, 0, 1, 1, 1, 0 }, { w - ix, h - iy, 0, 0, 1, 1, 1, 0 },
        { ix, h - iy, 0, 0, 1, 1, 1, 0 },
    }
    vignette = love.graphics.newMesh(verts, "triangles", "static")
    vignette:setVertexMap(1, 2, 6, 1, 6, 5, 2, 3, 7, 2, 7, 6, 3, 4, 8, 3, 8, 7, 4, 1, 5, 4, 5, 8)
    vignetteW, vignetteH = w, h
    return vignette
end

function chase.drawScreen()
    if not chase.active and fade.a <= 0 then
        return
    end
    local W, H = love.graphics.getDimensions()
    love.graphics.setShader()
    -- falling behind: the edges of the screen darken, pulsing like a heartbeat
    if dangerShown > 0.01 then
        local beat = math.max(0, math.sin(clock * 7.5)) ^ 6
        love.graphics.setColor(0.02, 0.01, 0.04, dangerShown * (0.6 + 0.25 * beat))
        love.graphics.draw(vignetteMesh(W, H))
    end
    -- what is being said, small, over the speaker's head: it never stops the game
    if line and line.shown > 0 and line.who then
        local text = line.text:sub(1, line.shown)
        if line.stopAt and line.shown >= line.stopAt then
            text = text .. "-"
        end
        local size = H / (line.big and 26 or 52)
        local f = fontOf(size)
        -- over his head: 34 px over his feet standing; lying, lower and over his upper body (he turns round his feet)
        local r = line.who.r or 0
        local up = 10 + 24 * math.abs(math.cos(r))
        local sx, sy = playerCamera.cam:cameraCoords(line.who.x + 20 * math.sin(r), line.who.y - line.who.z - up)
        local tw, th = f:getWidth(line.text:sub(1, line.stopAt or #line.text)), f:getHeight()
        local pad = math.floor(th * 0.35)
        local bx = math.floor(math.max(pad, math.min(W - tw - pad * 3, sx - tw / 2 - pad)))
        local by = math.floor(sy - th - pad * 2 - th * 0.4)
        if line.big then
            bx, by = bx + love.math.random(-2, 2), by + love.math.random(-2, 2)
        end
        love.graphics.setColor(0.05, 0.05, 0.07, 0.72)
        love.graphics.rectangle("fill", bx, by, tw + pad * 2, th + pad * 2, pad * 0.6, pad * 0.6)
        local tx = math.floor(math.max(bx + pad, math.min(bx + tw + pad, sx)))
        love.graphics.polygon("fill", tx - pad * 0.6, by + th + pad * 2, tx + pad * 0.6, by + th + pad * 2, tx, by + th + pad * 2.9)
        love.graphics.setFont(f)
        if line.big then
            love.graphics.setColor(1, 0.86, 0.8, 1)
        else
            love.graphics.setColor(0.96, 0.95, 0.9, 1)
        end
        love.graphics.print(text, bx + pad, by + pad)
    end
    if fade.a > 0 then
        love.graphics.setColor(0, 0, 0, fade.a)
        love.graphics.rectangle("fill", 0, 0, W, H)
    end
    if caption then
        local f = fontOf(H / 44)
        love.graphics.setFont(f)
        love.graphics.setColor(0.85, 0.85, 0.82, 1)
        love.graphics.print(caption.text, math.floor(W / 2 - f:getWidth(caption.text) / 2), math.floor(H * 0.78))
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(font)
end

-- for test runs: the master and the figure
function chase.cast()
    return master, figure
end

function chase.status()
    if not chase.active then
        return "chase: off (F1 from the start, shift + F1 from RUN!)"
    end
    local s = "chase: " .. tostring(phase)
    if race and (phase == "run" or phase == "strike") then
        s = s .. string.format("  figure: %s  %.1f s to spare  danger %.2f", tostring(race.mode), race.left or 0, danger)
    end
    return s
end

return chase
