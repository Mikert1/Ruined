-- Interiors (since 2026-12-19): a building you can walk into on the same map, its inside exactly as big as the house.
-- Walking in through its door, the outside fades to dark, the house fades away and its inside shows where it stood;
-- walking out, the other way round. Nothing is loaded and nothing moves: the inside is the ground the house stands on.
--
-- In Tiled, on the building's tile (the tileset's tile, so every copy of the house has it):
--   interior (bool)          it can be walked into
--   doorX, doorW (int)       its door: the opening in its front wall, in px from the tile's left edge
--   wallHeight (int)         how tall its walls are inside (the back wall's face, drawn above the floor)
--   floor (string)           what you walk on inside, for the footsteps ("wood")
--   inside (string)          its room and furniture: a Lua file (made by .claude/tools/interior/inside_layers.py)
--                            returning room (the empty room's picture, its file next to the Lua file: the
--                            footprint's box and wallHeight px above it), atlas (the furniture's pictures) and
--                            furniture: each piece at x, y in the room's picture, its kind (stand: on the floor,
--                            drawn over the player while his feet box's top is above y + base; hang: on the wall,
--                            always behind him; flat: a rug, under everything), its body, shadow (drawn on the
--                            floor) and glow (its light, added onto the wall) in the atlas, and its boxes (solid)
--   room (bool), on a collision box: the box is part of the house's footprint (its walls' boxes). The inside is
--                            their union: its floor is the footprint less the walls (WALL), and the walls, with the
--                            door left open, are solid instead of the whole footprint, so from outside nothing
--                            changes and the only way in is the door. The tile's other boxes (barrels, bushes) stay.
-- Without inside, the room is drawn as one flat colour per part (floor, the back wall's face, the walls' tops), to
-- show how much room there is.
local interiors = {}

local FADE_IN, FADE_OUT = 0.6, 0.5 -- seconds: the outside fading to dark (and the inside showing), and back
local DARK = 0.86                  -- how dark the outside gets while you are inside
-- how thick the walls are on the ground (px). The back wall's thickness lies under its face, so it can be thin.
local WALL = { side = 6, north = 4, south = 6 }
local COLOURS = {
    floor = { 139, 105, 74 }, -- what you walk on
    face = { 176, 152, 120 }, -- the back wall, seen from the front: room for shelves, windows, a fireplace
    frame = { 66, 52, 42 },   -- the walls' tops
}

interiors.rooms = {}
interiors.shown = 0 -- the most any room shows (0 outside, 1 inside)

local function smooth(k)
    k = math.max(0, math.min(1, k))
    return k * k * (3 - 2 * k)
end

-- k: how far the fade is (0 outside, 1 inside, linear in time). The room comes in over the whole fade; the house
-- stays solid under it for the first third and goes over the rest, so the two crossfade into each other: with both
-- half see-through at once, the grass showed through them.
local function roomAlpha(k)
    return smooth(k)
end
local function houseAlpha(k)
    return 1 - smooth((k - 0.35) / 0.65)
end

-- the player's feet: the middle of his feet box
local function feet()
    return player.x + player.width / 2, player.y + player.height / 2
end

-- is a map point on the room's floor or in its doorway?
local function holds(room, x, y)
    local ix, iy = math.floor(x - room.x), math.floor(y - room.y)
    if ix < 0 or iy < 0 or ix >= room.w or iy >= room.h then
        return false
    end
    local i = iy * room.w + ix + 1
    return room.floor[i] or room.door[i] or false
end

-- erode a mask: keep a pixel only if every pixel from (x - left, y - up) to (x + right, y + down) is set
local function erode(mask, w, h, left, right, up, down)
    local across = {}
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local ok = true
            for dx = -left, right do
                local xx = x + dx
                if xx < 0 or xx >= w or not mask[y * w + xx + 1] then
                    ok = false
                    break
                end
            end
            across[y * w + x + 1] = ok
        end
    end
    local out = {}
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local ok = true
            for dy = -up, down do
                local yy = y + dy
                if yy < 0 or yy >= h or not across[yy * w + x + 1] then
                    ok = false
                    break
                end
            end
            out[y * w + x + 1] = ok
        end
    end
    return out
end

-- a mask as rectangles: runs on each row, stacked while the next row has the same run
local function rectangles(mask, w, h)
    local done, open = {}, {}
    for y = 0, h do
        local runs = {}
        if y < h then
            local x = 0
            while x < w do
                if mask[y * w + x + 1] then
                    local x0 = x
                    while x < w and mask[y * w + x + 1] do
                        x = x + 1
                    end
                    runs[x0 .. ":" .. x] = { x0, x }
                else
                    x = x + 1
                end
            end
        end
        for key, r in pairs(open) do
            if runs[key] then
                runs[key] = nil -- it goes on
            else
                done[#done + 1] = { x = r.x, y = r.y, w = r.w, h = y - r.y }
                open[key] = nil
            end
        end
        for key, run in pairs(runs) do
            open[key] = { x = run[1], y = y, w = run[2] - run[1] }
        end
    end
    return done
end

-- the room's picture: per column of the footprint, from its top less the wall's height down to its bottom: the
-- floor (and the doorway), the back wall's face above every top edge of the floor, the walls' tops everywhere else
local function picture(room)
    local w, h, wh = room.w, room.h, room.wallHeight
    local face = {}
    for y = 0, h - 1 do
        for x = 0, w - 1 do
            local i = y * w + x + 1
            if room.floor[i] and not (y > 0 and room.floor[i - w]) then
                for fy = y - wh, y - 1 do
                    face[(fy + wh) * w + x + 1] = true -- picture rows start wh above the footprint
                end
            end
        end
    end
    local data = love.image.newImageData(w, h + wh)
    for x = 0, w - 1 do
        local top, bottom
        for y = 0, h - 1 do
            if room.foot[y * w + x + 1] then
                top = top or y
                bottom = y
            end
        end
        if top then
            for py = top, bottom + wh do -- picture rows: footprint row py - wh
                local y = py - wh
                local i = y * w + x + 1
                local c
                if y >= 0 and (room.floor[i] or room.door[i]) then
                    c = COLOURS.floor
                elseif face[py * w + x + 1] then
                    c = COLOURS.face
                else
                    c = COLOURS.frame
                end
                data:setPixel(x, py, c[1] / 255, c[2] / 255, c[3] / 255, 1)
            end
        end
    end
    local image = love.graphics.newImage(data)
    image:setFilter("nearest", "nearest")
    return image
end

-- the inside's room and furniture (the tile's property inside), or nil (then the flat colours)
local function loadInside(room, path)
    local ok, data = pcall(function() return love.filesystem.load(path)() end)
    if not ok or type(data) ~= "table" then
        print("[Warn  ] interior " .. tostring(room.name) .. ": can't load " .. tostring(path) .. ": " .. tostring(data))
        return nil
    end
    local dir = path:match("^(.*/)") or ""
    local image = love.graphics.newImage(dir .. data.room)
    image:setFilter("nearest", "nearest")
    if image:getWidth() ~= room.w or image:getHeight() ~= room.h + room.wallHeight then
        print(string.format("[Warn  ] interior %s: %s is %dx%d, the room needs %dx%d", tostring(room.name), data.room,
            image:getWidth(), image:getHeight(), room.w, room.h + room.wallHeight))
    end
    local atlas = love.graphics.newImage(dir .. data.atlas)
    atlas:setFilter("nearest", "nearest")
    local aw, ah = atlas:getDimensions()
    local function part(t)
        return t and { quad = love.graphics.newQuad(t[1], t[2], t[3], t[4], aw, ah), dx = t[5], dy = t[6] }
    end
    local pieces, boxes = {}, {}
    for _, f in ipairs(data.furniture or {}) do
        pieces[#pieces + 1] = { name = f.name, kind = f.kind or "stand", x = f.x, y = f.y, base = f.y + (f.base or 0),
            body = part(f.body), shadow = part(f.shadow), glow = part(f.glow) }
        for _, b in ipairs(f.boxes or {}) do
            boxes[#boxes + 1] = { name = b[1], x = f.x + b[2], y = f.y + b[3], w = b[4], h = b[5] }
        end
    end
    table.sort(pieces, function(a, b) return a.base < b.base end) -- further back first
    return { image = image, atlas = atlas, pieces = pieces, boxes = boxes }
end

-- a part of a piece (its body, shadow or glow) at the room's picture's top-left (left, top)
local function drawPart(inside, piece, p, left, top)
    if p then
        love.graphics.draw(inside.atlas, p.quad, left + piece.x + p.dx, top + piece.y + p.dy)
    end
end

-- what of a room's inside is behind the player: the rugs, the shadows, the light on the walls, then the pieces
-- further back than his feet; in front = only the pieces nearer than his feet, drawn over him
local function drawFurniture(room, front)
    local inside = room.inside
    local left, top = room.x, room.y - room.wallHeight
    if not front then
        for _, piece in ipairs(inside.pieces) do
            if piece.kind == "flat" then
                drawPart(inside, piece, piece.body, left, top)
            end
        end
        for _, piece in ipairs(inside.pieces) do
            drawPart(inside, piece, piece.shadow, left, top)
        end
        love.graphics.setBlendMode("add")
        for _, piece in ipairs(inside.pieces) do
            drawPart(inside, piece, piece.glow, left, top)
        end
        love.graphics.setBlendMode("alpha")
    end
    for _, piece in ipairs(inside.pieces) do
        if piece.kind ~= "flat" then
            local over = piece.kind == "stand" and top + piece.base > player.y
            if over == front then
                drawPart(inside, piece, piece.body, left, top)
            end
        end
    end
end

-- the house's walls are solid as walls round its floor, with the door open, instead of as its whole footprint
local function swapColliders(map, layer, room, left, top, boxes, walls)
    local list = map.bump_collidables or {}
    local removed = 0
    for i = #list, 1, -1 do
        local item = list[i]
        if item.layer == layer then
            for _, b in ipairs(boxes) do
                if item.name == b.name and math.abs(item.x - (left + b.x)) < 0.01 and math.abs(item.y - (top + b.y)) < 0.01
                    and item.width == b.width and item.height == b.height then
                    map.bump_world:remove(item)
                    table.remove(list, i)
                    removed = removed + 1
                    break
                end
            end
        end
    end
    if removed ~= #boxes then
        print("[Warn  ] interior " .. tostring(room.name) .. ": found " .. removed .. " of its " .. #boxes .. " wall boxes")
    end
    -- like the bump plugin's own items, so leaving the map (bump_removeLayer) takes them out too
    for _, r in ipairs(walls) do
        local item = { name = "room wall", x = room.x + r.x, y = room.y + r.y, width = r.w, height = r.h, layer = layer,
            properties = { collidable = true }, inRoom = true }
        map.bump_world:add(item, item.x, item.y, item.width, item.height)
        list[#list + 1] = item
    end
    -- and what stands on its floor (its boxes are in the picture's pixels, which start wallHeight above the footprint)
    for _, b in ipairs(room.inside and room.inside.boxes or {}) do
        local item = { name = "room " .. b.name, x = room.x + b.x, y = room.y - room.wallHeight + b.y, width = b.w,
            height = b.h, layer = layer, properties = { collidable = true }, inRoom = true }
        map.bump_world:add(item, item.x, item.y, item.width, item.height)
        list[#list + 1] = item
    end
end

local function build(map, layer, object, tile)
    local props = tile.properties
    local left, top = object.x, object.y - tile.height -- tile objects hang from their bottom-left corner
    local boxes = {}
    for _, box in ipairs(tile.objectGroup and tile.objectGroup.objects or {}) do
        if box.properties and box.properties.room then
            boxes[#boxes + 1] = box
        end
    end
    if #boxes == 0 then
        print("[Warn  ] interior " .. tostring(object.name) .. ": no collision box has the property room")
        return nil
    end
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for _, b in ipairs(boxes) do
        x0, y0 = math.min(x0, b.x), math.min(y0, b.y)
        x1, y1 = math.max(x1, b.x + b.width), math.max(y1, b.y + b.height)
    end
    local w, h = x1 - x0, y1 - y0
    local foot = {}
    for _, b in ipairs(boxes) do
        for y = b.y - y0, b.y + b.height - y0 - 1 do
            for x = b.x - x0, b.x + b.width - x0 - 1 do
                foot[y * w + x + 1] = true
            end
        end
    end
    local floor = erode(foot, w, h, WALL.side, WALL.side, WALL.north, WALL.south)
    -- the door: through the wall under the floor's lowest row, in its columns
    local door = {}
    local doorX = (props.doorX or 0) - x0
    for x = doorX, doorX + (props.doorW or 0) - 1 do
        if x >= 0 and x < w then
            local lowest
            for y = 0, h - 1 do
                if floor[y * w + x + 1] then
                    lowest = y
                end
            end
            local y = lowest and lowest + 1
            while y and y < h and foot[y * w + x + 1] do
                door[y * w + x + 1] = true
                y = y + 1
            end
        end
    end
    local walls = {}
    for i = 1, w * h do
        walls[i] = foot[i] and not floor[i] and not door[i] or nil
    end
    local room = {
        name = object.name,
        left = left, top = top,          -- the tile's top-left on the map
        x = left + x0, y = top + y0,     -- the footprint's top-left on the map
        w = w, h = h,
        wallHeight = props.wallHeight or 48,
        material = props.floor or "wood",
        foot = foot, floor = floor, door = door,
        k = 0, shown = 0, house = 1, within = false,
    }
    room.inside = props.inside and loadInside(room, props.inside)
    room.image = room.inside and room.inside.image or picture(room)
    swapColliders(map, layer, room, left, top, boxes, rectangles(walls, w, h))
    return room
end

-- the house's pictures fade while its inside shows: the building itself and what fades with it (the inn's porch)
local function link(room)
    local trees = require("src/gameplay/objects").trees
    local house
    for _, tree in ipairs(trees) do
        if tree.x == room.left and tree.y == room.top and tree.name == room.name then
            house = tree
            break
        end
    end
    for _, tree in ipairs(trees) do
        if tree == house or (house and tree.fadeWith == house) then
            tree.room = room
        end
    end
end

-- after the map's colliders and objects (worldmanager.teleport)
function interiors.load(map)
    interiors.rooms = {}
    -- (teleport takes every collider of the map out first; this is for a second call without one)
    local list = map.bump_collidables or {}
    for i = #list, 1, -1 do
        if list[i].inRoom then
            map.bump_world:remove(list[i])
            table.remove(list, i)
        end
    end
    local layer = map.layers["buildings"]
    for _, object in ipairs(layer and layer.objects or {}) do
        local tile = object.gid and map.tiles[object.gid]
        if tile and tile.properties and tile.properties.interior then
            local room = build(map, layer, object, tile)
            if room then
                link(room)
                interiors.rooms[#interiors.rooms + 1] = room
            end
        end
    end
    -- a save made inside starts inside, without the fade
    local fx, fy = feet()
    interiors.shown = 0
    for _, room in ipairs(interiors.rooms) do
        room.within = holds(room, fx, fy)
        room.k = room.within and 1 or 0
        room.shown, room.house = roomAlpha(room.k), houseAlpha(room.k)
        interiors.shown = math.max(interiors.shown, room.shown)
    end
end

function interiors.update(dt)
    if game.esc then
        return -- the pause menu: everything stands still
    end
    local fx, fy = feet()
    local shown = 0
    for _, room in ipairs(interiors.rooms) do
        room.within = holds(room, fx, fy)
        if room.within then
            room.k = math.min(1, room.k + dt / FADE_IN)
        else
            room.k = math.max(0, room.k - dt / FADE_OUT)
        end
        room.shown, room.house = roomAlpha(room.k), houseAlpha(room.k)
        shown = math.max(shown, room.shown)
    end
    interiors.shown = shown
    require("src/gameplay/rain").indoors = shown -- the rain sounds muffled inside
end

-- what is under the feet at a map point inside a house (footsteps.lua): its floor, or nil outside
function interiors.floorAt(x, y)
    for _, room in ipairs(interiors.rooms) do
        if holds(room, x, y) then
            return room.material
        end
    end
end

-- a piece of furniture near a map point, in a room the player is in (names: a set of piece names, as in the
-- inside's Lua file): its name and its picture's box on the map (x, y, w, h); nil if none is within range px
function interiors.pieceNear(names, x, y, range)
    for _, room in ipairs(interiors.rooms) do
        if room.within and room.inside then
            local left, top = room.x, room.y - room.wallHeight
            for _, piece in ipairs(room.inside.pieces) do
                if names[piece.name] and piece.body then
                    local _, _, w, h = piece.body.quad:getViewport()
                    local bx, by = left + piece.x + piece.body.dx, top + piece.y + piece.body.dy
                    local dx = math.max(bx - x, 0, x - (bx + w))
                    local dy = math.max(by - y, 0, y - (by + h))
                    if dx * dx + dy * dy <= range * range then
                        return piece.name, bx, by, w, h
                    end
                end
            end
        end
    end
end

-- while an inside shows, the player (and his sword) is drawn in it, over the dark outside (main.lua skips him in
-- the world)
function interiors.holdsPlayer()
    return interiors.shown > 0
end

-- over the whole world, inside the camera (main.lua, after the rain): the outside darkens, the rooms show, and the
-- player is drawn in them
function interiors.draw()
    if interiors.shown <= 0 then
        return
    end
    local focusview = require("src/gameplay/focusview")
    local weapon = require("src/gameplay/weapons")
    local cam = playerCamera.cam
    local w, h = love.graphics.getDimensions()
    local x0, y0 = cam:worldCoords(0, 0)
    local x1, y1 = cam:worldCoords(w, h)
    love.graphics.setShader()
    love.graphics.setColor(0, 0, 0, DARK * interiors.shown)
    love.graphics.rectangle("fill", x0 - 2, y0 - 2, x1 - x0 + 4, y1 - y0 + 4)
    focusview.resume() -- the rooms have the world's look (grey in focus mode)
    for _, room in ipairs(interiors.rooms) do
        if room.shown > 0 then
            love.graphics.setColor(1, 1, 1, room.shown)
            love.graphics.draw(room.image, room.x, room.y - room.wallHeight)
            if room.inside then
                drawFurniture(room, false)
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    -- in the same order as in the world (main.lua): the sword's back swing, the player in full colour, its front swing
    weapon.draw()
    love.graphics.setShader()
    player:draw()
    focusview.resume()
    weapon.draw2L()
    -- the furniture he stands behind, over him (in the order they stand, further back first)
    for _, room in ipairs(interiors.rooms) do
        if room.shown > 0 and room.inside then
            love.graphics.setColor(1, 1, 1, room.shown)
            drawFurniture(room, true)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setShader()
    if keys.tab == true and game.state == 0 then
        currentWorld:bump_draw() -- the colliders (Tab), over the room too
    end
    love.graphics.setColor(1, 1, 1, 1)
end

-- for the debug overlay (Tab)
function interiors.status()
    for _, room in ipairs(interiors.rooms) do
        if room.within or room.shown > 0 then
            return string.format("Interior: %s, %s, shown %d%%", tostring(room.name), room.within and "inside" or "outside",
                math.floor(room.shown * 100 + 0.5))
        end
    end
    return "Interior: outside (" .. #interiors.rooms .. " on this map)"
end

return interiors
