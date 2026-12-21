-- The playing cards (since 2026-12-21): what a card is, the decks, the shuffle and the cards' pictures.
-- A card is a string id "suit:rank" (e.g. "cryonium:q"), so a game's state and its events are plain data that can
-- later be sent to another player as they are. The pictures are the cards drawn long ago
-- (assets/textures/gui/minigame/cards/<suit folder>/<rank>.png, 36x56); they will be redrawn by someone else, so
-- keep the size and the file names.
local deck = {}

deck.W, deck.H = 36, 56 -- a card's picture

deck.SUITS = { "stone", "cryonium", "calorite", "leaf" }
-- the picture folder of each suit (the green leaf suit's folder was never named: it is called "name")
local FOLDER = { stone = "stone", cryonium = "cryonium", calorite = "calorite", leaf = "name" }
deck.RANKS = { "a", "2", "3", "4", "5", "6", "7", "8", "9", "10", "j", "q", "k" }
deck.SHORT = { "7", "8", "9", "10", "j", "q", "k", "a" } -- the 32-card deck (31, and many old games)

local DIR = "assets/textures/gui/minigame/cards/"

function deck.id(suit, rank)
    return suit .. ":" .. rank
end

function deck.parse(id)
    return id:match("^([^:]+):(.+)$")
end

-- every card of the ranks given (deck.RANKS when nil), in order; jokers = how many jokers to add ("joker:1", ...)
function deck.new(ranks, jokers)
    local list = {}
    for _, suit in ipairs(deck.SUITS) do
        for _, rank in ipairs(ranks or deck.RANKS) do
            list[#list + 1] = deck.id(suit, rank)
        end
    end
    for i = 1, jokers or 0 do
        list[#list + 1] = "joker:" .. i
    end
    return list
end

-- shuffles a list in place; random(n) gives a whole number from 1 to n (love.math's generator, or a seeded one)
function deck.shuffle(list, random)
    for i = #list, 2, -1 do
        local j = random(i)
        list[i], list[j] = list[j], list[i]
    end
    return list
end

-- the pictures, loaded the first time they are drawn
local images = {}
local function load(path)
    if not images[path] then
        local image = love.graphics.newImage(path)
        image:setFilter("nearest", "nearest")
        images[path] = image
    end
    return images[path]
end

function deck.image(id)
    local suit, rank = deck.parse(id)
    if suit == "joker" then
        return load(DIR .. "other/joker.png")
    end
    return load(DIR .. FOLDER[suit] .. "/" .. rank .. ".png")
end

function deck.back()
    return load(DIR .. "other/back.png")
end

return deck
