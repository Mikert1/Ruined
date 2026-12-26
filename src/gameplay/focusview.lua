-- What the world looks like in focus mode: the veil. Streaks of grey mist drift over your eyes and drain the
-- world to grey. They part round the player, pushed back with every heartbeat, and where they are thin the
-- colour comes through, in patches that drift along with the mist. Their inner edge glows in the cyan of the
-- ranger's focus glow, with small specks drifting in it. The player, enemies and particles are drawn without it
-- (main.lua), so they keep their colour.
-- When focus starts, the grey spreads out from the player behind a glowing ring; when it ends, the colour floods
-- back from him.
-- A scene can make it half work (focusview.partial, chase.lua: Kane's stone reaching for its power): the look spreads
-- from a point of its own only as far as it gets, less strongly, its edge wandering and its glowing front broken up.
-- Its mist moves with that point, not with the view, so it stays on what it spreads from while the camera moves or
-- shakes (round Kane: before 2026-12-26 it stayed put on the screen, and the user saw it slide off him), and it can
-- lean one way (its ring reaching further that way).
-- Stones show clear in the look (focusview.at says how much of it is on a point; rockthrow.drawSeen draws them).
--
-- Everything is worked out per map pixel, so it stays crisp pixel art. Once a frame, while focus is on, a small
-- canvas with one texel per map pixel in view gets the look (maskShader); the world is drawn with viewShader,
-- which only reads its own map pixel from it.
local focusview = {}

local START_TIME = 0.75 -- seconds for the grey to spread over the view when focus starts
local END_TIME = 1.1    -- and for the colour to come back when it ends

-- One texel per map pixel: r = how much colour comes through, g = cyan glow, b = mist, a = brightness
local maskShader = love.graphics.newShader([[
extern vec2 origin;   // the map pixel of texel (0, 0)
extern vec2 center;   // the middle of the player (map px)
extern vec4 view;     // xy: the middle of the view, zw: half its size (map px)
extern vec2 anchor;   // the point the mist moves with (map px): the view's middle in focus mode (it is over your eyes),
                      // the look's own point while it only half works (it stays with what it spreads from)
extern vec2 lean;     // while it only half works: its ring reaches this much further this way (map px); 0: round
extern number time;   // seconds since focus started
extern vec3 sweep;    // x: radius (map px); y: 1 = focus inside it (starting), -1 = outside it (ending), 0 = none; z: brightness of its front
extern number amount; // how strongly the look takes hold: 1, or less while it only half works (focusview.partial)
extern number ragged; // 0; 1 while it only half works: the ring's edge wanders and its glowing front breaks up
extern number near;   // 1: the mist thins round the middle (the player's own spot stays in colour); 0: thick right up to it

float sq(float x) { return x * x; }

float hash(vec2 p) {
    vec3 p3 = fract(vec3(p.xyx) * 0.1031);
    p3 += dot(p3, p3.yzx + 33.33);
    return fract((p3.x + p3.y) * p3.z);
}

// gradient noise, about -0.7 to 0.7
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = p - i;
    vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
    float a = 6.2831853 * hash(i);
    float b = 6.2831853 * hash(i + vec2(1.0, 0.0));
    float c = 6.2831853 * hash(i + vec2(0.0, 1.0));
    float d = 6.2831853 * hash(i + vec2(1.0, 1.0));
    float na = dot(vec2(cos(a), sin(a)), f);
    float nb = dot(vec2(cos(b), sin(b)), f - vec2(1.0, 0.0));
    float nc = dot(vec2(cos(c), sin(c)), f - vec2(0.0, 1.0));
    float nd = dot(vec2(cos(d), sin(d)), f - vec2(1.0, 1.0));
    return mix(mix(na, nb, u.x), mix(nc, nd, u.x), u.y);
}

// four octaves, about 0 to 1 around 0.5
float fbm(vec2 p) {
    float v = 0.0;
    float a = 0.5;
    for (int i = 0; i < 4; i++) {
        v += a * noise(p);
        p = mat2(1.6, 1.2, -1.2, 1.6) * p + vec2(5.2, 1.3);
        a *= 0.5;
    }
    return 0.5 + v;
}

// lub-dub, every 1.4 s
float heartbeat(float t) {
    float p = mod(t, 1.4);
    return exp(-sq((p - 0.07) / 0.05)) + 0.6 * exp(-sq((p - 0.32) / 0.06));
}

// the push of each heartbeat: up in a tenth of a second, then slowly back
float surge(float t) {
    float a = mod(t, 1.4);
    return (1.0 - exp(-a / 0.05)) * exp(-a / 0.55);
}

// specks drifting in the mist: at most one per 11x11 cell of a grid that flows along, each fading in and out
float specks(vec2 g) {
    vec2 cell = floor(g / 11.0);
    vec2 at = cell * 11.0 + floor(vec2(hash(cell), hash(cell + 17.3)) * 11.0);
    float here = step(abs(floor(g.x) - at.x) + abs(floor(g.y) - at.y), 0.5);
    float life = fract(0.4 * time + hash(cell + 5.1));
    return here * step(0.45, hash(cell + 9.7)) * sin(3.14159 * life);
}

vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
    vec2 p = origin + floor(sc) + 0.5;
    vec2 rel = p - center;
    float d = length(rel);
    vec2 dir = rel / max(d, 0.001);
    float edge = length((p - view.xy) / view.zw);  // 0 in the middle of the view, 1 at its sides

    // the mist moves with the view (it is over your eyes; or with the look's own point) and flows to the right, in
    // long streaks
    vec2 v = p - anchor;
    vec2 q = v * vec2(1.0 / 64.0, 1.0 / 26.0);
    vec2 flow = vec2(0.22, 0.0) * time;
    vec2 w = vec2(fbm(q * 0.7 + vec2(0.0, 0.1 * time)), fbm(q * 0.7 + vec2(5.2, -0.08 * time)));
    float smoke = fbm(q + 1.4 * (w - 0.5) - flow);
    float wisp = fbm(q * vec2(2.0, 2.6) + 2.0 * (w - 0.5) - flow * 2.2);
    // thin round the player, thick further out; every heartbeat pushes it back
    float far = mix(1.0, smoothstep(18.0, 100.0, d - 24.0 * surge(time)), near);
    float D = clamp((smoke - 0.5) * 4.0 + far * 1.6 - 0.45, 0.0, 1.0);
    float colour = 1.0 - D;
    float mist = D * (0.10 + 0.20 * smoothstep(0.40, 0.70, wisp));
    // its inner edge catches the cyan light, brighter on the heartbeat
    float lit = exp(-sq((D - 0.22) / 0.10)) * (1.0 - 0.5 * far);
    float glow = (0.26 + 0.2 * heartbeat(time)) * lit;
    float sp = specks(v - vec2(14.0, -3.0) * time) * smoothstep(0.15, 0.5, D);
    mist += 0.35 * sp * (1.0 - lit);
    glow = max(glow, 0.8 * sp * lit);
    float bright = 0.96 - 0.12 * smoothstep(0.6, 1.4, edge);

    // focus starting or ending: the look only inside (or outside) a ring round the player, which glows
    float fx = 1.0;
    float front = 0.0;
    if (sweep.y != 0.0) {
        vec2 wob = ragged * time * vec2(0.9, -0.7);
        float dd = d + (12.0 + 16.0 * ragged) * (fbm(dir * 1.6 + vec2(7.1, 2.9) + wob) - 0.5);
        float L = length(lean);
        if (L > 0.01) {
            dd -= L * pow(max(0.0, dot(dir, lean / L)), 1.5); // reaching further that way
        }
        float inside = step(dd, sweep.x);
        fx = sweep.y > 0.0 ? inside : 1.0 - inside;
        front = exp(-sq((dd - sweep.x) / 3.0)) * sweep.z;
        front *= mix(1.0, smoothstep(0.36, 0.64, fbm(dir * 3.2 + vec2(2.3, 1.1) + wob * 2.0)), ragged);
    }
    fx *= amount;
    return vec4(1.0 - fx * (1.0 - colour), fx * glow + front, fx * mist, 1.0 - fx * (1.0 - bright));
}
]])

-- the world is drawn with this one: grey where the mask says so, plus mist, brightness and glow
local viewShader = love.graphics.newShader([[
extern Image mask;
extern vec4 toMap;    // map px = screen px * xy + zw
extern vec4 maskBox;  // xy: the map pixel of the mask's texel (0, 0), zw: 1 / its size

const vec3 GLOW = vec3(0.43, 0.96, 1.0);  // the ranger's focus glow (110, 245, 255)
const vec3 MIST = vec3(0.78, 0.83, 0.86);
const vec3 DARK = vec3(0.07, 0.09, 0.12);  // what black turns into
const vec3 LIGHT = vec3(0.93, 0.95, 0.96); // and white

vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
    vec4 c = Texel(tex, tc) * color;
    vec2 p = floor(sc * toMap.xy + toMap.zw);
    vec4 m = Texel(mask, (p - maskBox.xy + 0.5) * maskBox.zw);
    float L = dot(c.rgb, vec3(0.299, 0.587, 0.114));
    L = mix(L, L * L * (3.0 - 2.0 * L), 0.35);
    vec3 rgb = mix(mix(DARK, LIGHT, L), c.rgb, m.r);
    rgb = mix(rgb, MIST, m.b) * m.a;
    rgb = 1.0 - (1.0 - rgb) * (1.0 - GLOW * m.g);
    return vec4(rgb, c.a);
}
]])

local maskCanvas
local time = 0          -- seconds since focus started
local wasOn = false
local sweepT, sweepIn   -- seconds into the sweep, and whether it is focus starting (true) or ending
local last              -- this frame's look, as begin() worked it out: {cx, cy, dir, radius, amount, time}, or nil

-- A scene's half-working focus (chase.lua), while focus mode is off: {x, y (map px: where it spreads from), reach (px:
-- how far it has got), strength (0-1), front (0-1: its ring's light), t (s: its own clock, for the mist and the
-- heartbeat), flood (true: it is breaking, the colour coming back inside reach), at (optional: a function giving x, y
-- when the frame is drawn, so it sits where something is drawn this frame: it may have moved since), lean (optional:
-- {x, y} px, its ring reaching that much further that way)}. nil: none
focusview.partial = nil

local function send(shader, name, ...)
    if shader:hasUniform(name) then
        shader:send(name, ...)
    end
end

function focusview.update(dt)
    if game.esc then
        return -- the pause menu: everything stands still
    end
    local on = player.focus == true
    if on ~= wasOn then
        wasOn = on
        sweepT, sweepIn = 0, on
        if on then
            time = 0
        end
    end
    if on or sweepT then
        time = time + dt
    end
    if sweepT then
        sweepT = sweepT + dt
        if sweepT >= (sweepIn and START_TIME or END_TIME) then
            sweepT = nil
        end
    end
end

function focusview.active()
    return wasOn or sweepT ~= nil or focusview.partial ~= nil
end

-- how far it is from a map point to the furthest corner of the view, and a little more (a ring that far is off it)
function focusview.farFrom(x, y)
    local cam = playerCamera.cam
    local w, h = love.graphics.getDimensions()
    local halfW, halfH = w / 2 / cam.scale, h / 2 / cam.scale
    local far = 0
    for _, cx in ipairs({ cam.x - halfW, cam.x + halfW }) do
        for _, cy in ipairs({ cam.y - halfH, cam.y + halfH }) do
            far = math.max(far, math.sqrt((cx - x) ^ 2 + (cy - y) ^ 2))
        end
    end
    return far + 16
end

-- How much of the look is on a map point this frame (0-1): stones show clear by this much (rockthrow.drawSeen).
-- Its ring's ragged edge isn't worked out here: within about 8 px of the ring it is half
function focusview.at(x, y)
    if not last then
        return 0
    end
    local k = last.amount
    if last.dir ~= 0 then
        local d = math.sqrt((x - last.cx) ^ 2 + (y - last.cy) ^ 2)
        local inside = math.max(0, math.min(1, (last.radius - d) / 16 + 0.5))
        k = k * (last.dir > 0 and inside or 1 - inside)
    end
    return k
end

-- its heartbeat (lub-dub every 1.4 s, the same as the mist's): 0 to about 1
function focusview.beat()
    local p = (last and last.time or 0) % 1.4
    return math.exp(-((p - 0.07) / 0.05) ^ 2) + 0.6 * math.exp(-((p - 0.32) / 0.06) ^ 2)
end

-- Call right after playerCamera.attach(): works out this frame's look and draws the world with it from here
-- on (or with no shader when focus is off).
function focusview.begin()
    if not focusview.active() then
        last = nil
        love.graphics.setShader()
        return
    end
    local cam = playerCamera.cam
    local s = cam.scale
    local w, h = love.graphics.getDimensions()
    local halfW, halfH = w / 2 / s, h / 2 / s
    local ox, oy = math.floor(cam.x - halfW) - 3, math.floor(cam.y - halfH) - 3
    local mw, mh = math.ceil(halfW * 2) + 7, math.ceil(halfH * 2) + 7
    if not maskCanvas or maskCanvas:getWidth() ~= mw or maskCanvas:getHeight() ~= mh then
        maskCanvas = love.graphics.newCanvas(mw, mh, { dpiscale = 1 })
        maskCanvas:setFilter("nearest", "nearest")
    end
    local px, py = player.x + 6, player.y - 12
    local sweep, amount, ragged, t, near = { 0, 0, 0 }, 1, 0, time, 1
    local P = focusview.partial
    if wasOn or sweepT then
        if sweepT then
            local far = focusview.farFrom(px, py)
            if sweepIn then
                local k = sweepT / START_TIME
                sweep = { far * (1 - (1 - k) ^ 3), 1, 1 - 0.5 * k }
            else
                local k = sweepT / END_TIME
                sweep = { far * k * k * (3 - 2 * k), -1, 1 - 0.5 * k }
            end
        end
    else
        -- a scene's, half working: from its own point, only as far as it has got
        px, py = P.x, P.y
        if P.at then
            px, py = P.at()
        end
        sweep = { math.max(0, P.reach), P.flood and -1 or 1, P.front or 0 }
        amount, ragged, t, near = math.max(0, math.min(1, P.strength)), P.ragged or 1, P.t or 0, P.near or 1
    end
    last = { cx = px, cy = py, dir = sweep[2], radius = sweep[1], amount = amount, time = t }
    send(maskShader, "origin", { ox, oy })
    send(maskShader, "center", { px, py })
    send(maskShader, "view", { cam.x, cam.y, halfW, halfH })
    if P and not (wasOn or sweepT) then -- (in whole pixels, so the mist doesn't shimmer as it goes)
        send(maskShader, "anchor", { math.floor(px + 0.5), math.floor(py + 0.5) })
        send(maskShader, "lean", P.lean or { 0, 0 })
    else
        send(maskShader, "anchor", { cam.x, cam.y })
        send(maskShader, "lean", { 0, 0 })
    end
    send(maskShader, "time", t)
    send(maskShader, "sweep", sweep)
    send(maskShader, "amount", amount)
    send(maskShader, "ragged", ragged)
    send(maskShader, "near", near)
    love.graphics.push("all")
    love.graphics.origin()
    love.graphics.setScissor()
    love.graphics.setBlendMode("replace", "premultiplied")
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setCanvas(maskCanvas)
    love.graphics.setShader(maskShader)
    love.graphics.rectangle("fill", 0, 0, mw, mh)
    love.graphics.pop()
    local k = 1 / (s * love.graphics.getDPIScale())
    send(viewShader, "mask", maskCanvas)
    send(viewShader, "toMap", { k, k, cam.x - halfW, cam.y - halfH })
    send(viewShader, "maskBox", { ox, oy, 1 / mw, 1 / mh })
    love.graphics.setShader(viewShader)
end

-- back to the focus look after drawing something in full colour (the player, enemies)
function focusview.resume()
    if focusview.active() then
        love.graphics.setShader(viewShader)
    end
end

return focusview
