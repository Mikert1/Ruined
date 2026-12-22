-- Moving water on the painted lakes.
-- The lake floor tiles (the "Water" and "Deep water" colours of the "Ground" terrain set in Tiled)
-- already show the still water. This draws what moves on top of every water cell, from water.png:
-- ripples, the foam along the shores and the surge running up the banks. The rows it uses depend
-- on which corners of the cell are water. It also tells whether a spot is in the water (swimming).
local water = {}

local T = 16
local FRAMES = 24
local FRAME_TIME = 0.125 -- seconds per frame

-- water.png has one row per variant, grouped by shape. A shape is the cell's corners TL TR BR BL,
-- G = land, W = water (deep water counts as water). Same order as the generator that builds it.
local SHAPES = {
    { "WWWW", 8 },
    { "GGWW", 4 }, { "WWGG", 3 }, { "GWWG", 3 }, { "WGGW", 3 },
    { "GGWG", 2 }, { "GGGW", 2 }, { "GWGG", 2 }, { "WGGG", 2 },
    { "WWGW", 2 }, { "WWWG", 2 }, { "WGWW", 2 }, { "GWWW", 2 },
    { "GWGW", 1 }, { "WGWG", 1 },
}
local ROWS = {}
do
    local row = 0
    for _, shape in ipairs(SHAPES) do
        ROWS[shape[1]] = { first = row, count = shape[2] }
        row = row + shape[2]
    end
end

local image = love.graphics.newImage("assets/textures/world/water.png")
local quads = {} -- quads[row][frame]
for row = 0, image:getHeight() / T - 1 do
    quads[row] = {}
    for frame = 0, FRAMES - 1 do
        quads[row][frame] = love.graphics.newQuad(frame * T, row * T, T, T, image:getDimensions())
    end
end

-- water_mask.png: one tile per shape, in SHAPES order, solid where the tile shows still water
-- (built by .claude/tools/water/water_mask.py from the same shapes as the lake tiles)
local maskImage = love.graphics.newImage("assets/textures/world/water_mask.png")
local maskQuads = {}
for i, shape in ipairs(SHAPES) do
    maskQuads[shape[1]] = love.graphics.newQuad((i - 1) * T, 0, T, T, maskImage:getDimensions())
end
-- drawn into a stencil, only the solid pixels of the mask count
local maskShader = love.graphics.newShader([[
    vec4 effect(vec4 color, Image tex, vec2 texture_coords, vec2 screen_coords) {
        if (Texel(tex, texture_coords).a < 0.5) discard;
        return vec4(1.0);
    }
]])

local dry = {}     -- rectangles over the water that you walk on (bridges), see water.load
local cells = {}   -- every water cell: {x, y, row}
local corners = {} -- corners[cx][cy] = {TL, TR, BR, BL}, true where the corner is water
local shapes = {}  -- shapes[cx][cy] = the cell's shape, e.g. "GGWW"
local batch
local batchFrame = -1
water.clock = 0

-- which corners of each tile are water, read from the map's terrain set
local function waterCorners(map)
    for _, tileset in ipairs(map.tilesets) do
        for _, set in ipairs(tileset.wangsets or {}) do
            local wet = {}
            for i, colour in ipairs(set.colors or {}) do
                if colour.name == "Water" or colour.name == "Deep water" then
                    wet[i] = true
                end
            end
            if next(wet) then
                local byGid = {}
                for _, wangtile in ipairs(set.wangtiles) do
                    -- wangid: top, top-right, right, bottom-right, bottom, bottom-left, left, top-left
                    local w = wangtile.wangid
                    local c = { wet[w[8]] == true, wet[w[2]] == true, wet[w[4]] == true, wet[w[6]] == true }
                    if c[1] or c[2] or c[3] or c[4] then
                        byGid[tileset.firstgid + wangtile.tileid] = c
                    end
                end
                return byGid
            end
        end
    end
    return {}
end

-- the same variant pick as the preview tool: fixed per cell, so the water looks the same every time
local function variant(cx, cy, count)
    return (cx * 92821 + cy * 68917 + cx * cy * 31) % 1000003 % count
end

function water.load(map)
    cells, corners, shapes, batchFrame, dry = {}, {}, {}, -1, {}
    -- tile objects on the "flat" layer whose tile has the property dry (the bridge) are no water to swim in
    local flat = map.layers["flat"]
    for _, object in ipairs(flat and flat.objects or {}) do
        local tile = object.gid and map.tiles[object.gid]
        if tile and tile.properties and tile.properties.dry then
            -- tile objects hang from their bottom-left corner
            table.insert(dry, { x = object.x, y = object.y - tile.height, width = tile.width, height = tile.height })
        end
    end
    local layer = map.layers["ground"]
    if not layer or layer.type ~= "tilelayer" then
        return
    end
    local byGid = waterCorners(map)
    for y = 1, layer.height do
        local lastShape, lastVariant
        for x = 1, layer.width do
            local tile = layer.data[y] and layer.data[y][x]
            local c = tile and byGid[tile.gid]
            if c then
                local shape = (c[1] and "W" or "G") .. (c[2] and "W" or "G") .. (c[3] and "W" or "G") .. (c[4] and "W" or "G")
                local rows = ROWS[shape]
                local v = variant(x - 1, y - 1, rows.count)
                if shape == lastShape and v == lastVariant then
                    v = (v + 1) % rows.count -- never the same surge right next to each other
                end
                lastShape, lastVariant = shape, v
                table.insert(cells, { x = (x - 1) * T, y = (y - 1) * T, row = rows.first + v })
                corners[x - 1] = corners[x - 1] or {}
                corners[x - 1][y - 1] = c
                shapes[x - 1] = shapes[x - 1] or {}
                shapes[x - 1][y - 1] = shape
            else
                lastShape = nil
            end
        end
    end
    batch = love.graphics.newSpriteBatch(image, math.max(1, #cells), "stream")
end

function water.update(dt)
    water.clock = water.clock + dt
end

function water.draw()
    if #cells == 0 then
        return
    end
    local frame = math.floor(water.clock / FRAME_TIME) % FRAMES
    if frame ~= batchFrame then
        batch:clear()
        for _, cell in ipairs(cells) do
            batch:add(quads[cell.row][frame], cell.x, cell.y)
        end
        batchFrame = frame
    end
    love.graphics.draw(batch)
end

-- runs draw() so that it only shows on the water, with the water's real outline (the shores' rounded corners,
-- the banks): the mask tiles of the cells under the rectangle x0, y0 - x1, y1 (map pixels) go into the stencil
-- first. Maps without painted lakes have no mask, so there everything is drawn.
function water.clip(draw, x0, y0, x1, y1)
    if #cells == 0 then
        draw()
        return
    end
    love.graphics.stencil(function()
        love.graphics.setShader(maskShader)
        for cx = math.floor(x0 / T), math.floor(x1 / T) do
            for cy = math.floor(y0 / T), math.floor(y1 / T) do
                local shape = shapes[cx] and shapes[cx][cy]
                if shape then
                    love.graphics.draw(maskImage, maskQuads[shape], cx * T, cy * T)
                end
            end
        end
        love.graphics.setShader()
    end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)
    draw()
    love.graphics.setStencilTest()
end

-- Something in the water under its surface (sinking, or coming up out of it): draw(tint) draws it where it is. What
-- is above the waterline wl (the map row of the water's surface where it went in: rows from wl down are under it)
-- shows as it is (tint nil, or {1, 1, 1, fade}); what is under it is seen through the water: only where there is
-- water, in bands of SUNK.band rows, each tinted bluer and darker and fainter the deeper it lies (gone at SUNK.deep
-- px), now and then a band a pixel aside (the surface bends the light). tint = {r, g, b, a}: what to multiply its
-- colour by. x: its middle, w: half its width (with room for a tilt), h: how far up it reaches over wl, fade: all of
-- it fainter (0-1). The stencils reset the shader, so the focus look is put back after each.
local SUNK = { band = 2, deep = 46, near = { 0.8, 0.92, 0.96 }, far = { 0.34, 0.52, 0.68 }, alpha = 0.85 }
function water.drawSunk(draw, x, wl, w, h, fade)
    local focus = require("src/gameplay/focusview")
    fade = fade or 1
    local x0, x1 = math.floor(x - w), math.ceil(x + w)
    local function rect(y0, y1)
        love.graphics.rectangle("fill", x0, y0, x1 - x0, y1 - y0)
    end
    love.graphics.setShader()
    love.graphics.stencil(function() rect(wl - h, wl) end, "replace", 1)
    love.graphics.setStencilTest("greater", 0)
    focus.resume()
    draw(fade < 1 and { 1, 1, 1, fade } or nil)
    -- under it: where there is water (1), and each band in turn on top of that (2)
    love.graphics.setShader()
    if #cells == 0 then
        love.graphics.stencil(function() rect(wl, wl + SUNK.deep) end, "replace", 1)
    else
        love.graphics.stencil(function()
            love.graphics.setShader(maskShader)
            for cx = math.floor(x0 / T), math.floor(x1 / T) do
                for cy = math.floor(wl / T), math.floor((wl + SUNK.deep) / T) do
                    local shape = shapes[cx] and shapes[cx][cy]
                    if shape then
                        love.graphics.draw(maskImage, maskQuads[shape], cx * T, cy * T)
                    end
                end
            end
            love.graphics.setShader()
        end, "replace", 1)
    end
    for d = 0, SUNK.deep - 1, SUNK.band do
        local k = (d + SUNK.band / 2) / SUNK.deep
        local a = SUNK.alpha * (1 - k) ^ 1.6 * fade
        if a < 0.02 then
            break
        end
        love.graphics.setShader()
        love.graphics.stencil(function() rect(wl + d, wl + d + SUNK.band) end, "increment", 1, true)
        love.graphics.setStencilTest("equal", 2)
        focus.resume()
        local dx = math.floor(math.sin(water.clock * 2.6 + (wl + d) * 0.83) * (0.6 + 0.5 * k) + 0.5)
        love.graphics.push()
        love.graphics.translate(dx, 0)
        draw({ SUNK.near[1] + (SUNK.far[1] - SUNK.near[1]) * k, SUNK.near[2] + (SUNK.far[2] - SUNK.near[2]) * k,
            SUNK.near[3] + (SUNK.far[3] - SUNK.near[3]) * k, a })
        love.graphics.pop()
        love.graphics.setShader()
        love.graphics.stencil(function() rect(wl + d, wl + d + SUNK.band) end, "decrement", 1, true)
    end
    love.graphics.setStencilTest()
    love.graphics.setColor(1, 1, 1, 1)
    focus.resume()
end

local function cornerAt(c, left, top)
    if top then
        if left then return c[1] else return c[2] end
    end
    if left then return c[4] else return c[3] end
end

-- is the point (in map pixels) in the water? Each quarter of a cell belongs to its corner.
function water.isWater(px, py)
    local cx, cy = math.floor(px / T), math.floor(py / T)
    local c = corners[cx] and corners[cx][cy]
    if not c then
        return false
    end
    for _, r in ipairs(dry) do
        if px >= r.x and px < r.x + r.width and py >= r.y and py < r.y + r.height then
            return false
        end
    end
    local lx, ly = px - cx * T, py - cy * T
    local left, top = lx < 8, ly < 8
    if not cornerAt(c, left, top) then
        return false
    end
    -- below grass the bank comes first (rows 8-13 of the cell); the water starts at its foot
    if not top and not cornerAt(c, left, true) and ly < 12 then
        return false
    end
    return true
end

return water
