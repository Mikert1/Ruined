-- 31 (since 2026-12-21), also called eenendertigen, Schwimmen or Scat: an old folk game, free to use.
-- Every player holds 3 cards, 3 more lie open in the middle (the pot). On your turn you swap one of your cards with
-- one of the pot, swap all three, or pass. Your score is the most points you hold in one suit (ace 11, king, queen,
-- jack and 10 count 10, the rest what they show), or 30.5 for three of the same rank. Passing or swapping all three
-- closes the round: everyone else gets one more turn, and when it would be your turn again the hands are shown and
-- the lowest score loses a life. Make 31 and the hands are shown at once. Last one with lives left wins.
-- (The way the user remembers it, 2026-12-21. The first version had a knock to close the round, passes that did
-- nothing but replaced the pot when everyone passed, and a 31 costing everyone else a life.)
--
-- Only the rules: no drawing, no input, no love.* calls. The table (cardtable.lua) and the bots call
--   thirtyone.new(names, rules, random)  -> state
--   thirtyone.legal(state, seat)         -> the actions that seat may take now
--   thirtyone.apply(state, seat, action) -> events (what happened, in order), or nil and why not
--   thirtyone.view(state, seat)          -> what that seat may know (its own hand, the pot, the lives...)
--   thirtyone.filter(event, seat)        -> the event as that seat may see it (other hands' cards taken out)
-- An action and an event are plain tables of strings and numbers, so later a host can run the rules and send each
-- player only what they may see; a remote player's actions come in the same way as a click or a bot's choice.
local deck = require("src/gameplay/cards/deck")

local M = { id = "thirtyone", name = "31", minPlayers = 2, maxPlayers = 8, handSize = 3, potSize = 3 }

M.defaults = {
    deck = "short",           -- "short": 32 cards, 7 to ace (the classic deck); "full": all 52
    lives = 3,
    blitz = "lowest",         -- someone makes 31: "lowest" = the lowest loses a life, as always; "others" = everyone
                              -- else does
    threeOfAKind = 30.5,      -- three of the same rank (false: they only count by suit)
}

-- what is shown on the buttons (cardtable.lua makes a button for every action listed here that is legal)
M.buttons = {
    { type = "swapAll", label = "Swap all" },
    { type = "pass", label = "Pass" },
}

local VALUE = { a = 11, k = 10, q = 10, j = 10, ["10"] = 10 }
local function value(rank)
    return VALUE[rank] or tonumber(rank) or 0
end

-- a hand's score (ids), and the suit it counts in
function M.score(hand, rules)
    rules = rules or M.defaults
    local sums, best, bestSuit = {}, 0, nil
    for _, id in ipairs(hand) do
        local suit, rank = deck.parse(id)
        sums[suit] = (sums[suit] or 0) + value(rank)
        if sums[suit] > best then
            best, bestSuit = sums[suit], suit
        end
    end
    if rules.threeOfAKind and #hand == 3 then
        local _, r1 = deck.parse(hand[1])
        local _, r2 = deck.parse(hand[2])
        local _, r3 = deck.parse(hand[3])
        if r1 == r2 and r2 == r3 and rules.threeOfAKind > best then
            best, bestSuit = rules.threeOfAKind, nil
        end
    end
    return best, bestSuit
end

local function copy(t)
    local c = {}
    for k, v in pairs(t) do
        c[k] = type(v) == "table" and copy(v) or v
    end
    return c
end

local function aliveCount(state)
    local n = 0
    for _, p in ipairs(state.players) do
        if not p.out then n = n + 1 end
    end
    return n
end

-- the next seat clockwise that is still in the game
local function nextSeat(state, seat)
    local n = #state.players
    for i = 1, n do
        local s = (seat + i - 1) % n + 1
        if not state.players[s].out then
            return s
        end
    end
    return seat
end

-- names: one per seat, in clockwise order. random(n): a whole number from 1 to n.
function M.new(names, rules, random)
    local r = copy(M.defaults)
    for k, v in pairs(rules or {}) do
        r[k] = v
    end
    local state = {
        rules = r, random = random,
        players = {},
        phase = "deal", -- "deal" (the dealer has to deal), "play", "over"
        round = 0,
        deck = {}, pot = {}, hands = {},
        turnsTaken = 0,
        closer = nil, -- who closed the round by passing or swapping all (the others get one more turn)
    }
    for i, name in ipairs(names) do
        state.players[i] = { name = name, lives = r.lives, out = false }
        state.hands[i] = {}
    end
    state.dealer = random(#names)
    return state
end

function M.legal(state, seat)
    local out = {}
    if state.phase == "deal" and seat == state.dealer then
        out[1] = { type = "deal" }
    elseif state.phase == "play" and seat == state.turn then
        for h = 1, M.handSize do
            for p = 1, M.potSize do
                out[#out + 1] = { type = "swap", hand = h, pot = p }
            end
        end
        out[#out + 1] = { type = "swapAll" }
        out[#out + 1] = { type = "pass" }
    end
    return out
end

local function isLegal(state, seat, action)
    for _, a in ipairs(M.legal(state, seat)) do
        if a.type == action.type and a.hand == action.hand and a.pot == action.pot then
            return true
        end
    end
    return false
end

-- the end of a round: everyone shows their hand, the lowest score loses a life (after a 31 with blitz "others",
-- everyone without 31 does)
local function showdown(state, events, blitzSeat)
    local hands, scores = {}, {}
    local low = math.huge
    for seat, p in ipairs(state.players) do
        if not p.out then
            hands[seat] = copy(state.hands[seat])
            scores[seat] = M.score(state.hands[seat], state.rules)
            low = math.min(low, scores[seat])
        end
    end
    events[#events + 1] = { type = "reveal", hands = hands, scores = scores, blitz = blitzSeat }
    local losers = {}
    for seat, score in pairs(scores) do
        local lose
        if blitzSeat and state.rules.blitz == "others" then
            lose = score < 31
        else
            lose = score == low
        end
        if lose then losers[#losers + 1] = seat end
    end
    table.sort(losers)
    if #losers == aliveCount(state) then
        losers = {} -- everyone tied: nobody loses
    end
    local lives = {}
    for _, seat in ipairs(losers) do
        local p = state.players[seat]
        p.lives = p.lives - 1
        lives[seat] = p.lives
    end
    events[#events + 1] = { type = "lifeLost", seats = losers, lives = lives }
    for _, seat in ipairs(losers) do
        if state.players[seat].lives <= 0 then
            state.players[seat].out = true
            events[#events + 1] = { type = "out", seat = seat }
        end
    end
    state.closer, state.turn = nil, nil
    if aliveCount(state) <= 1 then
        state.phase = "over"
        for seat, p in ipairs(state.players) do
            if not p.out then state.winner = seat end
        end
        events[#events + 1] = { type = "gameOver", winner = state.winner }
    else
        state.phase = "deal"
        state.dealer = nextSeat(state, state.dealer)
        events[#events + 1] = { type = "dealer", seat = state.dealer }
    end
end

local function startTurn(state, events, seat)
    state.turn = seat
    events[#events + 1] = { type = "turn", seat = seat, closer = state.closer }
end

local function endTurn(state, events, seat)
    state.turnsTaken = state.turnsTaken + 1
    if M.score(state.hands[seat], state.rules) >= 31 then
        events[#events + 1] = { type = "blitz", seat = seat }
        return showdown(state, events, seat)
    end
    local nxt = nextSeat(state, seat)
    if state.closer and nxt == state.closer then
        return showdown(state, events)
    end
    startTurn(state, events, nxt)
end

local function deal(state, events)
    state.round = state.round + 1
    state.deck = deck.new(state.rules.deck == "full" and deck.RANKS or deck.SHORT)
    state.pot = {}
    for seat in ipairs(state.players) do
        state.hands[seat] = {}
    end
    events[#events + 1] = { type = "collect", count = #state.deck, round = state.round, dealer = state.dealer }
    deck.shuffle(state.deck, state.random)
    events[#events + 1] = { type = "shuffle" }
    -- one card at a time, starting left of the dealer; the pot last
    for slot = 1, M.handSize do
        local seat = state.dealer
        for _ = 1, aliveCount(state) do
            seat = nextSeat(state, seat)
            local id = table.remove(state.deck)
            state.hands[seat][slot] = id
            events[#events + 1] = { type = "deal", to = seat, slot = slot, card = id }
        end
    end
    for slot = 1, M.potSize do
        local id = table.remove(state.deck)
        state.pot[slot] = id
        events[#events + 1] = { type = "deal", to = "pot", slot = slot, card = id }
    end
    state.closer, state.turnsTaken = nil, 0
    state.phase = "play"
    -- dealt 31: shown at once
    local seat = state.dealer
    for _ = 1, aliveCount(state) do
        seat = nextSeat(state, seat)
        if M.score(state.hands[seat], state.rules) >= 31 then
            events[#events + 1] = { type = "blitz", seat = seat }
            return showdown(state, events, seat)
        end
    end
    startTurn(state, events, nextSeat(state, state.dealer))
end

-- passing or swapping all closes the round, if nobody has yet (but a 31 is shown at once all the same)
local function close(state, events, seat, by)
    if state.closer or M.score(state.hands[seat], state.rules) >= 31 then return false end
    state.closer = seat
    events[#events + 1] = { type = "close", seat = seat, by = by }
    return true
end

function M.apply(state, seat, action)
    if not isLegal(state, seat, action) then
        return nil, "not allowed now"
    end
    local events = {}
    local t = action.type
    if t == "deal" then
        deal(state, events)
    elseif t == "swap" then
        local hand = state.hands[seat]
        local give, take = hand[action.hand], state.pot[action.pot]
        hand[action.hand], state.pot[action.pot] = take, give
        events[#events + 1] = { type = "swap", seat = seat, hand = action.hand, pot = action.pot, give = give, take = take }
        endTurn(state, events, seat)
    elseif t == "swapAll" then
        local give, take = copy(state.hands[seat]), copy(state.pot)
        state.hands[seat], state.pot = copy(take), copy(give)
        events[#events + 1] = { type = "swapAll", seat = seat, give = give, take = take }
        close(state, events, seat, "swapAll")
        endTurn(state, events, seat)
    elseif t == "pass" then
        if not close(state, events, seat, "pass") then
            events[#events + 1] = { type = "pass", seat = seat } -- a pass on the last turn: nothing happens
        end
        endTurn(state, events, seat)
    end
    return events
end

-- what a seat may know
function M.view(state, seat)
    local players = {}
    for i, p in ipairs(state.players) do
        players[i] = { name = p.name, lives = p.lives, out = p.out }
    end
    return {
        seat = seat, phase = state.phase, rules = state.rules, players = players,
        dealer = state.dealer, turn = state.turn, closer = state.closer, round = state.round,
        turnsTaken = state.turnsTaken, alive = aliveCount(state),
        hand = copy(state.hands[seat] or {}), pot = copy(state.pot),
        deckCount = #state.deck, legal = M.legal(state, seat),
    }
end

-- an event as a seat may see it: other players' dealt cards stay face down
function M.filter(event, seat)
    if event.type == "deal" and event.to ~= "pot" and event.to ~= seat then
        local e = copy(event)
        e.card = nil
        return e
    end
    return event
end

---------------------------------------------------------------------------------------------------------------------
-- The bot: plays from what its seat may know (view). mind = { closeAt = the score it closes the round on (by passing,
-- or by swapping all when the pot is that good), mistakes = 0..1: how often it takes its second-best swap }
---------------------------------------------------------------------------------------------------------------------

-- a hand's worth for the bot: its score, plus a little for two cards of one suit (room to grow)
local function worth(hand, rules)
    local score = M.score(hand, rules)
    local counts, sums = {}, {}
    for _, id in ipairs(hand) do
        local suit, rank = deck.parse(id)
        counts[suit] = (counts[suit] or 0) + 1
        sums[suit] = (sums[suit] or 0) + value(rank)
    end
    local extra = 0
    for suit, n in pairs(counts) do
        if n == 2 then
            extra = math.max(extra, (sums[suit] + 7 - score) * 0.25) -- what a middling third card would bring
        end
    end
    return score + math.max(0, extra)
end

local function swapped(hand, pot, action)
    local h = copy(hand)
    if action.type == "swap" then
        h[action.hand] = pot[action.pot]
    elseif action.type == "swapAll" then
        h = copy(pot)
    end
    return h
end

function M.bot(view, mind, random)
    local legal, rules = view.legal, view.rules
    if #legal == 0 then return nil end
    if legal[1].type == "deal" then return legal[1] end
    local now = M.score(view.hand, rules)
    -- a 31 within reach: take it
    for _, a in ipairs(legal) do
        if a.type ~= "pass" and M.score(swapped(view.hand, view.pot, a), rules) >= 31 then
            return a
        end
    end
    -- someone closed: this is its last turn, only the score counts
    if view.closer then
        local best, bestScore = { type = "pass" }, now
        for _, a in ipairs(legal) do
            if a.type ~= "pass" then
                local sc = M.score(swapped(view.hand, view.pot, a), rules)
                if sc > bestScore then best, bestScore = a, sc end
            end
        end
        return best
    end
    local closeAt = mind.closeAt
    if view.players[view.seat].lives == 1 then closeAt = closeAt + 1 end -- careful on its last life
    closeAt = closeAt - math.floor(view.turnsTaken / (2 * view.alive)) -- a long round: it settles for less
    if now >= closeAt then
        return { type = "pass" }
    end
    local potScore = M.score(view.pot, rules)
    if potScore >= closeAt and potScore > now + 1 then
        return { type = "swapAll" } -- the pot is good enough to close on
    end
    local options = {}
    for _, a in ipairs(legal) do
        if a.type == "swap" then
            options[#options + 1] = { action = a, worth = worth(swapped(view.hand, view.pot, a), rules) }
        end
    end
    table.sort(options, function(a, b) return a.worth > b.worth end)
    local pick = options[1]
    if options[2] and random(100) <= (mind.mistakes or 0) * 100 then
        pick = options[2]
    end
    -- no swap helps and passing would end a round it isn't ready for: it swaps the card that costs it least, to keep
    -- the round going (a new pot comes round); unless every swap hurts a lot, then it closes and hopes
    if pick and pick.worth >= worth(view.hand, rules) - 2 then
        return pick.action
    end
    return { type = "pass" }
end

return M
