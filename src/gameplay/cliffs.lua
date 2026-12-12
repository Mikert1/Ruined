-- Cliffs: the tall 16x32 tiles on the tile layers "cliffs", "cliffs2", "cliffs3", ... (one layer per height level;
-- the sketch map has four, up to "cliffs4").
-- A cliff tile hangs from its cell like every tall tile in Tiled: its bottom is the bottom of the cell and its
-- top half reaches into the cell above. A level's face can stand right behind a lower level's face, so the
-- layers are drawn interleaved per row (row 1 of every level, then row 2, ...): a lower face in front then
-- covers the higher face behind it. STI draws each layer on its own, which would put a whole level on top.
-- The collision comes from the tiles' own collision boxes (the STI bump plugin adds them).
-- Tiles with the property stairs = true are stairs: walking on them slows the player like the old stairs.
local cliffs = {}

local batches = {} -- sprite batches in draw order
local layers = {}  -- the cliff layers, lowest level first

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

function cliffs.load(map)
    batches, layers = {}, {}
    for _, layer in ipairs(map.layers) do
        if layer.type == "tilelayer" and levelOf(layer.name) then
            table.insert(layers, layer)
        end
    end
    table.sort(layers, function(a, b) return levelOf(a.name) < levelOf(b.name) end)
    if #layers == 0 then
        return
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

return cliffs
