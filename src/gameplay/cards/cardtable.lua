-- The card table (since 2026-12-21): a full-screen close-up of a table in the inn, the cards on it, the players round
-- it. It plays a card game whose rules live in their own module (thirtyone.lua: new, legal, apply, view, filter, bot);
-- the table only shows what the rules say happened and turns clicks into actions.
--
-- Seats: up to 8, clockwise from you at the bottom (slot 0): the left side (slots 1 lower, 2 upper), the top (3, 4, 5),
-- the right side (6 upper, 7 lower). Each seat is "you", a "bot", or later a "remote" player. Everything a seat does
-- goes through act(seat, action); everything the table shows comes from the events the rules return, filtered for
-- your seat (cardgame.filter), so the table never knows more than you may: other hands are face-down cards it can't read
-- until they are shown. A networked game later can feed the same events from a host and send your actions to it.
--
-- Drawing: everything is drawn at 1 px per art pixel into a canvas (VW x VH) that is scaled up by a whole number (S),
-- so the cards stay crisp; text is drawn over it at screen resolution (the game's font).
local deck = require("src/gameplay/cards/deck")

local ct = { active = false }

local CW, CH = deck.W, deck.H
local STEP = CW + 4             -- your hand and the pot: a card and a gap
local FAN = 11                  -- the other players' hands: how far each card lies from the next
local PW, PH = 48, 19           -- a name plate
local BW, BH = 46, 13           -- a button
local SHADOW = { 38 / 255, 37 / 255, 37 / 255, 85 / 255 }
local GOLD = { 1, 0.86, 0.55 }
local CREAM = { 0.95, 0.91, 0.82 }
local INK = { 0.17, 0.09, 0.06 }
local RED = { 0.95, 0.42, 0.33 }
local TABLE_DIR = "assets/textures/gui/minigame/table/"
local FONT = "assets/fonts/berylium bd.otf"

local BOT_NAMES = { "Gambler", "Innkeeper", "Smith", "Miller", "Farmer", "Baker", "Carpenter", "Old man" }
local START_SLOTS = { 2, 4, 6 } -- the lobby starts with a player left, across and right of you
local SIDE = { [0] = "bottom", "left", "left", "top", "top", "top", "right", "right" }

-- the game being played and its state (the rules' own; only read through cardgame.legal / cardgame.view)
local cardgame, state, rng
local mode          -- "lobby" or "game"
local seats = {}    -- by slot (0-7): { kind = "you" | "bot", name, mind }
local players = {}  -- by seat (play order): { slot, kind, name, mind }
local you           -- your seat
local cards = {}    -- the physical cards on the table (sprites)
local zones         -- where they lie: deck, discard (lists, bottom first), pot (by slot), hands[seat] (by slot)
local shown         -- what the table shows: lives, out, dealer, turn, closer, scores, losers, winner
local queue = {}    -- events waiting to be shown
local busy = 0      -- seconds until the next event
local clock = 0
local fade, closing = 0, false
local bubbles, pops = {}, {}
local shakeT, flashT = 0, 0
local shuffleT = 0
local drag, sel, hover, pressed
local buttons = {}
local rulesOpen = false
local cursorColor -- the game's cursor colour, put back when the table closes

-- the screen: S screen px per art px, the canvas VW x VH, drawn at (OX, OY)
local S, VW, VH, OX, OY
local canvas, planks, plankQuad, ui, shade, glow
local A = {}        -- by slot: { x, y, r (the hand's middle and how it lies), plate = { x, y }, side }
local potY, deckX, discardX, cx

---------------------------------------------------------------------------------------------------------------------
-- pictures and text
---------------------------------------------------------------------------------------------------------------------
local Q = {}
local function quad(x, y, w, h)
    return love.graphics.newQuad(x, y, w, h, ui:getDimensions())
end
local function nineQuads(x, y)
    local t = {}
    local c = { 0, 4, 8 }
    local s = { 4, 4, 4 }
    for j = 1, 3 do
        for i = 1, 3 do
            t[#t + 1] = quad(x + c[i], y + c[j], s[i], s[j])
        end
    end
    return t
end

local function loadArt()
    if ui then return end
    ui = love.graphics.newImage(TABLE_DIR .. "ui.png")
    planks = love.graphics.newImage(TABLE_DIR .. "planks.png")
    planks:setWrap("repeat", "repeat")
    Q.button = { normal = nineQuads(0, 0), hover = nineQuads(12, 0), pressed = nineQuads(24, 0), disabled = nineQuads(36, 0) }
    Q.plate = { normal = nineQuads(48, 0), turn = nineQuads(60, 0), out = nineQuads(72, 0) }
    Q.bubble = nineQuads(84, 0)
    Q.tail = quad(96, 0, 7, 4)
    Q.pebble = { quad(0, 12, 7, 6), quad(8, 12, 7, 6), quad(16, 12, 7, 6) }
    Q.lost = quad(24, 12, 7, 6)
    Q.chip = quad(32, 12, 9, 9)
end

-- a 12x12 nine-slice (corners 4 px) stretched over x, y, w, h
local function nine(q, x, y, w, h)
    local xs = { x, x + 4, x + w - 4 }
    local ys = { y, y + 4, y + h - 4 }
    local sw = { 1, (w - 8) / 4, 1 }
    local sh = { 1, (h - 8) / 4, 1 }
    local k = 1
    for j = 1, 3 do
        for i = 1, 3 do
            love.graphics.draw(ui, q[k], xs[i], ys[j], 0, sw[i], sh[j])
            k = k + 1
        end
    end
end

local fonts = {}
local function fontFor(size)
    local px = math.max(6, math.floor(size * S * 1.1 + 0.5))
    if not fonts[px] then
        fonts[px] = love.graphics.newFont(FONT, px)
    end
    return fonts[px]
end
local function textWidth(str, size)
    return fontFor(size):getWidth(str) / S
end

-- text is drawn after the canvas, at screen resolution: queued here in art px
local texts = {}
local function text(str, x, y, size, color, align)
    texts[#texts + 1] = { str = str, x = x, y = y, size = size, color = color or CREAM, align = align or "left" }
end

---------------------------------------------------------------------------------------------------------------------
-- sounds (assets/audio/card_*.ogg; a missing one is skipped)
---------------------------------------------------------------------------------------------------------------------
local VOLUME = 0.55
local sounds = {}
local function play(name, volume, pitch)
    if sounds[name] == nil then
        local ok, src = pcall(love.audio.newSource, "assets/audio/card_" .. name .. ".ogg", "static")
        sounds[name] = ok and src or false
    end
    local src = sounds[name]
    if src then
        local s = src:clone()
        s:setVolume(VOLUME * (volume or 1) * (0.9 + rng:random() * 0.2))
        s:setPitch((pitch or 1) * (0.95 + rng:random() * 0.1))
        s:play()
    end
end

---------------------------------------------------------------------------------------------------------------------
-- the screen and the places on the table
---------------------------------------------------------------------------------------------------------------------
local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }

-- the lantern's light over the table: darker towards the edges, a warm glow in the middle, in dithered steps
local function lights()
    local sd = love.image.newImageData(VW, VH)
    local gd = love.image.newImageData(VW, VH)
    local mx, my = VW / 2, VH * 0.5
    sd:mapPixel(function(x, y)
        local nx, ny = (x + 0.5 - mx) / (VW * 0.62), (y + 0.5 - my) / (VH * 0.78)
        local d = math.sqrt(nx * nx + ny * ny)
        local dark = math.max(0, math.min(1, (d - 0.45) / 0.75)) ^ 1.4 * 0.55
        local th = (BAYER[(y % 4) * 4 + x % 4 + 1] + 0.5) / 16
        return 0, 0, 0, math.floor(dark / 0.06 + th) * 0.06
    end)
    gd:mapPixel(function(x, y)
        local nx, ny = (x + 0.5 - mx) / (VW * 0.5), (y + 0.5 - my) / (VH * 0.6)
        local d = math.sqrt(nx * nx + ny * ny)
        local g = math.max(0, 1 - d / 0.9) ^ 2 * 0.14
        local th = (BAYER[(y % 4) * 4 + x % 4 + 1] + 0.5) / 16
        return 1, 0.76, 0.46, math.floor(g / 0.035 + th) * 0.035
    end)
    shade, glow = love.graphics.newImage(sd), love.graphics.newImage(gd)
end

local function resize()
    local w, h = love.graphics.getDimensions()
    S = math.max(1, math.min(math.floor(h / 240), math.floor(w / 400)))
    VW, VH = math.floor(w / S), math.floor(h / S)
    OX, OY = math.floor((w - VW * S) / 2), math.floor((h - VH * S) / 2)
    canvas = love.graphics.newCanvas(VW, VH)
    canvas:setFilter("nearest", "nearest")
    plankQuad = love.graphics.newQuad(0, 0, VW, VH, planks:getDimensions())
    lights()
    cx = math.floor(VW / 2)
    local top = 6 + CH / 2
    local dx = math.floor(math.max(84, math.min(150, VW * 0.27)))
    local ly1, ly2 = math.floor(VH * 0.33), math.floor(VH * 0.66)
    A[0] = { x = cx, y = VH - 6 - CH / 2, r = 0 }
    A[1] = { x = 6 + CH / 2, y = ly2, r = math.pi / 2 }
    A[2] = { x = 6 + CH / 2, y = ly1, r = math.pi / 2 }
    A[3] = { x = cx - dx, y = top, r = math.pi }
    A[4] = { x = cx, y = top, r = math.pi }
    A[5] = { x = cx + dx, y = top, r = math.pi }
    A[6] = { x = VW - 6 - CH / 2, y = ly1, r = -math.pi / 2 }
    A[7] = { x = VW - 6 - CH / 2, y = ly2, r = -math.pi / 2 }
    for slot = 0, 7 do
        local a = A[slot]
        a.side = SIDE[slot]
        if a.side == "bottom" then
            a.plate = { x = cx - STEP - CW / 2 - 8 - PW, y = VH - 8 - PH }
        elseif a.side == "top" then
            a.plate = { x = a.x - PW / 2, y = 6 + CH + 3 }
        elseif a.side == "left" then
            a.plate = { x = 6, y = a.y + CW / 2 + FAN + 2 }
        else
            a.plate = { x = VW - 6 - PW, y = a.y + CW / 2 + FAN + 2 }
        end
    end
    potY = math.floor(VH / 2) + 2
    deckX, discardX = cx - STEP - CW / 2 - 12 - CW / 2, cx + STEP + CW / 2 + 12 + CW / 2
end

-- where a card of a zone lies: x, y (its middle), r
local function handSpot(seat, i)
    local a = A[players[seat].slot]
    if a.side == "bottom" then
        return a.x + (i - 2) * STEP, a.y, 0
    end
    local d = (i - 2) * FAN
    return a.x + math.floor(d * math.cos(a.r) + 0.5), a.y + math.floor(d * math.sin(a.r) + 0.5), a.r
end
local function potSpot(i)
    return cx + (i - 2) * STEP, potY, 0
end
local function pileSpot(x, k)
    local up = math.floor((k - 1) / 4) -- a little thicker every 4 cards
    return x - up, potY - up, 0
end

---------------------------------------------------------------------------------------------------------------------
-- the cards: tweens and flips
---------------------------------------------------------------------------------------------------------------------
local zCount = 0
local function ease(k)
    return 1 - (1 - k) ^ 3
end

local function moveTo(c, x, y, r, z, dur, delay)
    local r0 = c.r
    -- the short way round
    while r - r0 > math.pi do r0 = r0 + 2 * math.pi end
    while r0 - r > math.pi do r0 = r0 - 2 * math.pi end
    c.tw = { x0 = c.x, y0 = c.y, r0 = r0, x1 = x, y1 = y, r1 = r, t = -(delay or 0), d = dur or 0.28 }
    c.z = z
    zCount = zCount + 1
    c.order = zCount
end

local function flip(c, up, id, delay)
    if id then c.next = id end
    if c.fl then
        if c.fl.up == up then return end   -- already on its way there (it takes c.next at the turn)
        if c.face == up then c.fl = nil end -- on its way away from this side and not turned yet: it stays
    end
    if c.face == up and not c.fl and not (id and c.id ~= id) then
        if id then c.id, c.next = id, nil end
        return
    end
    c.fl = { t = -(delay or 0), d = 0.18, up = up }
end

local function updateCard(c, dt)
    if c.tw then
        local tw = c.tw
        tw.t = tw.t + dt
        local k = math.max(0, math.min(1, tw.t / tw.d))
        local e = ease(k)
        c.x = tw.x0 + (tw.x1 - tw.x0) * e
        c.y = tw.y0 + (tw.y1 - tw.y0) * e
        c.r = tw.r0 + (tw.r1 - tw.r0) * e
        c.air = tw.t > 0 and math.sin(math.pi * k) * 4 or 0
        if k >= 1 then
            c.x, c.y, c.r, c.air = tw.x1, tw.y1, tw.r1, 0
            c.tw = nil
        end
    end
    if c.fl then
        local fl = c.fl
        fl.t = fl.t + dt
        if fl.t >= fl.d / 2 and not fl.turned then   -- the turn: the other side (or another card) from here on
            fl.turned = true
            c.face = fl.up
            if c.next then c.id, c.next = c.next, nil end
        end
        if fl.t >= fl.d then
            c.fl = nil
        end
    end
    local want = c.want or 0
    c.lift = (c.lift or 0) + (want - (c.lift or 0)) * math.min(1, dt * 18)
end

-- the scale across while it flips (1 flat, 0 on its edge)
local function flipScale(c)
    if c.fl and c.fl.t > 0 then
        return math.max(0.08, math.abs(math.cos(math.pi * c.fl.t / c.fl.d)))
    end
    return 1
end

local function placeZone(c, zone, i, seat, dur, delay)
    local x, y, r, z
    if zone == "deck" then
        x, y, r = pileSpot(deckX, i)
        z = i
    elseif zone == "discard" then
        x, y, r = pileSpot(discardX, i)
        z = 100 + i
    elseif zone == "pot" then
        x, y, r = potSpot(i)
        z = 300 + i
    else
        x, y, r = handSpot(seat, i)
        z = 400 + players[seat].slot * 10 + (x + y) * 0.001
    end
    moveTo(c, x, y, r, z, dur, delay)
end

-- every card back where its zone says (after a resize)
local function relayout()
    for k, c in ipairs(zones.deck) do placeZone(c, "deck", k, nil, 0.01) end
    for k, c in ipairs(zones.discard) do placeZone(c, "discard", k, nil, 0.01) end
    for i, c in pairs(zones.pot) do placeZone(c, "pot", i, nil, 0.01) end
    for seat, h in pairs(zones.hands) do
        for i, c in pairs(h) do placeZone(c, "hand", i, seat, 0.01) end
    end
end

---------------------------------------------------------------------------------------------------------------------
-- talking: bubbles over a seat's plate
---------------------------------------------------------------------------------------------------------------------
local function say(seat, str, big, dur)
    for i = #bubbles, 1, -1 do
        if bubbles[i].seat == seat then table.remove(bubbles, i) end
    end
    bubbles[#bubbles + 1] = { seat = seat, str = str, big = big, t = 0, d = dur or 1.1 }
end

---------------------------------------------------------------------------------------------------------------------
-- showing the events
---------------------------------------------------------------------------------------------------------------------
local show = {}

function show.collect(e)
    local all = {}
    for _, c in ipairs(cards) do all[#all + 1] = c end
    zones = { deck = all, discard = {}, pot = {}, hands = {} }
    for seat in ipairs(players) do zones.hands[seat] = {} end
    for k, c in ipairs(all) do
        flip(c, false)
        placeZone(c, "deck", k, nil, 0.35, (k % 8) * 0.01)
    end
    shown.scores, shown.losers, shown.blitz, shown.closer, shown.turn = nil, nil, nil, nil, nil
    shown.dealer = e.dealer
    sel = nil
    play("gather", 0.8)
    return 0.5
end

function show.shuffle()
    shuffleT = 0.7
    play("shuffle", 1)
    return 0.75
end

function show.deal(e)
    local c = table.remove(zones.deck)
    if not c then return 0 end
    if e.to == "pot" then
        zones.pot[e.slot] = c
        placeZone(c, "pot", e.slot, nil, 0.24)
        flip(c, true, e.card, 0.1)
    else
        zones.hands[e.to][e.slot] = c
        placeZone(c, "hand", e.slot, e.to, 0.24)
        if e.card then
            flip(c, true, e.card, 0.12)
        end
    end
    play("deal", 0.55, 1.05)
    return 0.07
end

function show.turn(e)
    shown.turn = e.seat
    shown.closer = e.closer
    if e.seat == you then
        play("turn", 0.6)
    end
    return 0.12
end

function show.swap(e)
    local h, p = zones.hands[e.seat], zones.pot
    local a, b = h[e.hand], p[e.pot]
    h[e.hand], p[e.pot] = b, a
    placeZone(a, "pot", e.pot, nil, 0.32)
    flip(a, true, e.give, 0.05)
    placeZone(b, "hand", e.hand, e.seat, 0.32, 0.06)
    if e.seat == you then
        flip(b, true, e.take)
    else
        b.id = e.take
        flip(b, false, nil, 0.1)
        say(e.seat, "Swap")
    end
    play("slide", 0.8)
    sel = nil
    return e.seat == you and 0.4 or 0.6
end

function show.swapAll(e)
    local h, p = zones.hands[e.seat], zones.pot
    for i = 1, 3 do
        local a, b = h[i], p[i]
        h[i], p[i] = b, a
        placeZone(a, "pot", i, nil, 0.36, i * 0.05)
        flip(a, true, e.give[i], 0.08 + i * 0.05)
        placeZone(b, "hand", i, e.seat, 0.36, 0.1 + i * 0.05)
        if e.seat == you then
            flip(b, true, e.take[i])
        else
            b.id = e.take[i]
            flip(b, false, nil, 0.12)
        end
    end
    if e.seat ~= you then say(e.seat, "Swap all") end
    play("slide", 0.9, 0.9)
    sel = nil
    return e.seat == you and 0.55 or 0.75
end

function show.pass(e)
    say(e.seat, "Pass")
    play("tap", 0.6)
    return e.seat == you and 0.35 or 0.7
end

-- someone passed or swapped all: everyone else gets one last turn, then the hands are shown
function show.close(e)
    shown.closer, shown.closedBy = e.seat, e.by
    say(e.seat, e.by == "pass" and "Pass!" or "All!", true, 1.4)
    if e.seat ~= you then
        shown.note = { str = players[e.seat].name .. (e.by == "pass" and " passed" or " swapped all") ..
            ": everyone else gets one last turn", t = 2.2 }
    end
    shakeT = 0.25
    play("knock", 0.9)
    return 0.9
end

function show.blitz(e)
    say(e.seat, "31!", true, 2.0)
    flashT = 0.35
    shakeT = 0.25
    play("slam", 1)
    return 1.0
end

function show.reveal(e)
    local delay = 0
    for seat, hand in pairs(e.hands) do
        for i = 1, 3 do
            local c = zones.hands[seat] and zones.hands[seat][i]
            if c then
                if seat ~= you then
                    flip(c, true, hand[i], delay + i * 0.06)
                else
                    c.id = hand[i]
                end
            end
        end
        if seat ~= you then delay = delay + 0.22 end
    end
    shown.scores, shown.blitz = e.scores, e.blitz
    play("flip", 0.8)
    return delay + 0.9
end

function show.lifeLost(e)
    shown.losers = {}
    if #e.seats == 0 then
        shown.note = { str = "A tie: nobody loses a life", t = 2.5 }
    end
    for _, seat in ipairs(e.seats) do
        shown.losers[seat] = true
        shown.lives[seat] = e.lives[seat]
        pops[#pops + 1] = { seat = seat, i = e.lives[seat] + 1, t = 0 }
    end
    if #e.seats > 0 then play("pebble", 1) end
    return 1.4
end

function show.out(e)
    shown.out[e.seat] = true
    if e.seat == you then
        shown.note = { str = "You're out", t = 2.5 }
    else
        say(e.seat, "I'm out", false, 1.6)
    end
    return 0.6
end

function show.dealer(e)
    shown.dealer = e.seat
    return 0.4
end

function show.gameOver(e)
    shown.winner = e.winner
    shown.turn, shown.dealer = nil, nil
    if e.winner == you then play("win", 1) end
    return 0.3
end

---------------------------------------------------------------------------------------------------------------------
-- the game: seats, actions, bots
---------------------------------------------------------------------------------------------------------------------
local function random(n)
    return rng:random(n)
end

local function act(seat, action)
    local events, why = cardgame.apply(state, seat, action)
    if not events then
        print("[Cards ] " .. tostring(players[seat].name) .. ": " .. tostring(action.type) .. " " .. tostring(why))
        return false
    end
    for _, e in ipairs(events) do
        queue[#queue + 1] = cardgame.filter(e, you)
    end
    return true
end

local function newMind()
    return { closeAt = rng:random(25, 28), mistakes = rng:random(0, 15) / 100, think = 0.6 + rng:random() * 0.7 }
end

local function startGame()
    players = {}
    for slot = 0, 7 do
        local s = seats[slot]
        if s then
            players[#players + 1] = { slot = slot, kind = s.kind, name = s.name, mind = s.mind or newMind() }
            if s.kind == "you" then you = #players end
        end
    end
    local names = {}
    for i, p in ipairs(players) do names[i] = p.name end
    state = cardgame.new(names, nil, random)
    -- the physical cards, all in the deck
    local n = #deck.new(state.rules.deck == "full" and deck.RANKS or deck.SHORT)
    local old = cards
    cards = {}
    for k = 1, n do
        local c = old[k] or {}
        c.face, c.id, c.tw, c.fl, c.want, c.lift = false, nil, nil, nil, 0, 0
        local x, y, r = pileSpot(deckX, k)
        c.x, c.y, c.r, c.z, c.air = c.x or x, c.y or y, c.r or r, k, 0
        cards[k] = c
    end
    zones = { deck = {}, discard = {}, pot = {}, hands = {} }
    for k, c in ipairs(cards) do zones.deck[k] = c end
    for seat in ipairs(players) do zones.hands[seat] = {} end
    for k, c in ipairs(cards) do placeZone(c, "deck", k, nil, 0.3) end
    shown = { lives = {}, out = {}, dealer = state.dealer }
    for seat, p in ipairs(state.players) do shown.lives[seat] = p.lives end
    queue, busy, bubbles, pops, sel, drag = {}, 0.3, {}, {}, nil, nil
    mode = "game"
end

local function idle()
    return #queue == 0 and busy <= 0
end

-- what you may do now (only when the table has caught up)
local function legal()
    if mode ~= "game" or not idle() then return {} end
    return cardgame.legal(state, you)
end
local function canDo(t)
    for _, a in ipairs(legal()) do
        if a.type == t then return a end
    end
end

local function driveBots(dt)
    if mode ~= "game" or not idle() then return end
    for seat, p in ipairs(players) do
        if p.kind == "bot" then
            local options = cardgame.legal(state, seat)
            if #options > 0 then
                if not p.wait then
                    p.wait = options[1].type == "deal" and 1.2 or p.mind.think + rng:random() * 0.4
                    if shown.out[you] then p.wait = p.wait * 0.5 end
                end
                p.wait = p.wait - dt
                if p.wait <= 0 then
                    p.wait = nil
                    act(seat, cardgame.bot(cardgame.view(state, seat), p.mind, random))
                end
                return
            end
        end
    end
end

---------------------------------------------------------------------------------------------------------------------
-- opening and closing
---------------------------------------------------------------------------------------------------------------------
function ct.open(gameModule)
    cardgame = gameModule
    rng = rng or love.math.newRandomGenerator(os.time())
    loadArt()
    resize()
    if not next(seats) then
        seats[0] = { kind = "you", name = "You" }
        for i, slot in ipairs(START_SLOTS) do
            seats[slot] = { kind = "bot", name = BOT_NAMES[i], mind = newMind() }
        end
    end
    mode = "lobby"
    players, state, shown = {}, nil, { lives = {}, out = {} }
    -- the cards wait in the deck
    if #cards == 0 then
        for k = 1, 32 do
            local x, y, r = pileSpot(deckX, k)
            cards[k] = { x = x, y = y, r = r, z = k, face = false, lift = 0, air = 0 }
        end
    end
    zones = { deck = {}, discard = {}, pot = {}, hands = {} }
    for k, c in ipairs(cards) do
        zones.deck[k] = c
        c.face, c.fl = false, nil
        placeZone(c, "deck", k, nil, 0.01)
    end
    queue, busy, bubbles, pops, sel, drag, rulesOpen = {}, 0, {}, {}, nil, nil, false
    ct.active, closing = true, false
    cursorColor = cursorColor or _G.game.cursor.color
    play("gather", 0.6)
end

function ct.close()
    closing = true
    ct.active = false
    if cursorColor then _G.game.cursor.color = cursorColor end
end

function ct.isOpen()
    return ct.active or fade > 0
end

---------------------------------------------------------------------------------------------------------------------
-- input (screen px in, art px inside)
---------------------------------------------------------------------------------------------------------------------
local mouseX, mouseY = 0, 0
local function toArt(x, y)
    return (x - OX) / S, (y - OY) / S
end

local function inRect(x, y, rx, ry, rw, rh)
    return x >= rx and x < rx + rw and y >= ry and y < ry + rh
end

local function cardAt(c, x, y)
    if not c then return false end
    local horizontal = math.abs(math.sin(c.r)) > 0.7
    local w, h = horizontal and CH or CW, horizontal and CW or CH
    return inRect(x, y, c.x - w / 2, c.y - h / 2 - (c.lift or 0), w, h)
end

-- the card of yours or of the pot under the mouse: zone, index (never the card being dragged)
local function pick(x, y)
    if mode ~= "game" or not zones.hands[you] then return end
    local dragged = drag and drag.moved and drag.card
    for i = 3, 1, -1 do
        local c = zones.hands[you][i]
        if c ~= dragged and cardAt(c, x, y) then return "hand", i end
    end
    for i = 3, 1, -1 do
        local c = zones.pot[i]
        if c ~= dragged and cardAt(c, x, y) then return "pot", i end
    end
end

local function deckAt(x, y)
    local top = zones.deck[#zones.deck]
    return inRect(x, y, deckX - CW / 2 - 4, potY - CH / 2 - 10, CW + 8, CH + 14) or (top and cardAt(top, x, y))
end

local function seatRect(slot)
    local a = A[slot]
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    local horizontal = math.abs(math.sin(a.r)) > 0.7
    local w, h = horizontal and CH or CW, horizontal and CW or CH
    for i = 1, 3 do
        local x, y
        if a.side == "bottom" then
            x, y = a.x + (i - 2) * STEP, a.y
        else
            local d = (i - 2) * FAN
            x, y = a.x + d * math.cos(a.r), a.y + d * math.sin(a.r)
        end
        x0, y0 = math.min(x0, x - w / 2), math.min(y0, y - h / 2)
        x1, y1 = math.max(x1, x + w / 2), math.max(y1, y + h / 2)
    end
    return x0, y0, x1 - x0, y1 - y0
end

local function deckClick()
    if mode == "lobby" then
        local n = 0
        for _ in pairs(seats) do n = n + 1 end
        return n >= cardgame.minPlayers and "start"
    end
    if state.phase == "over" and idle() then return "again" end
    if canDo("deal") then return "deal" end
end

local function swapPair(zone, i, otherZone, j)
    if zone == "hand" and otherZone == "pot" then return i, j end
    if zone == "pot" and otherZone == "hand" then return j, i end
end

local function doSwap(h, p)
    if canDo("swap") then
        act(you, { type = "swap", hand = h, pot = p })
        sel, drag = nil, nil
        return true
    end
end

local function buildButtons()
    buttons = {}
    buttons[#buttons + 1] = { id = "leave", label = "Leave", x = 4, y = 4, w = 34, h = BH, enabled = true }
    buttons[#buttons + 1] = { id = "rules", label = "Rules", x = 42, y = 4, w = 34, h = BH, enabled = true }
    if mode == "game" and state.phase == "play" and state.turn == you and not shown.out[you] then
        local x = cx + STEP + CW / 2 + 8
        local y = VH - 8 - BH
        for k = #cardgame.buttons, 1, -1 do
            local b = cardgame.buttons[k]
            local a = canDo(b.type)
            local why
            if (b.type == "pass" or b.type == "swapAll") and not state.closer then
                why = "the others get one last turn" -- (shown while the mouse is over it)
            end
            buttons[#buttons + 1] = { id = b.type, label = b.label, x = x, y = y, w = BW, h = BH,
                enabled = a ~= nil, why = why }
            y = y - BH - 3
        end
    end
end

local function buttonAt(x, y)
    for _, b in ipairs(buttons) do
        if inRect(x, y, b.x, b.y, b.w, b.h) then return b end
    end
end

function ct.mousemoved(x, y)
    mouseX, mouseY = x, y
    if not ct.active then return end
    local ax, ay = toArt(x, y)
    if drag then
        if not drag.moved and math.abs(ax - drag.ax) + math.abs(ay - drag.ay) > 3 then
            drag.moved = true
            drag.card.tw = nil
            sel = nil
        end
        if drag.moved then
            drag.card.x, drag.card.y = ax - drag.dx, ay - drag.dy
        end
    end
end

function ct.mousepressed(x, y, b)
    if not ct.active or b ~= 1 then return end
    mouseX, mouseY = x, y
    local ax, ay = toArt(x, y)
    if rulesOpen then
        rulesOpen = false
        return
    end
    local btn = buttonAt(ax, ay)
    if btn then
        pressed = btn.enabled and btn.id or nil -- by its id: the buttons are built anew every frame
        return
    end
    local zone, i = pick(ax, ay)
    if zone and canDo("swap") then
        local c = zone == "hand" and zones.hands[you][i] or zones.pot[i]
        drag = { zone = zone, i = i, card = c, ax = ax, ay = ay, dx = ax - c.x, dy = ay - c.y, moved = false }
        return
    end
    local what = deckClick()
    if what and deckAt(ax, ay) then
        if what == "start" or what == "again" then
            startGame()
            play("tap", 0.8)
        else
            act(you, { type = "deal" })
        end
        return
    end
    if mode == "lobby" then
        for slot = 1, 7 do
            local sx, sy, sw, sh = seatRect(slot)
            local p = A[slot].plate
            if inRect(ax, ay, sx, sy, sw, sh) or inRect(ax, ay, p.x, p.y, PW, PH) then
                if seats[slot] then
                    seats[slot] = nil
                else
                    local used = {}
                    for _, s in pairs(seats) do used[s.name] = true end
                    local name = "Stranger"
                    for _, n in ipairs(BOT_NAMES) do
                        if not used[n] then name = n break end
                    end
                    seats[slot] = { kind = "bot", name = name, mind = newMind() }
                end
                play("tap", 0.7)
                return
            end
        end
    end
    sel = nil
end

function ct.mousereleased(x, y, b)
    if not ct.active or b ~= 1 then return end
    local ax, ay = toArt(x, y)
    if pressed then
        local btn = buttonAt(ax, ay)
        if btn and btn.id == pressed and btn.enabled then
            if btn.id == "leave" then
                ct.close()
            elseif btn.id == "rules" then
                rulesOpen = true
            else
                act(you, { type = btn.id })
            end
        end
        pressed = nil
        return
    end
    if drag then
        local d = drag
        local zone, i = pick(ax, ay)
        drag = nil
        if d.moved then
            local h, p = swapPair(d.zone, d.i, zone, i)
            if not (h and doSwap(h, p)) then
                -- back where it was
                if d.zone == "hand" then
                    placeZone(d.card, "hand", d.i, you, 0.2)
                else
                    placeZone(d.card, "pot", d.i, nil, 0.2)
                end
            end
        else
            if sel and sel.zone ~= d.zone then
                local h, p = swapPair(d.zone, d.i, sel.zone, sel.i)
                doSwap(h, p)
            elseif sel and sel.zone == d.zone and sel.i == d.i then
                sel = nil
            else
                sel = { zone = d.zone, i = d.i }
                play("tap", 0.4, 1.3)
            end
        end
    end
end

function ct.keypressed(key)
    if not ct.active then return end
    if key == "escape" then
        if rulesOpen then
            rulesOpen = false
        else
            ct.close()
        end
    end
end

---------------------------------------------------------------------------------------------------------------------
-- update
---------------------------------------------------------------------------------------------------------------------
function ct.update(dt)
    if closing then
        fade = math.max(0, fade - dt / 0.25)
        if fade <= 0 then closing = false end
        return
    end
    if not ct.active then return end
    fade = math.min(1, fade + dt / 0.3)
    clock = clock + dt
    local w, h = love.graphics.getDimensions()
    if math.floor(w / S) ~= VW or math.floor(h / S) ~= VH or S ~= math.max(1, math.min(math.floor(h / 240), math.floor(w / 400))) then
        resize()
        relayout()
    end
    -- the events, one after another. busy stops at 0 while nothing waits: counting on below it, every event an
    -- action brought after a pause ran in the same frame (a swap, "31!", the reveal and the lost lives at once)
    busy = math.max(0, busy - dt)
    while busy <= 0 and #queue > 0 do
        local e = table.remove(queue, 1)
        local f = show[e.type]
        busy = busy + (f and f(e) or 0)
    end
    driveBots(dt)
    for _, c in ipairs(cards) do updateCard(c, dt) end
    shuffleT = math.max(0, shuffleT - dt)
    shakeT = math.max(0, shakeT - dt)
    flashT = math.max(0, flashT - dt)
    for i = #bubbles, 1, -1 do
        local bb = bubbles[i]
        bb.t = bb.t + dt
        if bb.t > bb.d then table.remove(bubbles, i) end
    end
    for i = #pops, 1, -1 do
        pops[i].t = pops[i].t + dt
        if pops[i].t > 0.9 then table.remove(pops, i) end
    end
    if shown.note then
        shown.note.t = shown.note.t - dt
        if shown.note.t <= 0 then shown.note = nil end
    end
    -- what the mouse is over
    local ax, ay = toArt(mouseX, mouseY)
    buildButtons()
    hover = nil
    local zone, i = pick(ax, ay)
    if zone then hover = { zone = zone, i = i } end
    local swapOk = canDo("swap") ~= nil
    if mode == "game" and zones.hands[you] then
        for k = 1, 3 do
            local c = zones.hands[you][k]
            if c then
                local want = 0
                if swapOk and hover and hover.zone == "hand" and hover.i == k then want = 3 end
                if sel and sel.zone == "hand" and sel.i == k then want = 7 end
                c.want = want
            end
        end
        for k = 1, 3 do
            local c = zones.pot[k]
            if c then
                c.want = (sel and sel.zone == "pot" and sel.i == k) and 5 or 0
            end
        end
    end
    local clickable = buttonAt(ax, ay) and buttonAt(ax, ay).enabled
        or (swapOk and zone ~= nil)
        or (deckClick() and deckAt(ax, ay))
    if mode == "lobby" and not clickable then
        for slot = 1, 7 do
            local sx, sy, sw, sh = seatRect(slot)
            if inRect(ax, ay, sx, sy, sw, sh) then clickable = true end
        end
    end
    _G.game.cursor.color = { 1, 1, 1, clickable and 1 or 0.55 }
end

---------------------------------------------------------------------------------------------------------------------
-- drawing
---------------------------------------------------------------------------------------------------------------------
local function drawCard(c, outline, noShadow)
    local img = (c.face and c.id) and deck.image(c.id) or deck.back()
    local sx = flipScale(c)
    local x, y = math.floor(c.x + 0.5), math.floor(c.y + 0.5 - (c.lift or 0))
    local up = (c.lift or 0) + (c.air or 0) + (c.dragging and 4 or 0)
    -- its shadow on the table: further off the higher it is (in a pile only the bottom card's shows)
    if not noShadow then
        love.graphics.setColor(SHADOW)
        love.graphics.draw(img, x + 1 + math.floor(up * 0.5), y + 2 + math.floor(up * 0.8), c.r, sx, 1, CW / 2, CH / 2)
    end
    if outline then
        love.graphics.setColor(outline)
        for _, o in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do
            love.graphics.draw(img, x + o[1], y + o[2], c.r, sx, 1, CW / 2, CH / 2)
        end
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(img, x, y, c.r, sx, 1, CW / 2, CH / 2)
end

local function drawPlate(seat, slot, name, lives, maxLives, kind)
    local p = A[slot].plate
    local q = Q.plate.normal
    if kind == "turn" then q = Q.plate.turn elseif kind == "out" then q = Q.plate.out end
    love.graphics.setColor(1, 1, 1)
    nine(q, p.x, p.y, PW, PH)
    text(name, p.x + PW / 2, p.y + 2, 6, kind == "out" and { 0.6, 0.58, 0.55 } or CREAM, "center")
    if maxLives then
        local w = maxLives * 8 - 1
        local x0 = math.floor(p.x + PW / 2 - w / 2)
        for i = 1, maxLives do
            if i <= lives then
                love.graphics.draw(ui, Q.pebble[(i - 1) % 3 + 1], x0 + (i - 1) * 8, p.y + PH - 8)
            else
                love.graphics.draw(ui, Q.lost, x0 + (i - 1) * 8, p.y + PH - 8)
            end
        end
    end
    if seat and shown.dealer == seat and mode == "game" then
        love.graphics.draw(ui, Q.chip, p.x + PW - 5, p.y - 5)
    end
end

local function badge(str, x, y, color)
    local w = math.floor(textWidth(str, 6) + 8)
    love.graphics.setColor(1, 1, 1)
    nine(Q.plate.normal, x - w / 2, y, w, 11)
    text(str, x, y + 1.5, 6, color or CREAM, "center")
end

local function bubbleAt(str, x, y, big, below)
    local size = big and 9 or 6
    local w = math.floor(textWidth(str, size) + 10)
    local h = big and 15 or 11
    local bx, by = math.floor(x - w / 2), below and math.floor(y + 4) or math.floor(y - h - 3)
    bx = math.max(2, math.min(VW - w - 2, bx))
    love.graphics.setColor(1, 1, 1)
    nine(Q.bubble, bx, by, w, h)
    if below then
        love.graphics.draw(ui, Q.tail, math.floor(x) + 4, by + 1, math.pi, 1, 1, 0, 0)
    else
        love.graphics.draw(ui, Q.tail, math.floor(x) - 3, by + h - 1)
    end
    text(str, bx + w / 2, by + (h - size * 1.25) / 2, size, big and { 0.55, 0.1, 0.06 } or INK, "center")
end

local function score(ids)
    return cardgame.score(ids, state and state.rules)
end

local function yourIds(swapH, swapP)
    local h = zones.hands[you]
    local ids = {}
    for i = 1, 3 do
        local c = h and h[i]
        ids[i] = c and c.face and c.id or nil
    end
    if swapH then
        local p = zones.pot[swapP]
        ids[swapH] = p and p.id
    end
    for i = 1, 3 do
        if not ids[i] then return nil end
    end
    return ids
end

local function statusLine()
    if mode == "lobby" then
        return "Click a seat to add or remove a player. Click the deck to start."
    end
    if shown.winner then
        if shown.winner == you then
            return "You win! Click the deck to play again."
        end
        return players[shown.winner].name .. " wins. Click the deck to play again."
    end
    if shown.note then return shown.note.str end
    if not idle() then return nil end
    if state.phase == "deal" then
        if state.dealer == you then return "Your deal: click the deck." end
        return players[state.dealer].name .. " deals."
    end
    if state.phase == "play" then
        if state.turn == you then
            if state.closer then
                return players[state.closer].name .. (shown.closedBy == "swapAll" and " swapped all" or " passed") ..
                    ": your last turn."
            end
            return "Your turn: drag a card onto the pot to swap, or swap all or pass."
        end
        local s = players[state.turn].name .. "'s turn"
        if state.closer then s = s .. " (last turns)" end
        return s
    end
end

local RULES = {
    "31",
    "Collect the most points in one suit. Ace 11, king, queen, jack and 10 count 10, the rest what they show.",
    "Three of the same rank count 30.5.",
    "On your turn: swap one of your cards with one from the pot, swap all three, or pass.",
    "Pass when you're happy with your hand. After you pass or swap all three, everyone else gets one last turn;",
    "when it comes back to you, all hands are shown and the lowest score loses a life.",
    "Make 31 and you show it at once: the lowest score loses a life.",
    "Lose all your pebbles and you're out. The last one with pebbles left wins.",
}

-- (the drawing is split into parts: LuaJIT allows a function at most 60 upvalues)
local function drawTable()
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(planks, plankQuad, 0, 0)
    -- seats you can fill (lobby)
    if mode == "lobby" then
        for slot = 1, 7 do
            local sx, sy, sw, sh = seatRect(slot)
            if not seats[slot] then
                love.graphics.setColor(0.1, 0.05, 0.03, 0.35)
                love.graphics.rectangle("fill", sx, sy, sw, sh, 3, 3)
                love.graphics.setColor(CREAM[1], CREAM[2], CREAM[3], 0.35)
                love.graphics.rectangle("line", sx + 0.5, sy + 0.5, sw - 1, sh - 1, 3, 3)
                text("+", sx + sw / 2, sy + sh / 2 - 6, 9, { CREAM[1], CREAM[2], CREAM[3], 0.6 }, "center")
            end
        end
    end
end

-- the cards, further down first; returns the swap the mouse points at ({ h, p }), for your score's preview
local function drawCards()
    local order = {}
    for _, c in ipairs(cards) do order[#order + 1] = c end
    local dragged = drag and drag.moved and drag.card
    local function key(c)
        return (c == dragged and 3) or ((c.tw and c.tw.t > 0) and 2) or 1
    end
    table.sort(order, function(a, b)
        local ka, kb = key(a), key(b)
        if ka ~= kb then return ka < kb end
        if a.z ~= b.z then return a.z < b.z end
        return (a.order or 0) < (b.order or 0)
    end)
    local deckGlow = deckClick() and (0.55 + 0.45 * math.sin(clock * 5))
    local topDeck = zones.deck[#zones.deck]
    local mine = zones.hands[you]
    local inPile = {}
    for k, d in ipairs(zones.deck) do inPile[d] = k end
    for k, d in ipairs(zones.discard) do inPile[d] = k end
    local shuffling = {}
    if shuffleT > 0 then
        for k, d in ipairs(zones.deck) do
            shuffling[d] = math.floor(math.sin(shuffleT / 0.7 * math.pi) * ((k % 2 == 0) and -1 or 1) * 10 + 0.5)
        end
    end
    local preview
    for _, c in ipairs(order) do
        if c ~= dragged then
            local ox = (not c.tw and shuffling[c]) or 0
            c.x = c.x + ox
            c.dragging = c == dragged
            local outline
            if c == topDeck and deckGlow then
                outline = { GOLD[1], GOLD[2], GOLD[3], deckGlow }
            elseif sel and ((sel.zone == "hand" and mine and mine[sel.i] == c) or (sel.zone == "pot" and zones.pot[sel.i] == c)) then
                outline = GOLD
            elseif (sel or dragged) and hover and canDo("swap") then
                local from = sel or drag
                if hover.zone ~= from.zone then
                    local hc = hover.zone == "hand" and mine[hover.i] or zones.pot[hover.i]
                    if hc == c then
                        outline = { 1, 1, 1, 0.9 }
                        local h, p = swapPair(from.zone, from.i, hover.zone, hover.i)
                        preview = { h = h, p = p }
                    end
                end
            end
            local still = not (c.tw and c.tw.t > 0)
            drawCard(c, outline, still and (inPile[c] or 0) > 1)
            c.x = c.x - ox
        end
    end
    return preview, dragged
end

-- the lantern's light over the table, flickering a little
local function drawLight()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(shade, 0, 0)
    love.graphics.setBlendMode("add")
    love.graphics.setColor(1, 1, 1, 0.85 + 0.15 * love.math.noise(clock * 1.3))
    love.graphics.draw(glow, 0, 0)
    love.graphics.setBlendMode("alpha")
end

-- the players' plates, their scores, the pebbles flying off
local function drawPlayers(preview)
    local maxLives = state and state.rules.lives or 3
    if mode == "lobby" then
        for slot = 0, 7 do
            local s = seats[slot]
            if s then drawPlate(nil, slot, s.name, maxLives, maxLives, "normal") end
        end
        return
    end
    for seat, p in ipairs(players) do
        local kind = shown.out[seat] and "out" or (shown.turn == seat and idle() and state.phase == "play") and "turn" or "normal"
        drawPlate(seat, p.slot, p.name, shown.lives[seat] or 0, maxLives, kind)
        local plate = A[p.slot].plate
        if shown.closer == seat and not shown.scores then
            -- (your own score badge is over your plate: the tag goes above it)
            badge(shown.closedBy == "pass" and "passed" or "swapped all", plate.x + PW / 2, plate.y - (seat == you and 26 or 13), GOLD)
        end
        if shown.scores and shown.scores[seat] then
            local s = shown.scores[seat]
            local color = (shown.losers and shown.losers[seat]) and RED or (s >= 31 and GOLD or CREAM)
            local side = A[p.slot].side
            if side == "top" then
                badge(tostring(s), plate.x + PW / 2, plate.y + PH + 2, color)
            elseif side == "left" then
                badge(tostring(s), plate.x + PW + 14, plate.y + 4, color)  -- beside the plate, off the cards
            elseif side == "right" then
                badge(tostring(s), plate.x - 14, plate.y + 4, color)
            else
                badge(tostring(s), plate.x + PW / 2, plate.y - 13, color)
            end
        end
    end
    -- your score, and what a swap would make it
    local ids = yourIds()
    if ids and not shown.scores then
        local str = "Score " .. tostring(score(ids))
        if preview and preview.h then
            local after = yourIds(preview.h, preview.p)
            if after then str = str .. "  >  " .. tostring(score(after)) end
        end
        local plate = A[0].plate
        badge(str, plate.x + PW / 2, plate.y - 13, GOLD)
    end
    for _, pp in ipairs(pops) do
        local plate = A[players[pp.seat].slot].plate
        local w = maxLives * 8 - 1
        local x = math.floor(plate.x + PW / 2 - w / 2) + (pp.i - 1) * 8
        local k = pp.t / 0.9
        love.graphics.setColor(1, 1, 1, 1 - k)
        love.graphics.draw(ui, Q.pebble[1], x, plate.y + PH - 8 - math.floor(math.sin(k * math.pi) * 10 + k * 6))
    end
end

local function drawBubbles()
    for _, bb in ipairs(bubbles) do
        local p = players[bb.seat]
        if p then
            local plate = A[p.slot].plate
            if A[p.slot].side == "top" then
                bubbleAt(bb.str, plate.x + PW / 2, plate.y + PH, bb.big, true)
            else
                bubbleAt(bb.str, plate.x + PW / 2, plate.y - (bb.seat == you and 14 or 0), bb.big)
            end
        end
    end
end

local function drawButtons()
    local ax, ay = toArt(mouseX, mouseY)
    local hint
    for _, b in ipairs(buttons) do
        local over = inRect(ax, ay, b.x, b.y, b.w, b.h)
        local down = pressed == b.id and over
        local q = not b.enabled and Q.button.disabled or down and Q.button.pressed or over and Q.button.hover or Q.button.normal
        love.graphics.setColor(SHADOW)
        love.graphics.rectangle("fill", b.x + 1, b.y + 1, b.w, b.h)
        love.graphics.setColor(1, 1, 1)
        nine(q, b.x, b.y, b.w, b.h)
        text(b.label, b.x + b.w / 2, b.y + 2.5 + (down and 1 or 0), 6, b.enabled and CREAM or { 0.6, 0.56, 0.52 }, "center")
        if over and b.why then hint = b end
    end
    -- the hint beside the button under the mouse, after all of them (above it, it covered the button over it)
    if hint then
        local w = textWidth(hint.why, 6) + 8
        local x, y = hint.x + hint.w + 4, hint.y + (hint.h - 11) / 2
        nine(Q.plate.normal, x, y, w, 11)
        text(hint.why, x + w / 2, y + 1.5, 6, CREAM, "center")
    end
end

-- the line telling what is going on, the rules, the flash of a 31
local function drawOverlays()
    local line = statusLine()
    if line then
        local w = textWidth(line, 6) + 12
        love.graphics.setColor(1, 1, 1)
        nine(Q.plate.normal, math.floor(cx - w / 2), potY + CH / 2 + 5, math.floor(w), 11)
        text(line, cx, potY + CH / 2 + 6.5, 6, shown.winner and GOLD or CREAM, "center")
    end
    if rulesOpen then
        love.graphics.setColor(0, 0, 0, 0.55)
        love.graphics.rectangle("fill", 0, 0, VW, VH)
        local w = math.min(VW - 20, 330)
        local h = 16 + #RULES * 12
        local x, y = math.floor(cx - w / 2), math.floor(VH / 2 - h / 2)
        love.graphics.setColor(1, 1, 1)
        nine(Q.bubble, x, y, w, h)
        for i, l in ipairs(RULES) do
            text(l, x + 8, y + 6 + (i - 1) * 12, i == 1 and 8 or 6, i == 1 and { 0.55, 0.1, 0.06 } or INK)
        end
        text("Click to close", x + w - 6, y + h - 11, 5, { 0.4, 0.3, 0.25 }, "right")
    end
    if flashT > 0 then
        love.graphics.setColor(1, 0.95, 0.8, flashT / 0.35 * 0.5)
        love.graphics.rectangle("fill", 0, 0, VW, VH)
    end
end

-- the canvas onto the screen, then the text over it
local function blit()
    local w, h = love.graphics.getDimensions()
    love.graphics.setColor(0, 0, 0, fade)
    love.graphics.rectangle("fill", 0, 0, w, h)
    local sx, sy = 0, 0
    if shakeT > 0 then
        sx, sy = rng:random(-1, 1), rng:random(-1, 1)
    end
    love.graphics.setColor(1, 1, 1, fade)
    love.graphics.draw(canvas, OX + sx * S, OY + sy * S, 0, S, S)
    for _, t in ipairs(texts) do
        local f = fontFor(t.size)
        love.graphics.setFont(f)
        local c = t.color
        love.graphics.setColor(c[1], c[2], c[3], (c[4] or 1) * fade)
        local x = OX + (t.x + sx) * S
        local y = math.floor(OY + (t.y + sy) * S)
        local tw = f:getWidth(t.str)
        if t.align == "center" then x = x - tw / 2 elseif t.align == "right" then x = x - tw end
        love.graphics.print(t.str, math.floor(x), y)
    end
end

function ct.draw()
    if fade <= 0 then return end
    texts = {}
    love.graphics.push("all")
    love.graphics.setShader()
    love.graphics.setCanvas(canvas)
    love.graphics.clear(0, 0, 0, 1)
    drawTable()
    local preview, dragged = drawCards()
    drawLight()
    drawPlayers(preview)
    drawBubbles()
    drawButtons()
    drawOverlays()
    if dragged then
        dragged.dragging = true
        drawCard(dragged) -- the card in your hand, over everything
    end
    love.graphics.setCanvas()
    blit()
    love.graphics.pop()
end

-- for the debug overlay and tests
function ct.status()
    if not ct.active then return "Cards: closed" end
    if mode == "lobby" then return "Cards: lobby" end
    return string.format("Cards: %s, round %d, phase %s, turn %s, queue %d", cardgame.name, state.round, state.phase,
        tostring(state.turn), #queue)
end

-- for tests: where things are on the screen (screen px)
function ct.where(what, i)
    if what == "deck" then
        return OX + deckX * S, OY + potY * S
    elseif what == "hand" then
        local c = zones.hands[you] and zones.hands[you][i]
        return c and OX + c.x * S, c and OY + c.y * S
    elseif what == "pot" then
        local c = zones.pot[i]
        return c and OX + c.x * S, c and OY + c.y * S
    elseif what == "button" then
        for _, b in ipairs(buttons) do
            if b.id == i then return OX + (b.x + b.w / 2) * S, OY + (b.y + b.h / 2) * S end
        end
    elseif what == "seat" then
        local x, y, w, h = seatRect(i)
        return OX + (x + w / 2) * S, OY + (y + h / 2) * S
    end
end

function ct.debug()
    return { state = state, players = players, you = you, mode = mode, queue = queue, busy = busy, S = S, VW = VW, VH = VH, shown = shown }
end

return ct
