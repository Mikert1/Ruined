-- The card games' front door (reworked 2026-12-21; the first version only dealt 3 random cards into a hand).
-- In the inn, standing by its long table, the interact key (E) opens the card table (cards/cardtable.lua) with 31
-- (cards/thirtyone.lua); L opens it anywhere (dev key). Esc or its Leave button closes it. While it is open the game
-- is frozen and the keys and the mouse go to the table.
local cardtable = require("src/gameplay/cards/cardtable")
local thirtyone = require("src/gameplay/cards/thirtyone")

local minigame = {}

-- the inn's furniture you can play cards at (names of pieces in its inside.lua), and how close you must stand (px)
local TABLES = { ["long table"] = true }
local NEAR = 18

local open = false -- the table was opened from here and the game is frozen for it
local marker, markerShadow

function minigame.isOpen()
    return cardtable.isOpen()
end

function minigame.start(game_)
    if cardtable.active then return end
    cardtable.open(game_ or thirtyone)
    open = true
    game.freeze = true
end

function minigame.stop()
    if cardtable.active then cardtable.close() end
end

-- the inn's card table, if the player stands by it: its name and box on the map
function minigame.tableNear()
    if game.state ~= 0 or game.freeze then return nil end
    local interiors = require("src/gameplay/interiors")
    if not interiors.pieceNear then return nil end
    return interiors.pieceNear(TABLES, player.x + player.width / 2, player.y + player.height / 2, NEAR)
end

function minigame.update(dt)
    cardtable.update(dt)
    if open and not cardtable.active then
        open = false
        game.freeze = false -- the table was closed (Esc or Leave)
    end
end

function minigame.draw()
    cardtable.draw()
end

-- over the world, inside the camera (main.lua): the game marker over the table you can play at
function minigame.drawWorld()
    local name, x, y, w = minigame.tableNear()
    if not name then return end
    marker = marker or love.graphics.newImage("assets/textures/gui/dialogue/game.png")
    markerShadow = markerShadow or love.graphics.newImage("assets/textures/gui/dialogue/interactshadow.png")
    local mx = math.floor(x + w / 2 - marker:getWidth() / 2)
    local my = math.floor(y - marker:getHeight() + 4 + math.sin(love.timer.getTime() * 3) * 1.5 + 0.5)
    love.graphics.setShader()
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(markerShadow, mx, my)
    love.graphics.setColor(0, 1, 1)
    love.graphics.draw(marker, mx, my)
    love.graphics.setColor(1, 1, 1)
end

function minigame.mousemoved(x, y)
    cardtable.mousemoved(x, y)
end

function minigame.mousepressed(x, y, b)
    cardtable.mousepressed(x, y, b)
end

function minigame.mousereleased(x, y, b)
    cardtable.mousereleased(x, y, b)
end

function minigame.keypressed(key)
    cardtable.keypressed(key)
end

function minigame.status()
    return cardtable.status()
end

return minigame
