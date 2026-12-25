local anim8
local bump
local file
local worldManagement
local weapon
local player = {}
local gui
local water
local sword = {}

-- the 8 facing directions, in sprite sheet row order
player.DIRS = {"down", "down_right", "right", "up_right", "up", "up_left", "left", "down_left"}
local DIR_BY_OCTANT = {"right", "down_right", "down", "down_left", "left", "up_left", "up", "up_right"}

-- direction of a movement (or aim) vector, snapped to the nearest of the 8 directions (screen y points down)
function player.dirFromVector(dx, dy)
    local octant = math.floor(math.atan2(dy, dx) / (math.pi / 4) + 0.5) % 8
    return DIR_BY_OCTANT[octant + 1]
end

function player.setDir(d)
    player.dir = d
    -- keep the old left/right and up/down flags in step (saves and LAN still send them)
    if d:find("left") then player.isLeft = true elseif d:find("right") then player.isLeft = false end
    if d:find("up") then player.isUp = true elseif d:find("down") then player.isUp = false end
end

-- from one walk (or run) to another, or one swim to another: carry on with the same step. The walk and the run have
-- the same frames in the same order (1 the left foot comes down, ...) but not the same times (the run's frames are
-- not all as long), so the other one picks up on the same frame, as far into it; one with another number of frames
-- (an old 4-frame skin's walk) at the same point of the cycle.
function player.carryStep(want, old)
    if #want.frames == #old.frames then
        local i = old.position
        local u = (old.timer - old.intervals[i]) / old.durations[i]
        u = math.max(0, math.min(u, 0.999))
        want.position = i
        want.timer = want.intervals[i] + u * want.durations[i]
    else
        want.timer = old.timer / old.totalDuration * want.totalDuration
        want:update(0) -- finds the frame for that time
    end
end

-- standing, walking, running (sprinting) or swimming, facing player.dir
function player.pickAnimation()
    local kind = "idle_"
    if player.isSwimming == true then
        kind = "swim_"
    elseif player.isMoving then
        kind = "walk_"
        if player.animations["run_" .. player.dir] and player.sprinting() then
            kind = "run_"
        end
    end
    local want = player.animations[kind .. player.dir]
    if want ~= player.anim then
        local old = player.anim
        if (want.isWalk and old and old.isWalk) or (want.isSwim and old and old.isSwim) then
            -- turning while walking/swimming, or going from the walk into the run and back
            player.carryStep(want, old)
        elseif want.isWalk then
            -- starting to walk: always the left foot first
            want:gotoFrame(1)
        end
        player.anim = want
    end
end

-- The walk: 6 frames per direction in columns 2-7, 0.08 s each (a 0.48 s cycle): 1 his left foot comes down in
-- front, 2 his weight sinks onto it, 3 the right foot passes under him, 4-6 the same with the right foot. The body
-- dips on 1-2 and 4-5, the arms swing against the legs. `steps` are the frames a foot comes down on (footsteps.lua).
-- A skin drawn for the old 4-frame walk (columns 2-5, 0.12 s each, nothing in column 7) keeps that walk.
-- imageData: the skin's pixels; nil for the game's own sheet.
function player.makeWalk(imageData)
    local six = true
    if imageData then
        six = false
        for y = 0, 8 * 40 - 1 do
            for x = 6 * 32, 7 * 32 - 1 do
                local _, _, _, a = imageData:getPixel(x, y)
                if a > 0 then
                    six = true
                    break
                end
            end
            if six then break end
        end
    end
    for i, d in ipairs(player.DIRS) do
        local walk
        if six then
            walk = anim8.newAnimation( player.grid('2-7', i), 0.08 )
            walk.steps = { [1] = true, [4] = true }
        else
            walk = anim8.newAnimation( player.grid('2-5', i), 0.12 )
            walk.steps = { [1] = true, [3] = true }
        end
        walk.isWalk = true
        player.animations["walk_" .. d] = walk
    end
    player.makeRun(imageData)
    -- older names, still used by other code
    player.animations.downRight = player.animations.walk_down_right
    player.animations.downLeft  = player.animations.walk_down_left
    player.animations.upRight   = player.animations.walk_up_right
    player.animations.upLeft    = player.animations.walk_up_left
end

-- The run (sprinting): 6 frames per direction in rows 15-22 (player.DIRS order), columns 1-6, RUN_TIMES long (a step
-- every 0.24 s, a 0.48 s cycle). The same steps as the walk, so he can go from one into the other mid-step: 1 his left
-- foot comes down just ahead of his hips, the other leg folded up behind, 2 the weight on it (the body at its
-- lowest), 3 the leap: pushed off, the legs spread, the feet off the ground, held a moment, 4-6 the same with the
-- right foot. He leans forward, the arms pump. A skin without them (256x560, or nothing drawn there) sprints with its
-- walk, played SPRINT times as fast (player.movement).
player.RUN_TIMES = { 0.05, 0.06, 0.13, 0.05, 0.06, 0.13 }
player.RUN_ROW = 15
function player.makeRun(imageData)
    local has = player.grid and player.spriteSheet and player.spriteSheet:getHeight() >= (player.RUN_ROW + 7) * 40
    if has and imageData then
        has = false
        for y = (player.RUN_ROW - 1) * 40, (player.RUN_ROW + 7) * 40 - 1, 2 do
            for x = 0, 6 * 32 - 1 do
                local _, _, _, a = imageData:getPixel(x, y)
                if a > 0 then
                    has = true
                    break
                end
            end
            if has then break end
        end
    end
    for i, d in ipairs(player.DIRS) do
        local run = nil
        if has then
            run = anim8.newAnimation( player.grid('1-6', player.RUN_ROW + i - 1), player.RUN_TIMES )
            run.steps = { [1] = true, [4] = true }
            run.isWalk = true -- footsteps.lua, and turning or switching keeps the step
            run.isRun = true
        end
        player.animations["run_" .. d] = run
    end
end

-- A skin (a dropped or saved player sheet): 256x880, or 256x560 from before the run (made 880 tall with empty rows,
-- so the frames sit where the game's own sheet has them). Returns the image and its pixels, or nil if it doesn't fit.
function player.skinImage(imageData)
    local w, h = imageData:getDimensions()
    if w ~= 256 or (h ~= 560 and h ~= 880) then
        return nil
    end
    if h == 560 then
        local tall = love.image.newImageData(256, 880)
        tall:paste(imageData, 0, 0, 0, 0, 256, 560)
        imageData = tall
    end
    return love.graphics.newImage(imageData), imageData
end

-- turn towards an angle (used when attacking)
function player.faceAngle(angle)
    player.setDir(player.dirFromVector(math.cos(angle), math.sin(angle)))
    if player.isDead == false and player.focusAnim == false then
        player.pickAnimation()
    end
end

function player.loadAssets()
    anim8 = require 'src/library/animations'
    bump = require 'src/library/bump'
    
    file = require("src/system/data")
    worldManagement = require("src/gameplay/worldmanager")
    weapon = require("src/gameplay/weapons")
    gui = require("src/gui/gui")
    water = require("src/gameplay/water")
end

function player.load()
    player.x = 71.9
    player.y = 165.5
    player.width = 12
    player.height = 2
    player.speedMultiplier = 5
    player.speed = 10 * player.speedMultiplier
    player.sideSpeed = 7.71067812 * player.speedMultiplier
    player.health = 8
    player.gotHit = false
    player.isDead = false
    player.invincibleTimer = 0
    world:add(player, player.x, player.y, 12, 2)
    player.spriteSheet = love.graphics.newImage("assets/textures/entities/player/player.png")
    player.spriteSheetfocus = love.graphics.newImage("assets/textures/entities/player/playerfocus.png")
    player.shadow = love.graphics.newImage("assets/textures/entities/player/shadow.png")
    player.sheet = player.spriteSheet
    -- 32x40 frames, 8 columns x 22 rows (256x880). Rows 1-8: one per direction (player.DIRS order):
    -- column 1 standing, columns 2-7 walking (see player.makeWalk).
    -- Rows 9-12: swimming, 4 frames per direction, two directions per row. Row 13 death, row 14 focus.
    -- Rows 15-22: running (sprinting), one per direction, columns 1-6 (see player.makeRun).
    player.grid = anim8.newGrid(32, 40, player.spriteSheet:getWidth(), player.spriteSheet:getHeight())
    player.animations = {
        focus = anim8.newAnimation( player.grid('1-5', 14), 0.3 ),
        dead  = anim8.newAnimation( player.grid('1-4', 13), {0.12, 0.18, 0.2, 1}, 'pauseAtEnd' )
    }
    for i, d in ipairs(player.DIRS) do
        local idle = anim8.newAnimation( player.grid(1, i), 1 )
        local col = ((i - 1) % 2) * 4
        local swim = anim8.newAnimation( player.grid((col + 1) .. '-' .. (col + 4), 9 + math.floor((i - 1) / 2)), 0.2 )
        swim.isSwim = true
        player.animations["idle_" .. d] = idle
        player.animations["swim_" .. d] = swim
    end
    player.makeWalk()
    -- older names, still used by other code
    player.animations.idleFront = player.animations.idle_down
    player.animations.idleBack  = player.animations.idle_up
    player.animations.Swimming  = player.animations.swim_down
    player.isUp = false
    player.isLeft = false
    player.setDir("down")
    player.anim = player.animations.idle_down
    player.isSwimming = false

    player.noMove = false
    player.isMoving = false
    player.acceleration = 5 * player.speedMultiplier
    player.deceleration = 5 * player.speedMultiplier
    player.maxSpeed = 2 * player.speedMultiplier
    player.maxSideSpeed = 1.54213562 * player.speedMultiplier

    player.focus = false
    player.focusAnim = false

    player.item = {}
    player.item.sword = false
    
    player.dash = {
        timer = 1,
        used = false
    }
end

local function checkCollision(rect1, rect2)
    local rect1_right = rect1.x + rect1.width
    local rect1_bottom = rect1.y + rect1.height

    local rect2_right = rect2.collider.x + rect2.collider.width
    local rect2_bottom = rect2.collider.y + rect2.collider.height

    if rect1.x < rect2_right and
        rect1_right > rect2.collider.x and
        rect1.y < rect2_bottom and
        rect1_bottom > rect2.collider.y then
        return true
    end

    return false
end

function player.update(dt)
    if player.gotHit == false then
        for _, enemy in ipairs(enemymanager.activeEnemies) do
            if checkCollision(player, enemy) then
                if player.health > 0 and enemy.animation.state == "walk" then
                    player.health = player.health - 1
                end
                player.gotHit = true
                break
            end
        end
    else
        player.invincibleTimer = player.invincibleTimer + dt
        if player.invincibleTimer >= 1 then
            player.gotHit = false
            player.invincibleTimer = 0
        end
    end
    if player.health <= 0 then
        if player.isDead == false then
            -- start the death animation from the beginning (it stops on its last frame)
            player.animations.dead:gotoFrame(1)
            player.animations.dead:resume()
        end
        game.freeze = true
        player.isDead = true
        gui.barShow = false
        player.anim = player.animations.dead
    end
end

-- Sprint: holding the sprint key (left shift; on a controller the left shoulder button) makes him SPRINT times as fast.
-- He runs (player.makeRun: leaning forward, the arms pumping, a step every 0.24 s; the footsteps follow its frames);
-- a skin without the run keeps its walk, played SPRINT times as fast. Not while swimming or afraid.
player.SPRINT = 1.5
function player.sprinting()
    if player.isSwimming or player.fear then
        return false
    end
    if game.controlType == 0 then
        return love.keyboard.isDown(controls.keys.sprint or "lshift", "rshift")
    end
    return controller.joysticks ~= nil and controller.joysticks:isGamepadDown("leftshoulder")
end

-- Fear (a scene sets player.fear = {slow, face = function() return x, y end}): he can still be moved, but only slowly,
-- and he keeps facing what he is afraid of: going away from it he walks backwards (the chase, chase.lua).

-- walk towards (x, y) through the bump world, but never off the map: the goal is kept inside its edges
-- (the feet box stays on the map, and his head too: he is about 30 px tall)
local function moveWithinMap(x, y)
    local mapW = currentWorld.width * currentWorld.tilewidth
    local mapH = currentWorld.height * currentWorld.tileheight
    x = math.max(0, math.min(mapW - player.width, x))
    y = math.max(30, math.min(mapH - player.height, y))
    player.x, player.y = world:move(player, x, y)
end

function player.movement(dt)
    if player.scripted then
        return -- a scene moves him and picks his animation itself (chase.lua)
    end
    if player.speedMultiplier > 10 then
        player.speedMultiplier = 10
    else
        player.speedMultiplier = player.speedMultiplier + (dt * 10)
        if player.speedMultiplier > 10 then
            player.speedMultiplier = 10
        end
    end
    player.speed = 10 * player.speedMultiplier
    player.sideSpeed = 7.71067812 * player.speedMultiplier
    player.isMoving = false
    local dx, dy = 0, 0
    if player.dash.timer >= 0 then
        player.dash.timer = player.dash.timer - dt
    end
    if game.controlType == 0 then
        if player.noMove == false then
            if love.keyboard.isDown("right", controls.keys.right) then
                if love.keyboard.isDown(controls.keys.down, controls.keys.up,"up","down") then
                    dx = player.sideSpeed * dt
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dx = (player.sideSpeed * dt) * 20
                        player.dash.used = true
                    end
                else
                    dx = player.speed * dt
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dx = (player.speed * dt) * 20
                        player.dash.used = true
                    end
                end
                player.isMoving = true
            end
            if love.keyboard.isDown("left", controls.keys.left) then
                if love.keyboard.isDown(controls.keys.down, controls.keys.up, "down","up") then
                    dx = player.sideSpeed * -1 * dt
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dx = (player.sideSpeed * -1 * dt) * 20
                        player.dash.used = true
                    end
                else
                    dx = player.speed * -1 * dt
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dx = (player.speed * -1 * dt) * 20
                        player.dash.used = true
                    end
                end
                player.isMoving = true
            end
            if love.keyboard.isDown("up",controls.keys.up) then
                if love.keyboard.isDown(controls.keys.left,controls.keys.right,"left","right") then
                    dy = (player.sideSpeed * -1 * dt) * 0.8
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dy = (player.sideSpeed * -1 * dt) * 0.8 * 20
                        player.dash.used = true
                    end
                else
                    dy = (player.speed * -1 * dt) * 0.8
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dy = (player.speed * -1 * dt) * 0.8 * 20
                        player.dash.used = true
                    end
                end
                player.isMoving = true
            end
            if love.keyboard.isDown("down", controls.keys.down) then
                if love.keyboard.isDown(controls.keys.left, controls.keys.right, "left", "right") then
                    dy = (player.sideSpeed * dt) * 0.8
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dy = (player.sideSpeed * dt) * 0.8 * 20
                        player.dash.used = true
                    end
                else
                    dy = (player.speed * dt) * 0.8
                    if love.keyboard.isDown("c") and player.dash.timer <= 0 and gui.focusTime > 1 then
                        dy = (player.speed * dt) * 0.8 * 20
                        player.dash.used = true
                    end
                end
                player.isMoving = true
            end
            if player.isSwimming == true then
                --player.focus = false
                -- only hot water dammage
            end
            if player.sprinting() then
                dx, dy = dx * player.SPRINT, dy * player.SPRINT
            elseif player.fear then
                dx, dy = dx * player.fear.slow, dy * player.fear.slow
            end
            moveWithinMap(player.x + dx, player.y + dy)
        end
    else
        if player.noMove == false then
            if controller.joysticks:getGamepadAxis("leftx") > 0.1 then
                dx = player.speed * dt * controller.joysticks:getGamepadAxis("leftx")
                player.isMoving = true
            elseif controller.joysticks:getGamepadAxis("leftx") < -0.1 then
                dx = player.speed * dt * controller.joysticks:getGamepadAxis("leftx")
                player.isMoving = true
            end
            if controller.joysticks:getGamepadAxis("lefty") > 0.1 then
                dy = player.speed * dt * (controller.joysticks:getGamepadAxis("lefty") * 0.8)
                player.isMoving = true
            elseif controller.joysticks:getGamepadAxis("lefty") < -0.1 then
                dy = player.speed * dt * (controller.joysticks:getGamepadAxis("lefty") * 0.8)
                player.isMoving = true
            end
            if player.sprinting() then
                dx, dy = dx * player.SPRINT, dy * player.SPRINT
            elseif player.fear then
                dx, dy = dx * player.fear.slow, dy * player.fear.slow
            end
            moveWithinMap(player.x + dx, player.y + dy)
        end
    end
    -- face the way we move (8 directions), then stand, walk or swim that way
    if player.fear and player.fear.face then
        local fx, fy = player.fear.face()
        player.setDir(player.dirFromVector(fx - (player.x + 6), fy - (player.y + 1)))
    elseif player.isMoving and (dx ~= 0 or dy ~= 0) then
        player.setDir(player.dirFromVector(dx, dy))
    end
    if player.isDead == false and player.focusAnim == false then
        player.pickAnimation()
    end
    if (player.focusAnim == true or player.isMoving) == true and player.isDead == false then
        -- the footsteps follow its frames (footsteps.lua); sprinting runs (the run's own pace), or with a skin that
        -- has no run plays the walk faster
        local rate = 1
        if player.anim.isRun then
            rate = 1
        elseif player.isMoving and player.sprinting() then
            rate = player.SPRINT
        elseif player.fear then
            rate = 0.5 -- small, hesitant steps
        end
        player.anim:update(dt * rate)
    else
        if player.isDead == false then
            player.anim:update(dt)
        end
        if player.speedMultiplier > 5 then
            player.speedMultiplier = 5
        end
    end
    if player.dash.used == true then
        player.dash.used = false
        player.dash.timer = 1
        if gui.focusTime > 1 then
            gui.focusTime = gui.focusTime - 1
        end
    end
end

function player.focusUpdate(dt)
    if player.focusAnim == true then
        player.noMove = true
        player.anim = player.animations.focus
        if player.anim.position == 5 then
            player.focusAnim = false
            player.noMove = false
            player.focus = true
            --gui.healthbar.anim = gui.healthbar.animations.focus
            player.sheet = player.spriteSheetfocus
            player.anim:gotoFrame(1)
            player.anim = player.animations["idle_" .. player.dir]
            weapon.equipment = 1
        end
    end
    if player.focus == false then
        --healthbar.anim = healthbar.animations.normal
        player.sheet = player.spriteSheet
    end
end

-- The swim frames show the head above the water and a ring on the water around it. The ring is the light,
-- see-through part of the frame: the head is solid, and the focus sheet's glow is see-through too but cyan (red
-- 110 against the ring's 180 and 226). These two shaders draw a frame without its ring, or only its ring.
local RING_TEST = "bool isRing(vec4 c) { return c.a < 0.99 && c.r > 0.6; }\n"
local swimHead = love.graphics.newShader(RING_TEST .. [[
    vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
        vec4 c = Texel(tex, texture_coords);
        if (isRing(c)) discard;
        return c * color;
    }
]])
local swimRing = love.graphics.newShader(RING_TEST .. [[
    vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
        vec4 c = Texel(tex, texture_coords);
        if (!isRing(c)) discard;
        return c * color;
    }
]])

function player:draw()
    -- origin (16, 30.5): frame centre column, the feet (frame row 38) on the middle of the shadow.
    -- All 8 directions are drawn in the sheet, so nothing is mirrored.
    local x, y = player.x + 6, player.y - 6
    -- a pose of a scene's own (chase.lua): {image, quad, r (rotation), ox, oy (origin), dx, dy (offset)}, or parts
    -- = {{quad, dx, dy}, ...} drawn one over the other (a crouch: the body lower, the boots where they were)
    local pose = player.pose
    if pose then
        if not pose.noShadow then
            love.graphics.draw(player.shadow, player.x, player.y)
        end
        for _, part in ipairs(pose.parts or { pose }) do
            love.graphics.draw(pose.image, part.quad or pose.quad, math.floor(x + (part.dx or 0) + 0.5),
                math.floor(y + (part.dy or 0) + 0.5), pose.r or 0, 1, 1, part.ox or pose.ox or 16, part.oy or pose.oy or 30.5)
        end
        return
    end
    if not player.anim.isSwim then
        love.graphics.draw(player.shadow, player.x, player.y)
        player.anim:draw(player.sheet, x, y, nil, 1, 1, 16, 30.5)
        return
    end
    -- swimming at the shore: the head as always, but the ring and the shadow under it only where there is water,
    -- not on the grass or the bank. The ring is in the frame's bottom rows (33-39), around map y - 4 to y + 4.
    local previous = love.graphics.getShader()
    water.clip(function()
        love.graphics.draw(player.shadow, player.x, player.y)
        love.graphics.setShader(swimRing)
        player.anim:draw(player.sheet, x, y, nil, 1, 1, 16, 30.5)
    end, player.x - 10, player.y - 4, player.x + 22, player.y + 4)
    love.graphics.setShader(swimHead)
    player.anim:draw(player.sheet, x, y, nil, 1, 1, 16, 30.5)
    love.graphics.setShader(previous)
end

return player