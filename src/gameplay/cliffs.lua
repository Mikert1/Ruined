-- Cliffs: the tall 16x32 tiles on the tile layers "cliffs", "cliffs2", "cliffs3", ... (one layer per height level;
-- the sketch map has four, up to "cliffs4").
-- A cliff tile hangs from its cell like every tall tile in Tiled: its bottom is the bottom of the cell and its
-- top half reaches into the cell above. A level's face can stand right behind a lower level's face, so the
-- layers are drawn interleaved per row (row 1 of every level, then row 2, ...): a lower face in front then
-- covers the higher face behind it. STI draws each layer on its own, which would put a whole level on top.
-- The collision comes from the tiles' own collision boxes (the STI bump plugin adds them).
-- Tiles with the property stairs = true are stairs: walking on them slows the player like the old stairs.
-- The levels' shapes come from the "Cliffs" terrain set: per tile which corners are high (cliffs.stateAt and
-- cliffs.levelAt, used by the thrown rocks to fly off a plateau and fall to the ground below).
local cliffs = {}

cliffs.HEIGHT = 28 -- px a level stands above the one below it: the south faces' height

local batches = {} -- sprite batches in draw order
local layers = {}  -- the cliff layers, lowest level first
local maxLevel = 0
local shapes = {}  -- shapes[level][cy][cx] = the corners of that cell's tile (cx, cy from 0), as bits

-- the corners as bits: top-left, top-right, bottom-right, bottom-left
local TL, TR, BR, BL = 1, 2, 4, 8
local RIM = 8       -- a north edge runs through the middle of its cell: the top starts on this row
local FACE_UP = 14  -- a south face stands on row 13 of its cell and reaches 14 rows into the cell above

-- "cliffs" is level 1, "cliffsN" level N
local function levelOf(name)
    if name == "cliffs" then
        return 1
    end
    local n = name:match("^cliffs(%d+)$")
    return n and tonumber(n)
end

function cliffs.isCliffLayer(name)
    return levelOf(name) ~= nil
end

-- the level of a cliff layer (nil for any other layer)
cliffs.levelOf = levelOf

-- which corners of each cliff tile are high, by gid, read from the map's "Cliffs" terrain set
local function cliffCorners(map)
    local byGid = {}
    for _, tileset in ipairs(map.tilesets) do
        for _, set in ipairs(tileset.wangsets or {}) do
            if set.name == "Cliffs" then
                for _, wangtile in ipairs(set.wangtiles) do
                    -- wangid: top, top-right, right, bottom-right, bottom, bottom-left, left, top-left
                    local w = wangtile.wangid
                    local bits = (w[8] ~= 0 and TL or 0) + (w[2] ~= 0 and TR or 0) + (w[4] ~= 0 and BR or 0) + (w[6] ~= 0 and BL or 0)
                    byGid[tileset.firstgid + wangtile.tileid] = bits
                end
            end
        end
    end
    return byGid
end

-- Under a bridge's deck the cliffs are painted like everywhere else (the gorge's walls go on under the rope bridge),
-- but their walls would block it: the colliders of cliff tiles whose box's middle is on the deck (a dry tile on the
-- `flat` layer, between its rails: the boxes named north and south) are taken out of the bump world, and out of the
-- map's list of them, which bump_removeLayer goes through when the map is left.
local function clearUnderDecks(map)
    local flat, list = map.layers["flat"], map.bump_collidables
    if not flat or not flat.objects or not list or not map.bump_world then
        return
    end
    local decks = {}
    for _, object in ipairs(flat.objects) do
        local tile = object.gid and map.tiles[object.gid]
        local boxes = tile and tile.properties and tile.properties.dry and tile.objectGroup and tile.objectGroup.objects
        local north, south
        for _, b in ipairs(boxes or {}) do
            if b.name == "north" then north = b elseif b.name == "south" then south = b end
        end
        if north and south then
            local top = object.y - tile.height
            decks[#decks + 1] = { x0 = object.x, x1 = object.x + tile.width, y0 = top + north.y + north.height,
                y1 = top + south.y }
        end
    end
    for i = #list, 1, -1 do
        local item = list[i]
        if item.layer and levelOf(item.layer.name) then
            local cx, cy = item.x + item.width / 2, item.y + item.height / 2
            for _, d in ipairs(decks) do
                if cx > d.x0 and cx < d.x1 and cy > d.y0 and cy < d.y1 then
                    if map.bump_world:hasItem(item) then
                        map.bump_world:remove(item)
                    end
                    table.remove(list, i)
                    break
                end
            end
        end
    end
end

function cliffs.load(map)
    clearUnderDecks(map)
    batches, layers, shapes, maxLevel = {}, {}, {}, 0
    for _, layer in ipairs(map.layers) do
        if layer.type == "tilelayer" and levelOf(layer.name) then
            table.insert(layers, layer)
        end
    end
    table.sort(layers, function(a, b) return levelOf(a.name) < levelOf(b.name) end)
    if #layers == 0 then
        return
    end

    -- each level's shape: the corners of every cell's tile
    local byGid = cliffCorners(map)
    for _, layer in ipairs(layers) do
        local grid = {}
        for y = 1, map.height do
            local row = layer.data[y]
            for x = 1, map.width do
                local tile = row and row[x]
                local bits = tile and byGid[tile.gid]
                if bits and bits ~= 0 then
                    grid[y - 1] = grid[y - 1] or {}
                    grid[y - 1][x - 1] = bits
                end
            end
        end
        shapes[levelOf(layer.name)] = grid
        maxLevel = math.max(maxLevel, levelOf(layer.name))
    end

    -- one batch per run of tiles from the same image, in the interleaved order
    local batch, image
    for y = 1, map.height do
        for _, layer in ipairs(layers) do
            local row = layer.data[y]
            for x = 1, map.width do
                local tile = row and row[x]
                if tile then
                    local tileset = map.tilesets[tile.tileset]
                    if tileset.image ~= image then
                        image = tileset.image
                        batch = love.graphics.newSpriteBatch(image, 1000)
                        table.insert(batches, batch)
                    end
                    -- bottom of the tile on the bottom of its cell (as STI and Tiled place tall tiles)
                    batch:add(tile.quad,
                        (x - 1) * map.tilewidth + tile.offset.x,
                        y * map.tileheight - tileset.tileheight + tile.offset.y)
                end
            end
        end
    end
end

function cliffs.draw()
    for _, batch in ipairs(batches) do
        love.graphics.draw(batch)
    end
end

-- Is the map point (x, y) (the player's feet) on stairs? A stair tile covers its cell and the cell above.
-- Its properties stairsTop and stairsBottom give the rows where its steps are, in pixels from its own cell's
-- top (negative = up in the cell above). The stairs are two tiles tall: the bottom piece on the cliff face's
-- cell and the top piece on the cell above it.
function cliffs.isStairs(x, y)
    if #layers == 0 then
        return false
    end
    local tw, th = currentWorld.tilewidth, currentWorld.tileheight
    local cx = math.floor(x / tw) + 1
    local cy = math.floor(y / th) + 1
    for _, layer in ipairs(layers) do
        for ty = cy, cy + 1 do
            local row = layer.data[ty]
            local tile = row and row[cx]
            if tile and tile.properties.stairs then
                local localY = y - (ty - 1) * th
                local top = tile.properties.stairsTop or -14
                local bottom = tile.properties.stairsBottom or 14
                if localY >= top and localY < bottom then
                    return true
                end
            end
        end
    end
    return false
end

-- What the map point (x, y) is for a level: "top" (that level's ground, where things on it stand), "face" (its south
-- face, which hides the strip of top right behind its edge) or "low" (below it: outside it, or its side walls, which
-- stand on the low ground). Worked out per half cell like the tiles (cliff_geom.py): a half column whose top corner
-- is high and bottom corner low is a face from 14 rows up in the cell above down to row 13; one whose bottom corner
-- only is high is a north edge, the top starting on row 8.
function cliffs.stateAt(level, x, y)
    local grid = shapes[level]
    if not grid then
        return "low"
    end
    local cx, cy = math.floor(x / 16), math.floor(y / 16)
    local ly = y - cy * 16
    local right = x - cx * 16 >= 8
    local top, bottom = right and TR or TL, right and BR or BL
    -- a face standing in the cell below reaches up into this one
    local below = grid[cy + 1] and grid[cy + 1][cx]
    if below and ly >= 16 - FACE_UP and below % (2 * top) >= top and below % (2 * bottom) < bottom then
        return "face"
    end
    local own = grid[cy] and grid[cy][cx]
    if not own then
        return "low"
    end
    local high, highBelow = own % (2 * top) >= top, own % (2 * bottom) >= bottom
    if high then
        if highBelow then
            return "top"
        end
        return ly < 14 and "face" or "low"
    end
    if highBelow and ly >= RIM then
        return "top"
    end
    return "low"
end

-- the level of the ground at the map point (x, y): the highest level whose top it is, 0 below every cliff
function cliffs.levelAt(x, y)
    for level = maxLevel, 1, -1 do
        if cliffs.stateAt(level, x, y) == "top" then
            return level
        end
    end
    return 0
end

return cliffs
