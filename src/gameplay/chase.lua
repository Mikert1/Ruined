-- The chase, its opening (the sketch: .claude/tools/referance/Scene 3 The chase (sketch).md). The master meets Kane at
-- the gate of his place, gives him the stone and warns him never to put a stone in his body. A boulder comes at Kane
-- and the master pushes him out of its way. They take cover behind the east wall, the master tells him to keep the
-- stone safe, and the wall bursts on him: the figure walks through the hole. "RUN!" Kane runs out of the gate and round
-- the walls. The figure doesn't chase him: it walks its own way across the yard towards the west wall, at a pace set
-- by how fast he goes, and as he comes up beside the wall it tears a rock out of the yard's ground and hurls it into
-- the wall (the wall itself never glows: it should not look like something to keep away from); it bursts as he gets
-- there and the figure comes out at him: he is cooked, he thinks. Then the master comes running
-- across the yard, faster and faster, and dropkicks it into the gorge at full speed. Too slow, standing still or the
-- wrong way, and it tears a boulder out of the ground, stands on it and rides it at him faster than anything, through
-- any wall in its way: the end of him (the scene goes back to "RUN!"). They cross the rope bridge, and the master cuts
-- it behind them with his sword: "Go!". The figure comes up out of the river on a boulder held by its power, untouched,
-- rocks and pebbles coming up with it ("GO!" again if Kane stood watching). It lets them all drop back into the river,
-- rides the boulder up over the gorge's edge and drives it down into the road's edge by the master, who has run at it
-- with his sword and leapt: he is smashed away. Then it walks after Kane on the way he went, raising walls of rock
-- across his way as he goes west (a line lit with its power shows where; standing on it when they come up, he is
-- thrown down and it rides at him) and walking through them itself. If he makes for the summit's straight stairs, it
-- kneels and sends a crack lit with its power over the ground to the pine beside them, and a stone spike bursts up
-- into its trunk: the pine falls over them before he is there, so the way down is the old footpath west to the other
-- stairs. At the far stairs two walls close in over their head: through before they shut, or it rides at him. A catch
-- on the summit goes back to the summit road. Down the stairs, Kane walks east along the second ledge back to the
-- straight road while the figure, about to jump down after him from the rim, is challenged by the master (a stone at
-- its head) and fights him on the rim above Kane and then on the ground beside him: one-sided, and it ends with the
-- master swung off the ledge onto the level below. Then it turns to Kane: back on the road, he got away for now, and it
-- turns back to the master (it isn't done with him) and walks off along the ledge to the rim over him; anywhere else,
-- or too slow getting to the next stairs, it rides at him. A catch there goes back to the foot of the stairs. At the
-- head of the next stairs Kane's own stone reacts for the first time (BLUE): it wants his attention, then, as the figure
-- rides a boulder out over the cliff at the master lying below, it flies out of his pouch, tears up a rock and smashes
-- it into the boulder, knocking it off course, and flies back. The figure gets up angry, for the first time. (The next
-- part, where it goes all out, is not made yet.)
-- Dev keys (keyboard.lua): F1 plays it from the start, shift + F1 from "RUN!", alt + F1 from the bridge, alt + shift +
-- F1 from the footpath, ctrl + shift + F1 from the foot of the far stairs (the fight on the rim), ctrl + alt + F1 from
-- just above the next stairs (the stone reacts).
-- The master and the figure have their own sheets (standing and walking in 8 directions; the figure's eyes and its
-- kneeling too), anything else is those frames moved and tilted. Kane's poses here (lying, crouching) are his own frames, moved.
local chase = {}
chase.active = false

local objectsManager = require("src/gameplay/objects")
local rockthrow = require("src/gameplay/rockthrow")
local wallbreak = require("src/gameplay/wallbreak")
local cliffs = require("src/gameplay/cliffs")
local water = require("src/gameplay/water")

-- ------------------------------------------------------------------ the staging (map px; a person's x, y = his feet)
-- Kane comes along the road to the gate, the master waits for him in front of it: Kane on the left facing him, the
-- master on his right, between him and the boulder. The boulder comes down where Kane stood, in front of the
-- gateway's west half, so its east half stays open (the way out after "RUN!")
local KANE_ROAD, KANE_GATE, MASTER_GATE = { { 1760, 432 }, { 1846, 432 } }, { 1848, 410 }, { 1880, 402 }
-- the boulder that comes at him: on the grass south-east of the walls, so it flies along the road in front of the south
-- wall and lands where he stood (from the one outside the east wall it struck the south wall, which it flew too low to
-- clear)
local BOULDER = { 2190, 420 }
local THROW_AT, THROW_TIME = { 1850, 402 }, 0.65              -- where it lands (where he stood), its flight (s)
local KANE_DOWN, MASTER_DOWN = { 1820, 442 }, { 1833, 435 }   -- where the master's push puts them (on the road)
local KANE_COVER, MASTER_COVER = { 2036, 318 }, { 2036, 287 } -- behind the east wall, the master by the cells that burst
local FIGURE_START, FIGURE_WALL, FIGURE_IN = { 2168, 214 }, { 2074, 289 }, { 2042, 289 }
-- where the wall's stones throw him: past the stone sword, north of the boulder (he lies 33 px long, his head west)
local MASTER_HIT = { 1974, 255 }
local EAST_HOLE = { { 128, 17 }, { 128, 18 } }                -- wall cells (column, row, from 0)
-- Kane's way round: out of the gate, along the road, north beside the west wall to the turn to the bridge
local ROUTE = { { 2036, 318 }, { 1880, 342 }, { 1876, 362 }, { 1878, 400 }, { 1872, 432 }, { 1624, 432 }, { 1624, 290 } }
local KICK, KICK_DRAG = { -340, -90 }, 0.5                    -- px/s: the dropkick sends it over the road into the river

-- Over the bridge (the second part). Once the master, following Kane, is off the rope bridge (west of CUT_AT), he cuts
-- it at the west posts (MASTER_CUT): the deck swings down from the east posts and is gone (the bridge's picture is not
-- final, so this is kept simple). A collider (RIM_BLOCK) closes the rim where the deck was.
local CUT_AT, MASTER_CUT = 1200, { 1194, 194 }
local RIM_BLOCK = { 1197, 168, 8, 46 }
local BRIDGE = { x = 1192, y = 152, deck0 = 11, deck1 = 389, pivot = 40, shadowY = 176 } -- the tile and its picture's parts
-- The figure comes up out of the river (RISE, the river's bed) on a boulder held by its power, to the summit's height
-- (DEPTH: four cliff levels), and stands on it (its feet BOULDER_TOP px over the boulder's foot). It is the boulder it
-- threw through the west wall: that went on over the road and down into the river, and sank right there.
local RISE, DEPTH, BOULDER_TOP = { 1392, 320 }, 4 * 28, 21
-- From the cut until it has landed the boulder and stepped off, Kane is too frightened to run: he can only back away
-- slowly (FEAR of his pace), facing the gorge and the figure, so the player sees all of it.
local RISE_TIME, FEAR = 2.9, 0.2                             -- the rise (s), from RISE_FROM px under the water
local RISE_FROM = -100
local GO_AGAIN_X = 1090                                       -- Kane still east of this after it rose: "GO!" again
-- Then (CARRY, in s from its start) it lets the rocks that came up with it go: they drop back into the river. From
-- `wind` it winds up where it floats (rising `up` px and drawing back `back` px, leaning back, trembling), and at
-- `dive` it hurls itself and the boulder straight from there down into the ground at `at` (in `fall` s, faster and
-- faster, afterimages behind it), on the master: he stands guard there after the cut (MASTER_GUARD, his sword out
-- from `sword`), turns to run as it comes (`flee` s after it goes) but it comes down right behind him and he is thrown
-- on west ahead of it, the way it was going, tumbling, and skids to MASTER_PUSHED, on his back. With all that power it
-- doesn't stop there: it ploughs on west along the ground (`slide` s, `span` px) to BOULDER_LAND, digging a furrow from
-- the pit it struck and pushing the soil up ahead of it (crater.png: a picture for every px of its way), and the figure steps
-- off (FIGURE_STAND) and walks after Kane (touching it is a catch; see the walls on the footpath). Whenever he comes near
-- the summit's straight stairs (within SPIKE.near px of their head SPIKE.head, up and down counted 1/0.8 as far: at a
-- sprint that is about a second away; or onto the footpath's first stretch, east of SPIKE.cut and south of SPIKE.path:
-- a short cut over the grass) it goes for the pine beside them (its trunk's foot TREE_FOOT) at once: it kneels, its hands on the ground
-- (figure.kneel), and the ground shakes (SPIKE.rumble) while a crack lit with the power runs over the ground from it to
-- the pine (SPIKE.speed px/s); the ground there glows (SPIKE.glow s) and a stone spike bursts up out of it (SPIKE.rise
-- s, assets/textures/world/spike.png, built by .claude/tools/chase/spike_build.py), leaning west, its tip striking the
-- trunk: about 1.5 s. While the ground shakes he hardly dares to move (SPIKE.nerves of his pace, no sprint), so it
-- comes down before he is there. The pine falls over the stairs' head (TREE_FALL: its turn, tip to the south-west) and blocks
-- them at once (STAIRS_BLOCK and boxes along it), so the way down is the footpath west to the other stairs. The spike
-- stays standing, solid. It doesn't walk and raises no wall while it kneels.
local CARRY = { sword = 0.2, wind = 0.55, dive = 0.95, fall = 0.3, up = 34, back = 10, flee = 0.08, slide = 0.8,
    span = 64, at = { 1160, 233 } }
-- after the cut the master stands guard by the road's south edge, between Kane and the gorge, right where it comes
-- down (CARRY.at); it ploughs on 64 px west to BOULDER_LAND (crater.png: its furrow is that long) and steps off there
local MASTER_GUARD, BOULDER_LAND, FIGURE_STAND = { 1162, 229 }, { 1096, 233 }, { 1076, 229 }
local TREE_FOOT, TREE_FALL, TREE_LEN = { 1038, 379 }, -2.2, 116
local STAIRS_BLOCK = { 954, 394, 60, 48 }
-- at: the middle of its base (its tip is 13 px west of it, 31 px up: on the trunk), tip: where it strikes
local SPIKE = { at = { 1056, 377 }, tip = { 1043, 346 }, speed = 260, glow = 0.45, rise = 0.12, depth = 36,
    head = { 984, 392 }, near = 120, path = 280, cut = 900, rumble = 0.45, nerves = 0.35 }
-- It walks after Kane on the way he went at FOLLOW_SPEED (he walks 100 sideways). It has him if he dawdles (then back
-- to KANE_PATH on the summit road: the summit's checkpoint).
local FOLLOW_SPEED, FOLLOW_DANGER = 70, 90
local KANE_PATH, MASTER_PUSHED = { 984, 232 }, { 1030, 206 }
-- On the footpath it raises walls of rock across his way while it walks after him, one when he gets to each of WALL.at
-- (px along WALL.path, the way it expects him to go; however far off it he is, so over the grass north of it too, and
-- whether the pine fell or not). A line lit with its power shows where (WALL.tell s), then the
-- stones burst up out of the ground one after another (WALL.zip s apart, WALL.rise s each), from its closed end to its
-- open one. It goes where he will be by then at the pace he goes (at least WALL.ahead px on), across his way:
-- WALL.len px long, its open end WALL.near px past his line on his right or his left (WALL.gaps), so he has to go
-- round it. Standing on the line when a stone comes up (it is solid from halfway), he is thrown down (WALL.knock px)
-- and it rides at him (the slam). It walks through its own walls: the stones within WALL.part px of it sink back into
-- the ground. At the far stairs (WALL.gate: their head, where the cut is open between x 552 and 587) two walls close in
-- over it from both sides once he is within gate.near px, timed by how fast he comes, so he just gets through at the
-- pace he goes: through (south of gate.below), the end; shut with him outside, it rides at him.
-- (one table: the file is near Lua's limit of 200 locals)
local WALL = {
    path = { { 984, 200 }, { 984, 296 }, { 568, 296 }, { 568, 440 } },
    at = { 150, 270, 390 }, gaps = { 1, -1, 1 }, -- (the path's corner is at 512); 1 his right, -1 his left
    tell = 0.7, rise = 0.16, zip = 0.02,         -- s
    ahead = 40, near = 12, len = 64, step = 8, depth = 30, part = 18, knock = 26, -- px
    gate = { x = 568, y = 421, x0 = 536, x1 = 600, near = 110, below = 424 },
    list = {},
}
-- The rocks its power brings up out of the river with the boulder, so it comes up with more of an aura: a loose ring
-- round the boulder, each at its own height and bobbing on its own, pebbles among them and motes of light rising off
-- it. They come up out of the water a moment after the boulder (the river is x 1352-1430 there); before it rides the
-- boulder over, it lets them all go and they drop back into the river. list: {rocks_parts.png column (3, 4 medium
-- rocks a and b; 5-7 small stones a-c), dx, dy (on the ground, from the boulder's foot), dz (height, from its foot's),
-- delay (s)}. (one table: the file is near Lua's limit of 200 locals)
local MATES = {
    list = { { 3, -26, 8, 6, 0.10 }, { 4, 27, 3, -6, 0.25 }, { 5, -14, 9, 27, 0.40 },
        { 6, 19, -8, 32, 0.18 }, { 7, -30, 6, -14, 0.55 }, { 5, 30, -3, 15, 0.33 },
        { 7, 13, 9, 45, 0.62 } },
    rocks = {}, pebbles = {},
}

-- The race. Kane's way round is about 640 px: at KANE_PACE (a good run; he walks 100 px/s sideways, 80 up and down)
-- and REACT s to take in "RUN!", he gets to its end about 7.5 s after it, and he has BUDGET s more. Once he can't make
-- it any more even at a good pace from where he is (going back to his way first if he left it: what is more than
-- OFF_ROUTE px off it counts), it goes for him: the wrong way, or standing still, is the end of him. The screen's edges
-- darken when he is less than DANGER_SPAN s from that.
local KANE_PACE, REACT, BUDGET, OFF_ROUTE = 90, 0.4, 1.6, 40
local DANGER_SPAN = 1.4
-- The figure doesn't chase him (it doesn't care: it walks). It stands in the hole RACE.wait s, then walks its own way
-- across the yard towards the west wall (RACE.way: south of the stone sword, between the training posts, to where it
-- throws from), at the pace (RACE.pace px/s, from RACE.start, changing by RACE.accel px/s^2 at most) that gets it there
-- RACE.lead s before he gets to where the wall will burst (RACE.ideal px before the end of his way) at the pace he
-- goes now. There (within RACE.reach px of its way's end, and he is RACE.lead s away or it has arrived) the wall's time
-- is set: it bursts when he gets there at the pace he goes (RACE.min to RACE.max s on; it moves with him by RACE.flex s
-- per s at most, and never comes after he is too late). RACE.ready s before that a rock (boulder c) tears up out of
-- the ground beside it (RACE.rock px from its feet: on the wall's side, in RACE.up s) and hangs there, RACE.hover px up; then
-- it hurls it into the wall (RACE.speed px/s, striking the wall's face RACE.hitX px east of the hole's middle), which
-- bursts (once he is level with the hole, the rock goes as soon as it is up). The wall itself never glows: lit with
-- the power it looked like something to keep away from, and a player might turn back. He is there (RACE.cover: the
-- road beside the wall): the ambush. He isn't: it rides at him (the slam).
local RACE = {
    way = { { 2042, 289 }, { 2010, 306 }, { 1790, 313 }, { 1752, 302 } },
    wait = 0.7, pace = { 45, 100 }, start = 50, accel = 40, reach = 60,
    lead = 1.5, ideal = 10, min = 0.8, max = 2.6, flex = 0.4,
    cells = { { 104, 17 }, { 104, 18 } }, hole = { 1672, 288 },
    cover = { x0 = 1588, x1 = 1660, y0 = 228, y1 = 352 },
    rock = { -16, -3 }, ready = 0.9, up = 0.3, hover = 16, speed = 340, hitX = 20,
    lift = 20, fall = 22, hop = 7, out = 50,
}
-- Through the wall the rock goes on (RACE.onward) over the road and down the gorge into the river at RISE (going up at
-- RACE.lift px/s at first, more if it has to, to clear Kane); it sinks there. The burst throws Kane RACE.fall px off his
-- feet, away from the hole (a hop RACE.hop px high), onto his back; he lies there until the dropkick has sent it over
-- him. It marches at him at RACE.out px/s (a walk, not a run), from where it threw straight through the hole, and
-- doesn't stop on the way.
-- Going for him (the slam): a boulder tears up out of the ground under its feet (in SLAB.up s), it stands on it (its
-- feet SLAB.top px over the boulder's foot, which floats SLAB.hover px up), winds up (SLAB.windup s) and rides it at
-- him at up to SLAB.speed px/s (reached in SLAB.accel s), through any wall in its way (it bursts). Within SLAB.hit px it
-- hits him: he is flung SLAB.fling px, and that is the end of him. (one table: the file is near Lua's limit of locals)
local SLAB = { up = 0.3, windup = 0.35, top = 18, hover = 6, speed = 1000, accel = 0.07, hit = 14, fling = 34, flash = 0,
    trail = 10, fade = 0.12, beds = {}, sink = 3 }
local FIGURE_ACCEL = 400 -- px/s^2: how fast it picks up speed walking after him (on the summit)
local CATCH = 11         -- px: it has him
-- After the far stairs, the fight on the rim. Kane comes down the old stairs onto the second ledge and walks east under
-- the summit's rim, back to the straight road, and the figure goes to the rim above him (LEDGE.rim) to jump down after
-- him. It crouches at the edge, and the master, up again after the boulder, comes running along the rim (from
-- LEDGE.masterFrom to LEDGE.masterAt) and throws a stone at its head: "HEY!" "Your fight is with me!" The mountain
-- shakes with it, so Kane can't run (his walk at LEDGE.fear of its pace). It is one-sided, and it goes along with him:
-- on the rim the figure walks east at his pace (LEDGE.march: lead px from his x, at min to max px/s, never past fmax),
-- the master giving ground ahead of it (gap px, never past mmax), along LEDGE.rimLine. Two stones come up round it
-- (LEDGE.volley: dx, dy from its feet, rocks_parts.png column) and go at him one after another: he cuts the first in
-- two and bats the second back, which it stops in the air and lets drop. That is all up there (the user wanted the
-- smash early, to leave time for the ground): a crack runs to his feet, a spike of rock bursts up under him and throws
-- him off the rim,
-- down in front of Kane (LEDGE.ahead s on at his pace, beside his way on the side away from the rim), and it leaps
-- after him and comes down on him, driving him into the ground (pit.png). He climbs out, and they fight on the ground
-- (LEDGE.groundBox), the master given ground towards the ledge's south edge: his trick, vaulting the slab it raises
-- and landing a cut (its eyes go out a moment; nothing: its power throws him back); a rock it tears out of the ground
-- and drives into him, which he takes on his sword; a slab that takes his cut and is shoved into him. (Each comes only
-- if Kane still needs more than LEDGE.beats' second number of s to the next stairs, LEDGE.left; the first is how long
-- it takes. LEDGE.beats.rim: from the stone at its head until he is out of the pit.) After each, once he has come to a
-- stop, the stone in Kane's pouch feels it: a small, sad flicker of its focus (BLUE.sad). Its end waits for Kane: once
-- those are done, it comes when he is LEDGE.near px from the road, or at LEDGE.deadline (LEDGE.budget s after he would
-- have got there at LEDGE.pace from where he was when the stone hit), whichever is first. The master calls to Kane, and
-- a slab bursts up under him and swings him off the ledge (the stone's flicker reaching after him), down onto the level
-- below (LEDGE.fling: the x range he lands in, at y LEDGE.below), where he lies (to meet Kane again later in the
-- chase). It turns to Kane about LEDGE.after s after its end came. On the road (the normal path, LEDGE.road) he has
-- got away for now: it turns from him back to the master, who it isn't done with, and walks off along the ledge to the
-- rim over him (BLUE.goForMaster; until 2026-12-26 it walked after Kane and turned to the master only when he called it
-- in the next part: the user found that switch strange, it had just finished with him), and at the head of the next
-- stairs the stone reacts (BLUE). Anywhere else, or not at the stairs' head by BLUE.deadline, it rides at him (the
-- slam). Once it is down on the ledge, touching it is a catch. A catch goes back to the foot of the far stairs
-- (part.stageLedge).
local LEDGE = {
    road = { x0 = 952, x1 = 1016, y0 = 462, y1 = 780 }, endY = 758,
    rim = { 640, 428 }, masterFrom = { 952, 388 }, masterAt = { 752, 427 }, rimLine = { { 846, 427 }, { 858, 410 } },
    march = { lead = -10, min = 0, max = 75, fmax = 845, gap = 55, mmax = 900 },
    volley = { { -14, -5, 5 }, { 13, -7, 7 } },
    groundBox = { 600, 936, 500, 700 }, fling = { 720, 770 }, below = 812,
    fear = 0.6, pace = 58, near = 60, budget = 0.8, after = 2.7,
    -- (beats: how long each takes, with the hold for the stone's flicker after it, LEDGE.hold; and how long Kane must
    -- still need to the next stairs for it to come)
    walk = { 60, 48 }, beats = { rim = 4.7, vault = { 2.2, 3.8 }, rock = { 1.9, 3.3 }, shield = { 1.9, 3.5 } },
    ahead = 1.0, zoomOut = 0.875,
}
-- The stone reacts (the fourth part; the user, 2026-12-23: "the first time blue reacts". Blue is Kane's stone, the one
-- the master gave him: it has a will of its own, and like the figure it moves normal stone). At the head of the next
-- stairs (Kane south of BLUE.top on the road, or off the stairs, south of BLUE.at) the scene has him: he walks on down
-- by himself (BLUE.walkDown), so a player who stops to look can't stop him (the user, 2026-12-24: show before it
-- comes out that it tries, "but players might stop walking then"). One thing at a time, each shown before the next
-- comes (the user, 2026-12-24: "there is just too much happening ... maybe something the figure is distracted with? or
-- it doesnt have to be all at once with some delays?"; and no figure waiting for the stone, no slow motion):
-- 1. The stone wants his attention, and tries. It began in the fight on the rim: each time the master was hit, a beat
-- later its focus flickered out round his pouch, sad, leaning towards him (BLUE.sad; the user, 2026-12-25: the pulses
-- start there, "later than the heavy fights", so there is less going on here, and "every time master gets hit maybe
-- stone feels sad about him a small pulse of that focus mode"). Here he walks on down calmly, and as he stops at their
-- foot (BLUE.stopY) it flickers out once more, the biggest yet (BLUE.flicker; until round 14 its light shone through
-- the leather), with a shake in his pouch, and he looks down at it, "...?", a little dizzy. The figure is on its way to
-- the master all the while, in view: since the end of the fight on the rim it has been walking along the ledge to the
-- rim over him (BLUE.edge, BLUE.goForMaster).
-- 2. It pulls: its focus reaches out from him towards the master, who lies on the level below where the slab threw him
-- (LEDGE.down), and Kane is drawn a step after it.
-- 3. The master pushes himself up on his elbow: he sees it coming, and Kane looks up after it (until 2026-12-26 he
-- called to it here, "Hey...!", to draw it away from Kane, who it had followed down the road; the user found that
-- switch strange). It never notices the stone (the user, 2026-12-24: it doesn't care, as always, until it is angry).
-- 4. The stone comes out of the pouch to float over Kane's hand (BLUE.hand; the art of him holding his hand up is
-- coming), the camera close on him (BLUE.closeZoom), and its focus tries to take hold (the user, 2026-12-24: the ult's
-- effect, focus, "like it wants to work but it doesnt really work"): the look of focus mode spreads out from it but
-- only half works (focusview.partial: it flickers, drops out, its edge wanders), pushing further with each pull of the
-- stone and falling back, and Kane's own look flickers into focus with it. In it stones show clear
-- (rockthrow.drawSeen), so the eye finds them. From over his hand, at a distance like the figure, it works a rock lying
-- near him (BLUE.rock, rocks.png column BLUE.rockCol) the way the hero's power throws stone (the ult, rockthrow.lua),
-- only weaker: its light streams to the rock, a ring runs over the ground round it, it trembles and lights up (its
-- outline and its cracks), tears free and rises (BLUE.liftPx px; the ult lifts it 18) and is held there, ready, while
-- the camera draws back to the figure walking on to the rim (it gets there a moment after the rock is up: BLUE.lead).
-- 5. A boulder tears up out of the ground where its next step comes down (as when it rides at Kane), it steps onto it
-- and flies up (BLUE.rise px) and at him, faster and faster. It never stops and nothing slows down. As it charges the
-- rock gathers, turning white, and is blasted away with a small shockwave (BLUE.gather, BLUE.shot: s) into the
-- boulder's side where it is BLUE.hitAt of the way at him; the focus takes hold of everything for that moment, and
-- breaks: the colour floods back. The boulder is knocked just off its course: on past his head, it slams down into the
-- ground beside him (BLUE.miss px from his head; pit.png, mirrored) and the figure is thrown off; the rock bounces back
-- and drops, and the stone sinks back into his pouch, warm.
-- 6. The figure gets up and looks at him, and for the first time it is angry: its eyes narrow (figure.png's angry
-- frames), its power shows round it, the ground cracks round its feet, stones come up out of the grass round it and its
-- boulder shudders, the ground shakes, he steps back, and its power bursts out. Black: the next part (it goes all out)
-- is not made yet.
local BLUE = {
    at = 764, stopY = 779,
    -- the scene has him from here (on the road, above the stairs): he walks on down by himself, down the middle of the
    -- stairs (lane: x), the pace he came, easing to slowTo px/s over the last slowOver px (half that on the stairs, as
    -- when he walks), the camera closing in to walkZoom
    top = 694, lane = { 970, 998 }, slowTo = 45, slowOver = 36, walkZoom = 1.15,
    -- its focus flickering out round his pouch (BLUE.flicker): out to `to` px in rise s, at strength str, held hold s,
    -- falling back over fall s (and fading); look: Kane's own look flickers on with it; drift: as it falls it reaches
    -- this much further towards the master, its ring leaning that way (it stays on him: until 2026-12-26 it drifted off
    -- him, and the user saw it as not on him); volume: the shake in his pouch. The mist is thick right up to him (focusview's
    -- `near` 0: in real focus it thins round the player, and a bubble this small would be all clear, only its glowing
    -- front showing, like sparks), its front softer (front) and less broken (ragged) than the try's. As he stops at the
    -- stairs' foot, then the pull (until round 16 two more came first: as the scene took him, and on the stairs)
    flicks = {
        { to = 52, str = 0.9, rise = 0.1, hold = 0.16, fall = 0.5, volume = 0.9, look = 0.9 },
        { to = 34, str = 0.85, rise = 0.06, hold = 0.06, fall = 0.55, volume = 1, look = 0.5, drift = 60 },
    },
    flickFront = 0.55, flickRagged = 0.6, flickNear = 0,
    -- In the fight on the rim, each time the master is hit the stone feels it (BLUE.sadFor, from LEDGE.fight): once he
    -- has come to a stop (delay s; at its end, as he is thrown down, `last`), a small flicker of its focus round Kane's
    -- pouch that leans towards him as it falls back (drift px), slowly, like a sigh; a little bigger each time (to,
    -- grow px more a hit, up to max), with a soft shake in his pouch (the same pitch each time: rising pitches would be
    -- a tune; lower than at the stairs). None within gap s of the last; its end waits until the last one has been seen
    -- (settle s after it); none on the rim and in the smash (the user: "later than the heavy fights")
    sad = { delay = 0.1, gap = 0.9, settle = 0.5, to = 16, grow = 4, max = 24, str = 0.72, rise = 0.1, hold = 0.08,
        fall = 0.65,
        drift = 16, volume = 0.35, louder = 0.08, pitch = 0.8,
        last = { delay = 0.4, to = 28, str = 0.8, rise = 0.1, hold = 0.12, fall = 0.8, drift = 34, volume = 0.6 } },
    -- back on the road after the fight on the rim, he has budget s more than he needs at LEDGE.pace to get to the
    -- stairs' head (BLUE.top), or it rides at him (BLUE.deadline). After he stops at their foot, the stone's attention,
    -- its pull and the master seeing it come take about toStone s until the stone comes out (for the figure's pace)
    budget = 2.0, toStone = 2.3,
    -- the master: up on his elbow (elbow: his tilt; lying, -1.5), he sees it come (see s, Kane looking up after it);
    -- then the camera goes to Kane, close (closeZoom) while the stone comes out and takes hold of the rock
    elbow = -1.1, see = 0.75, closeZoom = 1.7,
    rock = { 930, 826 }, rockCol = 3,
    edge = { 836, 740 }, rise = 22, hitAt = 0.82, miss = 14,
    -- the figure's walk to the rim (from the end of the fight on the rim): at a pace (px/s, between these) that has it
    -- there about `lead` s after the stone came out (worked out as it walks, from how far Kane has to go at the pace he
    -- goes; again when the scene has him, and when the stone comes out), so the stone has the rock up and held about
    -- 0.8 s before it gets there (the camera draws back to it meanwhile); its boulder comes up `onto` px ahead of it. Its
    -- charge takes T[1] s or more: T[2] + its length / T[3]
    lead = 2.0, pace = { 28, 95 }, onto = 14, T = { 0.75, 0.5, 450 },
    -- the stone: out of his pouch (out s), its light takes hold of the rock (grip s), which tears free and rises (lift s,
    -- liftPx px) and is held there; it gathers (gather s) and is blasted away, shot s to the boulder. (What is left of
    -- out, grip and lift once the figure is on its way takes at most `quick` s each)
    out = 0.35, grip = 0.45, lift = 0.35, gather = 0.4, shot = 0.22, liftPx = 8, quick = 0.1,
    trailLife = 0.25,
    -- where the stone sits in his pouch, from his feet, by the way he faces (his belt, at his hip)
    hip = { down = { 3, -10 }, down_left = { 1, -10 }, left = { -1, -10 }, up_left = { -2, -10 }, up = { -3, -10 },
        up_right = { 2, -10 }, right = { 1, -10 }, down_right = { 3, -10 } },
    -- where it floats over his hand, held up in front of him, by the way he faces (a guess until the art comes)
    hand = { down = { -5, -22 }, down_left = { -9, -23 }, left = { -11, -24 }, up_left = { -8, -27 }, up = { 4, -28 },
        up_right = { 8, -27 }, right = { 11, -24 }, down_right = { 9, -23 } },
    -- the rock held by its power: a faint aura round it (2 px), its outline (1 px, true)
    AURA = { { 2, 0 }, { -2, 0 }, { 0, 2 }, { 0, -2 }, { 1, 1 }, { -1, 1 }, { 1, -1 }, { -1, -1 },
        { 1, 0, true }, { -1, 0, true }, { 0, 1, true }, { 0, -1, true } },
    -- ctrl + alt + F1: the master (if the fight on the rim didn't put him somewhere), the figure (where the fight left it,
    -- walking straight to the road), Kane (a few steps above BLUE.top)
    master = { 756, 815 }, from = { 883, 537 }, kane = { 984, 630 },
}
-- Round in time: the rock it threw bursts the west wall beside him and throws him onto his back (RACE.fall). It
-- marches out of the hole straight at him (RACE.out px/s, no stop) to STAND_OFF px from his feet: to his right and a
-- little behind him, so the kick sends it over him, not through him (kept level with the hole, which the master flies
-- through); it would rear up over him there. The master gets up in time to be there MASTER_DELAY s after it would
-- reach him (worked out from its walk and his run: before, so he catches it in its stride; the user saw it stand
-- still a moment before the kick) and runs at it, picking up speed (MASTER_ACCEL px/s^2, up to MASTER_TOP); once he is
-- REVEAL px from where he leaps, the camera pulls back to show him coming. He leaps LEAP px before his feet meet it and
-- flies through the hole at full speed (LEAP_TIME s, no slow motion), while it marches on.
local STAND_OFF = { 22, -10 }
local MASTER_DELAY, MASTER_TOP, MASTER_ACCEL, REVEAL = -0.2, 260, 320, 190
local LEAP_TIME = 0.3
local LEAP = MASTER_TOP * LEAP_TIME

local fx = rockthrow.fx
local GLOW = { 110 / 255, 245 / 255, 1 }

-- ------------------------------------------------------------------ helpers
local function lerp(a, b, t)
    return a + (b - a) * t
end

local function dist(ax, ay, bx, by)
    return math.sqrt((ax - bx) ^ 2 + (ay - by) ^ 2)
end

-- a path's segments, and its length
local function segments(path)
    local segs, total = {}, 0
    for i = 1, #path - 1 do
        local a, b = path[i], path[i + 1]
        local len = dist(a[1], a[2], b[1], b[2])
        segs[i] = { a = a, b = b, len = len, start = total }
        total = total + len
    end
    return segs, total
end

-- the point d px along a path
local function pointAt(segs, d)
    for _, s in ipairs(segs) do
        if d <= s.start + s.len then
            local t = math.max(0, (d - s.start) / s.len)
            return lerp(s.a[1], s.b[1], t), lerp(s.a[2], s.b[2], t)
        end
    end
    local last = segs[#segs].b
    return last[1], last[2]
end

-- how far along the path the point nearest to (x, y) is, looking only near segment `seg` (so a stretch of the road
-- beside the yard never counts while he is in the yard); and how far (x, y) is from it
local function project(segs, x, y, seg)
    local best, bestD, bestSeg
    for i = math.max(1, seg - 1), math.min(#segs, seg + 1) do
        local s = segs[i]
        local dx, dy = s.b[1] - s.a[1], s.b[2] - s.a[2]
        local t = math.max(0, math.min(1, ((x - s.a[1]) * dx + (y - s.a[2]) * dy) / (s.len * s.len)))
        local d = (s.a[1] + dx * t - x) ^ 2 + (s.a[2] + dy * t - y) ^ 2
        if not bestD or d < bestD then
            best, bestD, bestSeg = s.start + t * s.len, d, i
        end
    end
    return best, bestSeg, math.sqrt(bestD)
end

local routeSegs, routeLen = segments(ROUTE)
WALL.segs = segments(WALL.path)

-- ------------------------------------------------------------------ pictures
local silhouette, partsImage, boulderQuad

-- The master: his own sheet (since 2026-12-26; until then the sketch's drawing, only moved and tilted), laid out like
-- the player's: 32x40 frames, the soles on row 38 and his middle on column 16, a row per direction (DIR_ROW), column 1
-- standing, columns 2-7 the walk (his left foot comes down on 1, the right one on 4). Which way he faces and his steps
-- follow from how the scene moves him (MASTER.walker). The scene sets, when it matters:
--   master.face     what he looks at while he stands: "kane", a direction ("right"), or anything with x and y
--   master.watch    he keeps his eyes on that while he moves too (backing away from it, he walks backwards)
--   master.air      thrown, leaping or tumbling: no steps, he keeps facing the way he did
--   master.crouch   crouching, like Kane behind the wall (the body lower over his boots)
--   master.low      he is down and stays down: lifting his head he only raises his upper body, his legs lie still
local MASTER = { FRAME = 0.08, PACE = { 80, 98.7, 100, 98.7, 80, 98.7, 100, 98.7 }, TURN = math.rad(28),
    HIP = 27 }

-- The figure: its own sheet too (since 2026-12-26, a hooded cloak; until then a black silhouette with one picture for
-- every way), 32x40 frames like the master's, five blocks of 8 rows, one per state of its eyes (`eyes`: 1 lit, 2 dim,
-- 3 dark; figure.angry: 4 angry, 5 flaring); in column 8 of a block's first row it kneels, its hands on the ground.
-- The way it faces and its steps follow from how the scene moves it, like the master's (MASTER.walker), and the scene
-- sets the same switches (figure.face, figure.air), and:
--   figure.kneel    on its knees (always seen from the front)
--   figure.hold     it stands, whatever moves it (trembling), turned to figure.face
-- On its boulder (off the ground) it turns to figure.face as well (`rides`)
local FIGURE = { SHADOW = { 9, 10, 9, 6 } } -- (its shadow: per row under the hem, how far it reaches to each side)

local function loadImages()
    if MASTER.image then
        return
    end
    -- the boulder the figure rides out of the river: boulder c's stone alone (rocks_parts.png row 0: no shadow, tufts
    -- or pebbles), the one it threw through the west wall
    partsImage = love.graphics.newImage("assets/textures/world/rocks_parts.png")
    boulderQuad = love.graphics.newQuad(96, 0, 48, 48, partsImage:getDimensions())
    -- the spike it drives up into the pine: the spike, its glow mask, the ground it tears open (48x64 cells, the middle
    -- of its base at (24, 54))
    SPIKE.image = love.graphics.newImage("assets/textures/world/spike.png")
    SPIKE.quads = {}
    for i = 0, 2 do
        SPIKE.quads[i] = love.graphics.newQuad(i * 48, 0, 48, 64, SPIKE.image:getDimensions())
    end
    -- the boulder it rides at him (boulder b's stone alone), and what it leaves on the ground: the hollow it tore out of,
    -- and the tufts and pebbles that were round it (rocks_parts.png rows 0, 2, 1)
    SLAB.quad = love.graphics.newQuad(48, 0, 48, 48, partsImage:getDimensions())
    SLAB.bedQuads = { love.graphics.newQuad(48, 96, 48, 48, partsImage:getDimensions()),
        love.graphics.newQuad(48, 48, 48, 48, partsImage:getDimensions()) }
    -- the rock it throws into the west wall (boulder c's stone alone) and the hollow it leaves in the yard
    RACE.quad = love.graphics.newQuad(96, 0, 48, 48, partsImage:getDimensions())
    RACE.bedQuads = { love.graphics.newQuad(96, 96, 48, 48, partsImage:getDimensions()),
        love.graphics.newQuad(96, 48, 48, 48, partsImage:getDimensions()) }
    -- the crater it drives that boulder into on the summit and the furrow it ploughs from there, drawn at every px of
    -- its way (assets/textures/world/crater.png, built by .claude/tools/chase/crater_build.py: 168x72 cells, the
    -- boulder's foot at rest at (48, 48), where it struck 64 px east of that. Stage j, its foot j px east of where it
    -- rests (0: at rest, 64: it has just struck): the ground at column j % 13, cell row 2 * (j // 13), and under it the
    -- soil heaped in front of its foot, drawn over the boulder; then, at cell row 10, the glow mask of the pit's
    -- cracks). craterQuads: 0 the ground at rest, 1 its lip, 2 the glow; craterStages[j]: { ground, lip }
    SLAB.craterImage = love.graphics.newImage("assets/textures/world/crater.png")
    local cw, ch = SLAB.craterImage:getDimensions()
    SLAB.craterStages = {}
    for j = 0, CARRY.span do
        local x, y = (j % 13) * 168, math.floor(j / 13) * 144
        SLAB.craterStages[j] = { love.graphics.newQuad(x, y, 168, 72, cw, ch), love.graphics.newQuad(x, y + 72, 168, 72, cw, ch) }
    end
    SLAB.craterQuads = { [0] = SLAB.craterStages[0][1], SLAB.craterStages[0][2],
        love.graphics.newQuad(0, 720, 168, 72, cw, ch) }
    -- the pit it drives the master into on the second ledge (assets/textures/world/pit.png, built by
    -- .claude/tools/chase/pit_build.py: 96x72 cells, the pit's middle at (48, 40), placed at (48, 48); rows: the ground,
    -- the rim in front of him (drawn over him), the glow mask of its cracks)
    LEDGE.pitImage = love.graphics.newImage("assets/textures/world/pit.png")
    LEDGE.pitQuads = {}
    for row = 0, 2 do
        LEDGE.pitQuads[row] = love.graphics.newQuad(0, row * 72, 96, 72, LEDGE.pitImage:getDimensions())
    end
    -- the walls of rock it raises on the footpath: six stones (32x40 cells, the middle of the foot at (16, 32)), each
    -- with its glow mask and the ground torn open round its foot (assets/textures/world/rockwall.png, built by
    -- .claude/tools/chase/rockwall_build.py)
    WALL.image = love.graphics.newImage("assets/textures/world/rockwall.png")
    WALL.quads = {}
    for v = 0, WALL.image:getWidth() / 32 - 1 do
        WALL.quads[v + 1] = {}
        for row = 0, 2 do
            WALL.quads[v + 1][row] = love.graphics.newQuad(v * 32, row * 40, 32, 40, WALL.image:getDimensions())
        end
    end
    -- the rocks that come up with the boulder: the medium rocks and the small stones
    MATES.quads = {}
    for col = 3, 7 do
        MATES.quads[col] = love.graphics.newQuad(col * 48, 0, 48, 48, partsImage:getDimensions())
    end
    -- the rock Kane's stone uses: lying in the grass (rocks.png), and the hollow it leaves with the tufts round it
    -- (rocks_parts.png rows 2, 1)
    BLUE.rocksImage = love.graphics.newImage("assets/textures/world/rocks.png")
    BLUE.rockQuad = love.graphics.newQuad(BLUE.rockCol * 48, 0, 48, 48, BLUE.rocksImage:getDimensions())
    BLUE.bedQuads = { love.graphics.newQuad(BLUE.rockCol * 48, 96, 48, 48, partsImage:getDimensions()),
        love.graphics.newQuad(BLUE.rockCol * 48, 48, 48, 48, partsImage:getDimensions()) }
    BLUE.rockGlow = love.graphics.newQuad(BLUE.rockCol * 48, 144, 48, 48, partsImage:getDimensions())
    -- the master: MASTER.quads[row][frame], 0 standing, 1-6 the walk; parts[row]: of his standing frame the body over
    -- the boots and the boots (crouching), the upper body and what is under the hip (raising himself)
    MASTER.image = love.graphics.newImage("assets/textures/entities/master/master.png")
    MASTER.quads, MASTER.parts = {}, {}
    for row = 1, 8 do
        local function part(col, y0, h)
            return love.graphics.newQuad(col * 32, (row - 1) * 40 + y0, 32, h, MASTER.image:getDimensions())
        end
        MASTER.quads[row] = {}
        for col = 0, 6 do
            MASTER.quads[row][col] = part(col, 0, 40)
        end
        MASTER.parts[row] = { body = part(0, 0, 31), boots = part(0, 33, 7), upper = part(0, 0, MASTER.HIP + 1),
            legs = part(0, MASTER.HIP, 40 - MASTER.HIP) }
    end
    FIGURE.image = love.graphics.newImage("assets/textures/entities/figure/figure.png")
    FIGURE.quads, FIGURE.kneeling = {}, {}
    for state = 1, 5 do
        local top = (state - 1) * 320
        FIGURE.quads[state] = {}
        for row = 1, 8 do
            FIGURE.quads[state][row] = {}
            for col = 0, 6 do
                FIGURE.quads[state][row][col] = love.graphics.newQuad(col * 32, top + (row - 1) * 40, 32, 40,
                    FIGURE.image:getDimensions())
            end
        end
        FIGURE.kneeling[state] = love.graphics.newQuad(7 * 32, top, 32, 40, FIGURE.image:getDimensions())
    end
    silhouette = love.graphics.newShader([[
        vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
            return vec4(color.rgb, color.a * Texel(tex, tc).a);
        }
    ]])
end

-- ------------------------------------------------------------------ the people
-- a person: x, y the feet on the ground, z height, r tilt (round the feet), alpha, flash (s of white); wet: in the water
-- (waterY: the row of its surface there), so what of it is under the surface (z < 0) is seen through the water
-- (water.drawSunk). put(self, x, y) draws its picture with its feet at (x, y), turned round them (MASTER.put,
-- FIGURE.put); shade(x, y): a shadow of its own (else the player's)
local function person(image, put, shade)
    local a = { x = 0, y = 0, z = 0, r = 0, baseY = 0, image = image, put = put, alpha = 1, flash = 0 }
    -- tint: {r, g, b, a} to multiply its colours by (seen through the water)
    function a.body(self, tint)
        local x, y = math.floor(self.x + 0.5), math.floor(self.y + 0.5)
        local ta = self.alpha * (tint and tint[4] or 1)
        love.graphics.setColor(1, 1, 1, ta)
        if not self.noShadow and not self.wet then
            if shade then
                shade(x + (self.shadowX or 0), y, ta)
            else
                love.graphics.draw(player.shadow, x - 6 + (self.shadowX or 0), y - 1)
            end
        end
        local dy = math.floor(self.y - self.z + 0.5)
        if self.aura and self.aura > 0 and not tint then
            -- its power showing round it (the figure, angry): a cyan outline, flickering
            love.graphics.setShader(silhouette)
            local p = (0.55 + 0.3 * math.sin(love.timer.getTime() * 23)) * self.aura * ta
            love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], p)
            for _, o in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do
                self:put(x + o[1], dy + o[2])
            end
            love.graphics.setShader()
            require("src/gameplay/focusview").resume()
        end
        love.graphics.setColor(tint and tint[1] or 1, tint and tint[2] or 1, tint and tint[3] or 1, ta)
        self:put(x, dy)
        if self.flash > 0 then
            love.graphics.setShader(silhouette)
            love.graphics.setColor(1, 1, 1, math.min(1, self.flash / 0.08) * ta)
            self:put(x, dy)
            love.graphics.setShader()
            require("src/gameplay/focusview").resume()
        end
        if self.extra and not tint then
            self:extra(x, dy) -- e.g. the master's sword
        end
        love.graphics.setColor(1, 1, 1, 1)
    end
    function a.draw(self)
        if self.wet and self.z < 0 then
            water.drawSunk(function(tint) self:body(tint) end, self.x, self.waterY or math.floor(self.y + 0.5), 36, 72)
        else
            self:body()
        end
    end
    return a
end

local master, figure, stoneItem, boulder, pine
local eyes = 1 -- the figure's eyes: 1 lit, 2 dim, 3 dark (figure.angry: 4 or 5 instead)

MASTER.HAND = { -7, 6, 7, 6, 7, -6, -7, -6 } -- (per row) his sword hand, px beside his middle

-- the angle a person is drawn at: exactly a quarter when he lies (a few degrees off it, every row of pixels breaks)
function MASTER.square(r)
    local quarter = math.floor(r / (math.pi / 2) + 0.5) * math.pi / 2
    if math.abs(r - quarter) < 0.1 and math.abs(math.sin(quarter)) > 0.5 then
        return quarter
    end
    return r
end

-- the figure's picture, its feet at (x, y); its shadow (as wide as its cloak); its afterimage (its silhouette the way
-- it faces, riding or leaping)
function FIGURE.put(self, x, y)
    local state = self.angry or eyes
    love.graphics.draw(self.image, self.kneel and FIGURE.kneeling[state] or FIGURE.quads[state][self.row][self.frame],
        x, y, MASTER.square(self.r), 1, 1, 16, 38)
end

function FIGURE.shade(x, y, alpha)
    love.graphics.setColor(38 / 255, 37 / 255, 37 / 255, 85 / 255 * alpha)
    for i, w in ipairs(FIGURE.SHADOW) do
        love.graphics.rectangle("fill", x - w, y - 2 + i, w * 2 + 1, 1)
    end
end

function FIGURE.ghost(x, y, r)
    love.graphics.draw(FIGURE.image, FIGURE.quads[1][figure.row][0], x, y, r, 1, 1, 16, 38)
end

-- the master's picture, his feet at (x, y): his frame, turned round his feet, or in two parts: crouching, or raising
-- his upper body off the ground
function MASTER.put(self, x, y)
    local r = MASTER.square(self.r)
    local P = MASTER.parts[self.row]
    if self.low and r > -1.47 and r < -0.5 then
        -- his legs lie still; the upper body turns up round the lower side of his hip
        love.graphics.draw(self.image, P.legs, x, y, -math.pi / 2, 1, 1, 16, 38 - MASTER.HIP)
        local up = -math.pi / 2 + (r + 1.47) * 1.7
        love.graphics.draw(self.image, P.upper, x + MASTER.HIP - 38, y + 4, up, 1, 1, 12, MASTER.HIP)
    elseif self.crouch and self.frame == 0 and r == 0 then
        love.graphics.draw(self.image, P.boots, x, y, 0, 1, 1, 16, 5)
        love.graphics.draw(self.image, P.body, x, y + 4, 0, 1, 1, 16, 38)
    else
        love.graphics.draw(self.image, MASTER.quads[self.row][self.frame], x, y, r, 1, 1, 16, 38)
    end
end

-- The master's sword, for cutting the bridge (a stand-in: a few pixels in his hand, no frames of his own yet):
-- master.sword = {a = the blade's angle (0 east, turning clockwise), slash = s since the cut (its white arc); or, a
-- swing in the fight on the rim: arc0 where it started, arcA its arc's alpha}
local function drawSword(self, x, dy)
    local s = self.sword
    if not s then
        return
    end
    -- his hand: in front of him at his waist (MASTER.HAND, by the way he faces), turned with him
    local r = self.r
    local hand = (MASTER.HAND[self.row] or 5) * (s.behind and -1 or 1)
    local hx = x + hand * math.cos(r) + 14 * math.sin(r)
    local hy = dy + hand * math.sin(r) - 14 * math.cos(r)
    love.graphics.setShader()
    if s.arc0 and (s.arcA or 0) > 0 and math.abs(s.a - s.arc0) > 0.2 then
        -- a swing in the fight on the rim (LEDGE.swing): a white arc from where it started to the blade, fading
        love.graphics.setLineWidth(2)
        love.graphics.setColor(1, 1, 1, 0.85 * s.arcA)
        local pts = {}
        for i = 0, 10 do
            local t = s.arc0 + (s.a - s.arc0) * i / 10
            pts[#pts + 1] = hx + math.cos(t) * 17
            pts[#pts + 1] = hy + math.sin(t) * 17
        end
        love.graphics.line(pts)
        love.graphics.setLineWidth(1)
    elseif s.slash and s.slash < 0.2 then
        -- the cut: a white arc across both ropes, fading
        local a = 1 - s.slash / 0.2
        love.graphics.setLineWidth(2)
        love.graphics.setColor(1, 1, 1, 0.85 * a)
        local pts = {}
        for i = 0, 10 do
            local t = -1.35 + 2.4 * i / 10
            pts[#pts + 1] = hx + math.cos(t) * 19
            pts[#pts + 1] = hy + math.sin(t) * 19
        end
        love.graphics.line(pts)
        love.graphics.setLineWidth(1)
    end
    local ca, sa = math.cos(s.a), math.sin(s.a)
    if not s.arc0 and not s.slash and not s.behind and sa < 0 and ca * hand < 0 then
        ca = -ca -- held up: always leaning the way he faces, not across his face
    end
    love.graphics.setColor(0.32, 0.24, 0.16, 1) -- the grip
    for i = -3, -1 do
        love.graphics.rectangle("fill", math.floor(hx + ca * i + 0.5), math.floor(hy + sa * i + 0.5), 1, 1)
    end
    love.graphics.setColor(0.5, 0.48, 0.44, 1) -- the guard
    for i = -2, 2 do
        love.graphics.rectangle("fill", math.floor(hx - sa * i + 0.5), math.floor(hy + ca * i + 0.5), 1, 1)
    end
    love.graphics.setColor(0.86, 0.88, 0.9, 1) -- the blade
    for i = 1, 13 do
        love.graphics.rectangle("fill", math.floor(hx + ca * i + 0.5), math.floor(hy + sa * i + 0.5), 1, 1)
    end
    love.graphics.setColor(1, 1, 1, 1)
    require("src/gameplay/focusview").resume()
end

-- the boulder the figure rides (or a rock it throws: `quad`, its shadow's half width `rx`, and `air`: its shadow
-- also shows while it flies, smaller the higher it is): x, y its foot on the ground under it, z its height over that
-- ground, glow (its power), noShadow (none at all), wet (in the water, waterY the row of its surface there: what of it
-- is under the surface, z < 0, is seen through the water), ghosts (cyan afterimages of it, {x, y, z, r, age}, and of
-- the figure on it `top` px over its foot unless `alone`)
local function makeBoulder(quad, rx, air)
    local b = { x = 0, y = 0, z = 0, baseY = 0, hidden = true, alpha = 1, glow = 0, flash = 0 }
    local boulderQuad = quad or boulderQuad
    rx = rx or 15
    -- tint: {r, g, b, a} to multiply its colours by (seen through the water)
    function b.body(self, tint)
        local x, y = math.floor(self.x + 0.5), math.floor(self.y - self.z + 0.5)
        local ta = self.alpha * (tint and tint[4] or 1)
        if not self.noShadow and not self.wet and (self.z < 3 or air) then
            local k = 1 / (1 + math.max(0, self.z) / 50)
            love.graphics.setColor(38 / 255, 37 / 255, 37 / 255, 85 / 255 * self.alpha * (0.5 + 0.5 * k))
            love.graphics.ellipse("fill", math.floor(self.x + 0.5), math.floor(self.y + 0.5) - 1, rx * k, rx * k * 0.3)
        end
        if self.glow > 0 then
            -- held by the power: a cyan outline round it
            love.graphics.setShader(silhouette)
            local p = 0.55 + 0.25 * math.sin(love.timer.getTime() * 9)
            love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], self.glow * p * ta)
            for _, o in ipairs({ { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 } }) do
                love.graphics.draw(partsImage, boulderQuad, x + o[1], y + o[2], 0, 1, 1, 24, 44)
            end
            love.graphics.setShader()
            require("src/gameplay/focusview").resume()
        end
        love.graphics.setColor(tint and tint[1] or 1, tint and tint[2] or 1, tint and tint[3] or 1, ta)
        love.graphics.draw(partsImage, boulderQuad, x, y, 0, 1, 1, 24, 44)
        if not tint then -- in focus mode (also the stone's, half working) stone shows clear
            local k = require("src/gameplay/focusview").at(self.x, self.y) * ta
            if k > 0.01 then
                self.glowQuad = self.glowQuad or BLUE.glowOf(boulderQuad)
                rockthrow.drawSeen(partsImage, boulderQuad, x, y, k, self.glow <= 0 and self.glowQuad or nil, 24, 44,
                    self.glow <= 0)
            end
        end
        if self.lip and not tint then -- in its furrow: the soil heaped in front of its foot
            love.graphics.draw(SLAB.craterImage, self.lip.quad or SLAB.craterQuads[1], self.lip.x - 48, self.lip.y - 48)
        end
        love.graphics.setColor(1, 1, 1, 1)
    end
    function b.draw(self)
        if self.ghosts and #self.ghosts > 0 then
            love.graphics.setShader(silhouette)
            for _, g in ipairs(self.ghosts) do
                local a = 0.5 * (1 - g.age / SLAB.fade)
                if a > 0 then
                    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], a)
                    love.graphics.draw(partsImage, boulderQuad, g.x, g.y - g.z, 0, 1, 1, 24, 44)
                    if not self.alone then
                        FIGURE.ghost(g.x, g.y - g.z - (self.top or SLAB.top), g.r)
                    end
                end
            end
            love.graphics.setShader()
            require("src/gameplay/focusview").resume()
        end
        if self.wet and self.z < 0 then
            water.drawSunk(function(tint) self:body(tint) end, self.x, self.waterY or math.floor(self.y + 0.5), 30, 80)
        else
            self:body()
        end
    end
    return b
end

local function makeCast()
    loadImages()
    boulder = makeBoulder()
    pine = nil
    master = person(MASTER.image, MASTER.put)
    master.extra = drawSword
    figure = person(FIGURE.image, FIGURE.put, FIGURE.shade)
    figure.hidden, figure.rides = true, true
    for _, a in ipairs({ master, figure }) do
        a.row, a.frame, a.step, a.still, a.face = 1, 0, 0, 0, "kane"
    end
    master.lying, figure.lying = 8, 2 -- (the row they lie in: the master's face to be seen, the figure on its back)
    -- the stone the master gives him: a small dark stone with a point of the power's light in it (drawn as when it
    -- flies out of his pouch later, BLUE.drawStone)
    stoneItem = { x = 0, y = 0, z = 0, baseY = 0, hidden = true }
    function stoneItem.draw(self)
        BLUE.drawStone(self.x, self.y - self.z, 0.6)
    end
    -- the spike it drives up into the pine: up = how far it is out of the ground (0-1), glow = its power
    local spike = { x = SPIKE.at[1], y = SPIKE.at[2], baseY = SPIKE.at[2] + 6, hidden = true, up = 0, glow = 0 }
    function spike.draw(self)
        local x, y = self.x - 24, self.y - 54 + math.floor((1 - self.up) * SPIKE.depth + 0.5)
        local stencil = self.up < 1
        if stencil then -- coming up out of the ground: nothing of it below the ground's line in front of its base
            love.graphics.setShader()
            love.graphics.stencil(function()
                love.graphics.rectangle("fill", self.x - 30, self.y + 7 - 80, 60, 80)
            end, "replace", 1)
            love.graphics.setStencilTest("greater", 0)
        end
        if self.glow > 0 then
            -- the outline and only a little sheen: stone held by the power (fully lit, it read as ice)
            rockthrow.drawGlowing(SPIKE.image, SPIKE.quads[0], x, y, self.glow * 0.5)
            love.graphics.setShader()
            love.graphics.setBlendMode("add")
            love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], self.glow)
            love.graphics.draw(SPIKE.image, SPIKE.quads[1], x, y)
            love.graphics.setBlendMode("alpha")
            require("src/gameplay/focusview").resume()
        else
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(SPIKE.image, SPIKE.quads[0], x, y)
        end
        if stencil then
            love.graphics.setStencilTest()
        end
        love.graphics.setColor(1, 1, 1, 1)
    end
    SPIKE.actor, SPIKE.crack, SPIKE.started = spike, nil, false
    LEDGE.crack = nil
    objectsManager.actors = { master, figure, stoneItem, boulder, spike }
    BLUE.make()
    MATES.rocks, MATES.pebbles, MATES.floating = {}, {}, false
    WALL.list, WALL.closing, WALL.gate.shut = {}, nil, nil
    SLAB.beds, SLAB.flash = {}, 0
    RACE.flying, RACE.landed = nil, nil
    objectsManager.onGround = function()
        chase.drawBridge()
        wallbreak.drawGround()
        chase.drawWalls()
        chase.drawCrack()
    end
end

-- The crack it sends over the ground to the pine, and the ground it tears open there. SPIKE.crack: {cells (map
-- pixels in order along it, each {x, y, d: how far along}), shown (px of it out), glow (its light, 0-1), pool (the
-- ground glowing round the spike's place, 0-1), torn (the crater shows)}
-- a crack's pixels (c: {cells, shown, glow}): dark soil, and its light along both sides while the power is in it
function SPIKE.drawCells(c)
    for _, p in ipairs(c.cells) do
        if p.d <= c.shown then
            -- the crack: dark soil, and its light along both sides while the power is in it
            local near = math.max(0, 1 - (c.shown - p.d) / 24) -- the running tip is brightest
            love.graphics.setColor(0.17, 0.12, 0.08, 0.9)
            love.graphics.rectangle("fill", p.x, p.y, 1, 1)
            if c.glow > 0 then
                love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], c.glow * (0.35 + 0.5 * near))
                love.graphics.rectangle("fill", p.x - 1, p.y, 1, 1)
                love.graphics.rectangle("fill", p.x + 1, p.y, 1, 1)
                love.graphics.rectangle("fill", p.x, p.y + 1, 1, 1)
                love.graphics.setColor(0.85 + 0.15 * near, 1, 1, c.glow * (0.4 + 0.6 * near))
                love.graphics.rectangle("fill", p.x, p.y, 1, 1)
            end
        end
    end
end

function chase.drawCrack()
    if BLUE.cracks and #BLUE.cracks > 0 then -- the ground it cracks round itself, angry
        love.graphics.setShader()
        for _, c in ipairs(BLUE.cracks) do
            SPIKE.drawCells(c)
        end
        love.graphics.setColor(1, 1, 1, 1)
        require("src/gameplay/focusview").resume()
    end
    if LEDGE.crack then -- the one it sends to the master's feet on the rim
        love.graphics.setShader()
        SPIKE.drawCells(LEDGE.crack)
        love.graphics.setColor(1, 1, 1, 1)
        require("src/gameplay/focusview").resume()
    end
    local c = SPIKE.crack
    if not c then
        return
    end
    love.graphics.setShader()
    if c.torn then
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(SPIKE.image, SPIKE.quads[2], SPIKE.at[1] - 24, SPIKE.at[2] - 54)
    end
    SPIKE.drawCells(c)
    if c.pool > 0 then
        -- the ground lit round where it will come up, pulsing
        local pulse = 0.6 + 0.4 * math.sin(love.timer.getTime() * 30)
        local x, y = SPIKE.at[1] + 0.5, SPIKE.at[2] + 0.5
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.22 * c.pool * pulse)
        love.graphics.ellipse("fill", x, y, 6 + 8 * c.pool, (6 + 8 * c.pool) * 0.6)
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.35 * c.pool)
        love.graphics.ellipse("fill", x, y, 3 + 4 * c.pool, (3 + 4 * c.pool) * 0.6)
        love.graphics.setColor(1, 1, 1, 0.5 * c.pool * pulse)
        love.graphics.ellipse("fill", x, y, 1 + 2 * c.pool, 1 + 1 * c.pool)
    end
    love.graphics.setColor(1, 1, 1, 1)
    require("src/gameplay/focusview").resume()
end

-- the crack's cells from (x0, y0) to (x1, y1): a jagged line (it wanders a few px either side, in kinks), a pixel
-- every step, plus two or three short branches
local function crackCells(x0, y0, x1, y1)
    local cells, d = {}, 0
    local len = dist(x0, y0, x1, y1)
    local ux, uy = (x1 - x0) / len, (y1 - y0) / len
    local px, py = -uy, ux
    local pts, side = { { x0, y0 } }, 0
    local n = math.floor(len / 7)
    for i = 1, n - 1 do
        side = math.max(-4, math.min(4, side + fx.rand(-3, 3)))
        local t = i / n * len
        pts[#pts + 1] = { x0 + ux * t + px * side, y0 + uy * t + py * side }
    end
    pts[#pts + 1] = { x1, y1 }
    local last
    local function add(x, y, along)
        x, y = math.floor(x + 0.5), math.floor(y + 0.5)
        if not last or last[1] ~= x or last[2] ~= y then
            cells[#cells + 1] = { x = x, y = y, d = along }
            last = { x, y }
        end
    end
    for i = 1, #pts - 1 do
        local a, b = pts[i], pts[i + 1]
        local l = dist(a[1], a[2], b[1], b[2])
        for k = 0, math.ceil(l) do
            local t = k / math.max(1, math.ceil(l))
            add(lerp(a[1], b[1], t), lerp(a[2], b[2], t), d + l * t)
        end
        d = d + l
        -- a short branch now and then
        if i % 5 == 3 then
            local bx, by = b[1], b[2]
            local dir = (math.random() < 0.5) and -1 or 1
            for k = 1, math.random(3, 6) do
                last = nil
                add(bx + ux * k * 0.7 + px * dir * k * 0.8, by + uy * k * 0.7 + py * dir * k * 0.8, d + k)
            end
            last = nil
        end
    end
    table.sort(cells, function(p, q) return p.d < q.d end)
    return cells, d
end

-- Kane: the player. His feet's middle, and putting him somewhere (the scene moves him itself while it has him)
local function kane()
    return player.x + 6, player.y + 1
end

local function kaneAt(x, y)
    player.x, player.y = x - 6, y - 1
    if world:hasItem(player) then
        world:update(player, player.x, player.y)
    end
end

local function kaneAnim(kind, dir)
    player.pose = nil
    player.setDir(dir)
    local want, old = player.animations[kind .. "_" .. dir], player.anim
    if want ~= old then
        if want.isWalk and old and old.isWalk then
            player.carryStep(want, old) -- turning while walking (or out of the run): the same step
        elseif want.isWalk then
            want:gotoFrame(1)
        end
        player.anim = want
    end
    player.isMoving = kind == "walk"
end

local DIR_ROW = { down = 1, down_right = 2, right = 3, up_right = 4, up = 5, up_left = 6, left = 7, down_left = 8 }

-- the row of the sheet for a way on the screen: they run from down (90 degrees) towards right (0), 45 degrees each;
-- `row` (the one he has now) stays until the way is over MASTER.TURN off it, so he doesn't flicker between two
function MASTER.rowOf(dx, dy, row)
    local a = math.pi / 2 - math.atan2(dy, dx)
    if row and math.abs((a - (row - 1) * math.pi / 4 + math.pi) % (2 * math.pi) - math.pi) <= MASTER.TURN then
        return row
    end
    return math.floor(a / (math.pi / 4) + 0.5) % 8 + 1
end

-- the way from a person to what he looks at (face), nil if that is a direction, or he is right on top of it (he keeps
-- the way he faces); and turning to it
function MASTER.look(m)
    local lx, ly
    if m.face == "kane" then
        lx, ly = kane()
    elseif type(m.face) == "table" then
        lx, ly = m.face.x, m.face.y
    end
    if lx and (lx - m.x) ^ 2 + (ly - m.y) ^ 2 >= 9 then
        return lx - m.x, ly - m.y
    end
end

function MASTER.turn(m)
    local lx, ly = MASTER.look(m)
    if lx then
        m.row = MASTER.rowOf(lx, ly, m.row)
    elseif DIR_ROW[m.face] then
        m.row = DIR_ROW[m.face]
    end
end

-- Once a frame, after the scene has moved him (the master, and the figure): on his feet and moving he walks the way he
-- goes, his steps as fast as he goes (his walk's own frames bob him, so the scene's bob is left out: his feet stay on
-- his shadow); standing he turns to `face`. Lying he shows the row `lying`
function MASTER.walker(m, dt)
    local dx, dy = m.x - (m.px or m.x), m.y - (m.py or m.y)
    local d = math.sqrt(dx * dx + dy * dy)
    m.px, m.py = m.x, m.y
    m.shadowX = math.floor(math.sin(m.r) * 13 + 0.5) -- (lying: under his body, not under his feet)
    if m.kneel then
        m.frame, m.step, m.vx, m.row = 0, 0, nil, 1
        return
    end
    if m.air or math.cos(m.r) < 0.6 or m.z >= 3 then
        m.frame, m.step, m.vx = 0, 0, nil
        if m.air then
            return
        elseif math.cos(m.r) < 0.35 then
            m.row = m.lying
        elseif m.rides and math.cos(m.r) >= 0.6 then
            MASTER.turn(m)
        end
        return
    end
    if m.hold then
        d = 0
    end
    local lx, ly = MASTER.look(m)
    if dt > 0 and d < 30 and d / dt > 8 then -- (further in one frame: the scene put him somewhere)
        local k = m.vx and math.min(1, dt * 18) or 1
        m.vx, m.vy = (m.vx or 0) + (dx / dt - (m.vx or 0)) * k, (m.vy or 0) + (dy / dt - (m.vy or 0)) * k
        local back = false
        if m.watch and lx then
            m.row = MASTER.rowOf(lx, ly, m.row)
            back = lx * dx + ly * dy < 0
        else
            m.row = MASTER.rowOf(m.vx, m.vy, m.row)
        end
        if m.still > 0 then
            m.step = 0
        end
        m.still = 0
        local rate = math.max(0.4, math.min(1.75, d / dt / MASTER.PACE[m.row]))
        m.step = (m.step + dt * rate * (back and -1 or 1)) % (6 * MASTER.FRAME)
        m.frame = math.floor(m.step / MASTER.FRAME) % 6 + 1
        m.z = 0
    else
        m.still = m.still + dt
        if m.still > 0.05 then
            m.frame, m.vx = 0, nil
            MASTER.turn(m)
        end
    end
end

-- part of his standing frame for a direction: rows y0 .. y0 + h - 1
local function frameQuad(dir, y0, h)
    return love.graphics.newQuad(0, (DIR_ROW[dir] - 1) * 40 + y0, 32, h, player.spriteSheet:getDimensions())
end

-- lying on his side, his head to the west: his standing frame turned
local function lie()
    player.pose = { image = player.sheet, quad = frameQuad("left", 0, 40), r = -math.pi / 2, ox = 16, oy = 26, dx = 2, dy = 4,
        noShadow = false }
    player.isMoving = false
end

-- thrown off his feet: his standing frame facing the wall (`quad`) turning onto his back, e 0..1 (lying, his head to
-- the west), z off the ground
function RACE.fallPose(quad, e, z)
    player.pose = { image = player.sheet, quad = quad, r = -math.pi / 2 * e, ox = 16, oy = 30.5 - 4.5 * e,
        dx = 2 * e, dy = 4 * e - z }
    player.isMoving = false
end

-- crouching: his body 4 px lower over his boots, the knees bent under it
local function crouch(dir)
    player.pose = { image = player.sheet, ox = 16, parts = {
        { quad = frameQuad(dir, 33, 7), oy = 30.5 - 33 },
        { quad = frameQuad(dir, 0, 31), oy = 30.5, dy = 4 },
    } }
    player.isMoving = false
end

-- ------------------------------------------------------------------ the script's clock
-- The script runs as tasks (coroutines), each resumed once a frame. A retry starts the stage over from inside a task:
-- resetTasks() stops every task running now at its next step (the tasks spawned after it run on).
local tasks = {}
local generation = 0
local frameDt, frameReal, clock = 0, 0, 0

local function spawn(fn)
    tasks[#tasks + 1] = { co = coroutine.create(fn), gen = generation }
end

local function resetTasks()
    generation = generation + 1
end

local function wait(t)
    local s = 0
    while s < t do
        coroutine.yield()
        s = s + frameDt
    end
end

local function waitReal(t)
    local s = 0
    while s < t do
        coroutine.yield()
        s = s + frameReal
    end
end

local function waitUntil(f)
    while not f() do
        coroutine.yield()
    end
end

-- fn(p) every frame for t s of the scene's time, p from 0 to 1
local function during(t, fn)
    local s = 0
    while s < t do
        fn(s / t)
        coroutine.yield()
        s = s + frameDt
    end
    fn(1)
end

-- someone walks along points at a speed (px/s); Kane with his walk. The figure's walk stops once the race moves it.
local function walk(who, points, speed)
    for _, p in ipairs(points) do
        while true do
            if who ~= "kane" and who.inRace then
                return
            end
            local x, y
            if who == "kane" then
                x, y = kane()
            else
                x, y = who.x, who.y
            end
            local d = dist(x, y, p[1], p[2])
            if d < 0.5 then
                break
            end
            local step = math.min(d, speed * frameDt)
            local nx, ny = x + (p[1] - x) / d * step, y + (p[2] - y) / d * step
            if who == "kane" then
                kaneAnim("walk", player.dirFromVector(p[1] - x, p[2] - y))
                kaneAt(nx, ny)
                player.anim:update(frameDt)
            else
                who.x, who.y = nx, ny
                who.z = math.abs(math.sin(clock * 11)) * 0.9 -- a step's bob
            end
            coroutine.yield()
        end
    end
    if who == "kane" then
        kaneAnim("idle", player.dir)
    else
        who.z = 0
    end
end

-- ------------------------------------------------------------------ time, camera, lines, the screen
local slowTarget, slowRate, stopTimer = 1, 8, 0

local function slow(target, rate)
    slowTarget, slowRate = target, rate or 8
end

local function hitStop(t)
    stopTimer = math.max(stopTimer, t)
end

local function look(x, y, rate, zoom)
    playerCamera.focus = { x = x, y = y, rate = rate or 4 }
    if zoom then
        playerCamera.zoomMul = zoom
    end
end

local function cut(x, y) -- the camera there at once
    look(x, y)
    playerCamera.baseX, playerCamera.baseY = x, y
    playerCamera.cam:lookAt(x, y)
end

local line           -- what is being said: {who, text, t, cps, hold, big, stopAt, shown, done}
local fade = { a = 0, target = 0, speed = 2 }
local caption        -- a small line at the bottom of the screen
local danger, dangerShown = 0, 0
local phase          -- "opening", "run", "slam" (too late, down or shut out: it rides at him), "caught" (it touched
                     -- him), "west" (round in time: the wall bursts beside him, the master's dropkick), "bridge", "cut",
                     -- "rise", "carry", "pursuit", "downed" (a wall threw him down), "ledge" (the fight on the rim),
                     -- "finale" (its end), "flee" (he got away to the road: it walks after him), "end"
local race

local function say(who, text, opts)
    opts = opts or {}
    line = { who = who, text = text, t = 0, cps = opts.cps or 30, hold = opts.hold or 1.0, big = opts.big,
        stopAt = opts.stopAt, shown = 0 }
    return line
end

local function waitLine()
    local l = line
    waitUntil(function() return line ~= l or l.done end)
end

local function fadeTo(a, seconds)
    fade.target, fade.speed = a, 1 / math.max(0.01, seconds)
end

-- ------------------------------------------------------------------ setting the stage
-- Colliders the scene adds (the rim where the bridge was, the fallen pine, the boulder): like the map's own (a layer
-- and properties), so the figure walks round them; `passable` ones (the walls of rock it raises) only stop Kane. The
-- bump world outlives a reload, so they are taken out by hand.
local blockers = {}
local bridge -- the cut bridge: {phi (how far the deck has swung down), v, alpha, shadowA}

local function addBlock(x, y, w, h, passable)
    local item = { layer = { name = "chase" }, properties = {}, passable = passable }
    world:add(item, x, y, w, h)
    blockers[#blockers + 1] = item
    return item
end

local function clearBlocks()
    for _, item in ipairs(blockers) do
        if world:hasItem(item) then
            world:remove(item)
        end
    end
    blockers = {}
end

local function reloadMap()
    clearBlocks()
    bridge = nil
    -- loading the map again puts everything back: the walls, the master's prop, the boulder
    require("src/gameplay/worldmanager").teleport("reload")
    wallbreak.load()
    for _, e in ipairs(objectsManager.trees) do
        if e.name == "master" then
            -- he is played by the scene's master now
            for i, other in ipairs(objectsManager.trees) do
                if other == e then
                    table.remove(objectsManager.trees, i)
                    break
                end
            end
            break
        end
    end
    makeCast()
end

local function takeControl()
    player.scripted, player.noMove, player.fear = true, true, nil
    player.isMoving = false
end

local function giveControl()
    player.scripted, player.noMove, player.pose, player.fear = false, false, nil, nil
end

-- the wall cells tremble (their tiles jitter a pixel) for t s, dust trickling from the joints, glowing more and more
-- (with `untilFn`: until it says so; t is then how long it will likely be)
local function tremble(cells, t, untilFn)
    local entries, cx, cy = {}, 0, 0
    for _, e in ipairs(objectsManager.trees) do
        local j
        for _, c in ipairs(cells) do
            if e.layerName == "stonewall" and e.cellX == c[1] and math.abs(e.cellY - c[2]) <= 1 then
                j = j or { e = e, x = e.x }
                j.core = j.core or e.cellY == c[2] -- a cell that will burst (the others round it glow less)
            end
        end
        entries[#entries + 1] = j
    end
    for _, c in ipairs(cells) do
        cx, cy = cx + (c[1] * 16 + 8) / #cells, cy + (c[2] * 16 + 8) / #cells
    end
    fx.play("rip", cx, cy, 0.7, 0.75)
    fx.ring(cx, cy, 6, 30, 0.6, 0.45, GLOW, 0.8) -- the power takes hold of the wall: it lights up cyan
    local s = 0
    while (untilFn and not untilFn()) or (not untilFn and s < t) do
        -- the cells it breaks glow fully, the stones round them less; flickering at first, like a rock gripped
        local g = math.min(1, 0.35 + s / math.max(0.05, t) * 0.9)
        if s < 0.25 and math.floor(s * 24) % 2 == 1 then
            g = g * 0.55
        end
        for _, j in ipairs(entries) do
            j.e.x = j.x + (math.random() < 0.5 and -1 or (math.random() < 0.5 and 1 or 0))
            j.e.glow = j.core and g or g * 0.45
        end
        if math.random() < 0.25 then -- motes drawn into it
            local a = fx.rand(0, math.pi * 2)
            fx.bit(cx + math.cos(a) * 26, cy + math.sin(a) * 14, fx.rand(4, 14), -math.cos(a) * 40, -math.sin(a) * 22, 0,
                GLOW, 0.4, { gravity = 0 })
        end
        if math.random() < 0.3 then
            local c = cells[math.random(#cells)]
            fx.dust(c[1] * 16 + 4, c[2] * 16 + math.random(0, 15), -fx.rand(4, 10), fx.rand(-2, 2), fx.rand(0.4, 0.7))
        end
        coroutine.yield()
        s = s + frameDt
    end
    for _, j in ipairs(entries) do
        j.e.x = j.x
    end
end

-- ------------------------------------------------------------------ the race (after "RUN!")
local caught, ambush, slam, stageRun, stagePath
local retry -- the stage a catch goes back to: stageRun, or stagePath once it walks after him on the summit

-- what the figure walks round: the map's solid things (not the player, not the scene's people, not its own walls)
local function mapSolid(item)
    return type(item) == "table" and item.layer ~= nil and item.properties ~= nil and not item.passable
end

-- its feet's box at (x, y) is in something solid
local function blocked(x, y)
    local _, len = world:queryRect(x - 5, y - 2, 10, 3, mapSolid)
    return len > 0
end

-- nothing solid between two points, for something as wide as the figure
local function clear(x1, y1, x2, y2)
    local d = dist(x1, y1, x2, y2)
    if d < 1 then
        return true
    end
    local ox, oy = -(y2 - y1) / d * 4, (x2 - x1) / d * 4
    for k = -1, 1 do
        local _, len = world:querySegment(x1 + ox * k, y1 - 1 + oy * k, x2 + ox * k, y2 - 1 + oy * k, mapSolid)
        if len > 0 then
            return false
        end
    end
    return true
end

-- how far someone is from a point, up and down counting 1 / 0.8: everyone walks 0.8 as fast up and down (the view is
-- foreshortened), Kane too
local function gap(a, tx, ty)
    return math.sqrt((tx - a.x) ^ 2 + ((ty - a.y) / 0.8) ^ 2)
end

-- Someone moves towards (tx, ty) at v px/s (up and down 0.8 of that). With `solid` the map's solid things stop him and
-- he slides along them. Returns how far he still has to go.
local function moveTowards(a, tx, ty, v, dt, solid)
    local d = gap(a, tx, ty)
    if d < 0.01 then
        return 0
    end
    local step = math.min(d, v * dt)
    local nx, ny = a.x + (tx - a.x) / d * step, a.y + (ty - a.y) / d * step
    if solid and not blocked(a.x, a.y) and blocked(nx, ny) then
        -- along whichever way is free, with the whole step
        local sx = a.x + (tx > a.x and 1 or -1) * math.min(math.abs(tx - a.x), step)
        local sy = a.y + (ty > a.y and 1 or -1) * math.min(math.abs(ty - a.y), step * 0.8)
        if math.abs(tx - a.x) > 0.5 and not blocked(sx, a.y) then
            nx, ny = sx, a.y
        elseif math.abs(ty - a.y) > 0.5 and not blocked(a.x, sy) then
            nx, ny = a.x, sy
        else
            nx, ny = a.x, a.y
        end
    end
    a.x, a.y = nx, ny
    return d - step
end

-- the figure's speed: up to `top`, speeding up at FIGURE_ACCEL; it slows down as it gets where it goes, so it never
-- runs past it (and it stops when he stops)
local function figureSpeed(top, left, dt)
    local want = math.min(top, left * 6)
    race.fv = want > race.fv and math.min(want, race.fv + FIGURE_ACCEL * dt) or want
    figure.z = math.abs(math.sin(clock * (7 + race.fv / 14))) * math.min(1.5, race.fv / 60) -- its steps
    return race.fv
end

-- the way he went (the figure follows it where it can't see him)
local function recordTrail(kx, ky)
    local trail = race.trail
    local last = trail[#trail]
    if not last or dist(last[1], last[2], kx, ky) >= 2 then
        trail[#trail + 1] = { kx, ky }
    end
end

-- Where it goes to get him: straight at him when nothing solid is between them, else to the newest point of the way he
-- went that it can see (so the hut or the boulder never keep it from him)
local function chaseTarget(kx, ky, v)
    local trail = race.trail
    if clear(figure.x, figure.y, kx, ky) then
        race.ki = #trail
        return kx, ky
    end
    race.scan = race.scan - frameDt
    if race.scan <= 0 then
        race.scan = 0.1
        for j = #trail, math.max(race.ki + 1, #trail - 150), -1 do
            if clear(figure.x, figure.y, trail[j][1], trail[j][2]) then
                race.ki = j
                break
            end
        end
    end
    -- on along it past the points it reaches this step (so it never stops at one: it would crawl)
    race.ki = math.max(1, math.min(race.ki, #trail))
    local reach = (v or 0) * frameDt + 2
    while race.ki < #trail and dist(figure.x, figure.y, trail[race.ki][1], trail[race.ki][2]) < reach do
        race.ki = race.ki + 1
    end
    local p = trail[race.ki]
    return p[1], p[2]
end

local function startRace()
    phase = "run"
    local kx, ky = kane()
    race = { seg = 1, t = 0, trail = { { kx, ky } }, ki = 1, scan = 0, fv = 0, left = 0, mode = "in the hole", fp = 0,
        kpace = KANE_PACE }
    retry = stageRun -- also after the whole opening (F1), not only shift + F1
    giveControl()
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
end

-- the wall's time: it bursts at race.charge.at (when he will be there, eta s from now); RACE.ready s before, it starts
-- the throw (RACE.throw)
local function startCharge(eta, due)
    local c = { t0 = race.t }
    c.at = math.max(race.t + RACE.min, math.min(race.t + RACE.max, race.t + eta))
    c.at = math.max(race.t + RACE.min * 0.5, math.min(c.at, due))
    race.charge = c
end

local function updateRace(dt)
    local kx, ky = kane()
    local p, seg, off = project(routeSegs, kx, ky, race.seg)
    race.seg = seg
    race.t = race.t + dt
    recordTrail(kx, ky)
    -- his pace along his way (smoothed over about half a second)
    if race.lastP and dt > 0 then
        race.kpace = lerp(race.kpace, math.max(0, (p - race.lastP) / dt), math.min(1, dt * 1.6))
    end
    race.lastP = p
    -- how late he is: when he would get to the end at a good pace from here (back to his way first, if he left it),
    -- against when he has to be there
    local arriveK = race.t + (routeLen - p + math.max(0, off - OFF_ROUTE)) / KANE_PACE
    local due = REACT + routeLen / KANE_PACE + BUDGET
    race.left = due - arriveK
    danger = math.max(0, math.min(1, (arriveK - (due - DANGER_SPAN)) / DANGER_SPAN))
    local c = race.charge
    if not c and arriveK > due then
        slam() -- too slow, standing still, or the wrong way
        return
    end
    -- when he will be where the wall bursts, at the pace he goes now
    local eta = math.max(0, routeLen - RACE.ideal - p + math.max(0, off - OFF_ROUTE)) / math.max(55, race.kpace)
    -- the figure: a moment in the hole, then its own way to the west wall, walking, at the pace that gets it there
    -- RACE.lead s before him
    if race.t > RACE.wait then
        if not figure.inRace then
            figure.inRace = true -- (its walk in through the hole stops)
            local way = { { figure.x, figure.y } }
            for i = 2, #RACE.way do
                way[i] = RACE.way[i]
            end
            race.way, race.wayLen = segments(way)
            race.fv = RACE.start
        end
        local left = race.wayLen - race.fp
        if left > 0.5 and not (c and c.lifted) then -- (it stops to throw)
            local want = math.max(RACE.pace[1], math.min(RACE.pace[2], left / math.max(0.25, eta - RACE.lead)))
            race.fv = race.fv + math.max(-RACE.accel * dt, math.min(RACE.accel * dt, want - race.fv))
            race.fp = math.min(race.wayLen, race.fp + race.fv * dt)
            figure.x, figure.y = pointAt(race.way, race.fp)
            figure.z = math.abs(math.sin(clock * (4 + race.fv / 15))) * 0.9 -- its steps
            race.mode = string.format("walks %.0f px/s", race.fv)
        else
            figure.z = 0
            race.mode = "in the yard"
        end
        if not c and left < RACE.reach and (left < 1 or eta <= RACE.lead) then
            startCharge(eta, due)
            c = race.charge
        end
    end
    if dist(kx, ky, figure.x, figure.y) < CATCH then
        caught()
        return
    end
    local cv = RACE.cover
    local there = kx > cv.x0 and kx < cv.x1 and ky > cv.y0 and ky < cv.y1
    if not c and there then
        startCharge(0, due) -- he is there before it (at its pace it never is): the wall goes at once
        c = race.charge
    end
    if c then
        -- the burst moves with him: when he gets there at the pace he goes now (only a little at a time, and no more
        -- once the rock is thrown)
        if not c.thrown then
            local lo = c.t0 + RACE.min
            local hi = math.max(lo, math.min(c.t0 + RACE.max, due))
            local est = math.max(lo, math.min(hi, race.t + eta))
            c.at = c.at + math.max(-RACE.flex * dt, math.min(RACE.flex * dt, est - c.at))
        end
        if there and ky < RACE.hole[2] + 6 then
            c.rush = true -- he is level with the hole: the rock goes as soon as it is up
        end
        if not c.lifted and (c.rush or race.t >= c.at - RACE.ready) then
            c.lifted = true
            spawn(function() RACE.throw(c) end)
        end
        race.mode = string.format("%s, the wall bursts in %.1f s", race.mode, c.at - race.t)
    end
    -- the camera: on him, leaning a little towards it (and the rock it holds)
    local tx, ty = figure.x, figure.y
    local w = math.max(0, 1 - dist(kx, ky, tx, ty) / 360) * 0.3
    if c and c.lifted then
        tx, ty = (figure.x + RACE.hole[1]) / 2, figure.y - 12
        w = math.max(0, 1 - dist(kx, ky, tx, ty) / 420) * 0.4
    end
    look(kx + (tx - kx) * w, ky - 10 + (ty - ky) * w, 6, 1)
end

-- The throw: a rock tears up out of the yard's ground beside it and hangs there, held, its light gathering;
-- at the wall's time (c.at; as soon as it is up when he is level with the hole: c.rush) it hurls it into the wall and
-- the rock shatters on it. The wall bursts: on him, the ambush; not there, it rides at him (the slam).
function RACE.throw(c)
    local s = SLAB.make(RACE.quad, true)
    local x0, y0 = figure.x + RACE.rock[1], figure.y + RACE.rock[2]
    s.x, s.y, s.z, s.baseY, s.hidden, s.glow = x0, y0, -24, y0, false, 0.5
    figure.face = { x = RACE.hole[1], y = RACE.hole[2] } -- its eyes on the wall
    local bed = SLAB.addBed(x0, y0, { { partsImage, RACE.bedQuads[1], -24, -44 },
        { partsImage, RACE.bedQuads[2], -24, -44 } })
    figure.flash = 0.1
    fx.play("rip", x0, y0, 0.8, 0.8)
    fx.ring(x0, y0, 4, 26, 0.5, 0.35, GLOW, 0.8)
    for side = -1, 1, 2 do
        fx.dust(x0 + side * 10, y0, side * 20, fx.rand(-3, 3), 0.5)
    end
    for _ = 1, 8 do
        fx.bit(x0 + fx.rand(-10, 10), y0 + fx.rand(-3, 3), 1, fx.rand(-35, 35), fx.rand(-12, 12), fx.rand(40, 90),
            fx.pick(fx.SOIL), fx.rand(0.5, 0.8), { bounce = 0.3 })
    end
    local r0 = figure.r
    during(RACE.up, function(p)
        s.z = lerp(-24, RACE.hover, 1 - (1 - p) ^ 3)
        bed.a = math.min(1, p * 4)
        figure.r = lerp(r0, 0.08, p) -- leaning back a little, away from the wall
        if math.random() < 0.4 then -- soil falling off it
            fx.bit(s.x + fx.rand(-10, 10), s.y, math.max(0, s.z) + fx.rand(2, 12), fx.rand(-8, 8), fx.rand(-3, 3), 0,
                fx.pick(fx.SOIL), 0.5)
        end
    end)
    -- held: bobbing, its light gathering, trembling just before it goes
    local hx, hy = RACE.hole[1] + RACE.hitX, RACE.hole[2] + 2
    local fly = dist(x0, y0, hx, hy) / RACE.speed
    local heard = c.rush
    while not (c.rush or race.t >= c.at - fly) do
        local left = c.at - fly - race.t
        if not heard and left <= 0.33 then
            heard = true -- the power gathering, at its loudest as it goes
            fx.play("charge", x0, y0, 0.8, 1.1)
        end
        s.glow = math.min(1, s.glow + frameDt)
        s.z = RACE.hover + math.sin(clock * 3) * 1.2
        s.x = x0 + ((left < 0.3 and math.random() < 0.5) and (math.random() < 0.5 and -1 or 1) or 0)
        if math.random() < 0.3 then -- motes drawn into it
            local a = fx.rand(0, math.pi * 2)
            fx.bit(x0 + math.cos(a) * 22, y0 + math.sin(a) * 9, s.z + fx.rand(0, 16), -math.cos(a) * 45,
                -math.sin(a) * 18, 0, GLOW, 0.4, { gravity = 0 })
        end
        coroutine.yield()
    end
    c.thrown = true
    -- thrown: it leans into it, and the rock flies at the wall, cyan afterimages behind it
    s.x, s.glow = x0, 1
    figure.r, figure.flash = -0.14, 0.08
    fx.play("launch", x0, y0, 0.8, 1.15)
    fx.ring(x0, y0, 4, 30, 0.5, 0.25, GLOW, 0.8)
    local z0, d, travelled, lastGhost = s.z, dist(x0, y0, hx, hy), 0, 0
    while travelled < d do
        if frameDt > 0 then
            for i = #s.ghosts, 1, -1 do
                local g = s.ghosts[i]
                g.age = g.age + frameDt
                if g.age > SLAB.fade then
                    table.remove(s.ghosts, i)
                end
            end
            local step = math.min(d - travelled, RACE.speed * frameDt)
            local n = math.max(1, math.ceil(step / 4))
            for k = 1, n do
                travelled = travelled + step / n
                local p = travelled / d
                s.x, s.y, s.z = lerp(x0, hx, p), lerp(y0, hy, p), lerp(z0, 6, p)
                if travelled - lastGhost >= SLAB.trail then
                    lastGhost = travelled
                    table.insert(s.ghosts, { x = math.floor(s.x + 0.5), y = math.floor(s.y + 0.5),
                        z = math.floor(s.z + 0.5), r = 0, age = frameDt * (1 - k / n) })
                end
            end
            s.baseY = s.y
        end
        coroutine.yield()
    end
    -- it strikes the wall: the wall bursts, and it goes on through the hole
    fx.chips(hx, hy, 8, 14, -1, 0, 170)
    for _ = 1, 6 do
        fx.dust(hx + fx.rand(-4, 8), hy + fx.rand(-6, 6), fx.rand(-10, 30), fx.rand(-12, 12), fx.rand(0.4, 0.7), 1)
    end
    if phase ~= "run" then
        s.hidden = true
        return
    end
    local kx, ky = kane()
    local cv = RACE.cover
    RACE.flying, RACE.landed = s, nil
    local clear
    if kx > cv.x0 and kx < cv.x1 and ky > cv.y0 and ky < cv.y1 then
        ambush()
        clear = { { kx, ky, 33 }, { race.beat.fallTo.x, race.beat.fallTo.y, 18 } } -- standing, and lying
    else
        slam({ burst = RACE.cells })
    end
    RACE.onward(s, clear)
end

-- the cyan afterimages behind a flying rock fade
function RACE.ageGhosts(s)
    for i = #s.ghosts, 1, -1 do
        local g = s.ghosts[i]
        g.age = g.age + frameDt
        if g.age > SLAB.fade then
            table.remove(s.ghosts, i)
        end
    end
end

-- Through the wall it goes on: over the road (and over Kane, whom the burst threw down: its arc clears where he stood
-- and where he falls, `clear`, never through him) and down the gorge's ledges into the river, where it sinks at RISE:
-- the figure comes up on it there later. Its way in the ground's plane is a straight line to RISE as seen from the
-- summit (RISE's y less DEPTH: wallbreak.overEdge moves it down the map a level at a time as it drops), its height an
-- arc that ends on the water, DEPTH under the summit's ground: the lowest that clears him (higher, it seemed to slide
-- along the rope bridge on the screen).
function RACE.onward(s, clear)
    local x0, y0, z0 = s.x, s.y, s.z
    local x1, y1 = RISE[1], RISE[2] - DEPTH
    local len, g = dist(x0, y0, x1, y1), 420
    local function flight(vz) -- its time down to the river
        return (vz + math.sqrt(vz * vz + 2 * g * (z0 + DEPTH))) / g
    end
    local vz, T = RACE.lift, 0
    for _ = 1, 30 do
        T = flight(vz)
        local ok = true
        for k = 0, 48 do -- the rock (26 px tall) over him on the screen ({x, y, how tall he is})? higher, then
            local t = T * k / 48
            local x, y = lerp(x0, x1, t / T), lerp(y0, y1, t / T)
            local bottom = y - (z0 + vz * t - g * t * t / 2)
            for _, c in ipairs(clear or {}) do
                if math.abs(x - c[1]) < 24 and bottom > c[2] - c[3] and bottom - 26 < c[2] + 4 then
                    ok = false
                end
            end
        end
        if ok then
            break
        end
        vz = vz + 10
    end
    local a = { x = x0, y = y0, z = z0, level = cliffs.levelAt(x0, y0) }
    local L0 = a.level
    local t, lastGhost = 0, 0
    while t < T do
        if frameDt > 0 then
            RACE.ageGhosts(s)
            local t1 = math.min(T, t + frameDt)
            local n = math.max(1, math.ceil((t1 - t) * len / T / 4))
            for k = 1, n do
                local tt = t + (t1 - t) * k / n
                local px, py = a.x, a.y
                local drop = (L0 - a.level) * cliffs.HEIGHT
                a.x, a.y = lerp(x0, x1, tt / T), lerp(y0, y1, tt / T) + drop
                a.z = z0 + vz * tt - g * tt * tt / 2 + drop
                wallbreak.overEdge(a, px, py)
                if tt < 0.4 and len * tt / T - lastGhost >= SLAB.trail then
                    lastGhost = len * tt / T
                    table.insert(s.ghosts, { x = math.floor(a.x + 0.5), y = math.floor(a.y + 0.5),
                        z = math.floor(a.z + 0.5), r = 0, age = frameDt * (1 - k / n) })
                end
            end
            t = t1
            s.x, s.y, s.z, s.baseY = a.x, a.y, a.z, a.y
            s.glow = math.max(0.3, 1 - t * 0.8)
        end
        coroutine.yield()
    end
    -- into the river: a big splash, and it sinks, a faint light under the water where it went down
    RACE.flying, RACE.landed = nil, clock
    s.z = 0
    if not water.isWater(s.x, s.y) then
        s.glow = 0
        fx.play("land", s.x, s.y, 0.8, 0.8)
        return
    end
    fx.splash(s.x, s.y, 30, (x1 - x0) / T * 0.3, (y1 - y0) / T * 0.3, 1.3, 1, 0.65)
    fx.shake(0.3)
    fx.ring(s.x, s.y, 3, 20, 0.5, 0.5, GLOW, 0.5, 0.15)
    -- down it goes, slowing, seen through the water, its light going out
    s.wet, s.waterY = true, math.floor(s.y + 0.5)
    during(1.6, function(p)
        RACE.ageGhosts(s)
        s.z = -40 * (1 - (1 - p) ^ 2)
        s.alpha = 1 - math.max(0, (p - 0.75) / 0.25)
        s.glow = 0.3 * (1 - p)
    end)
    s.hidden = true
end

-- caught: it has him; the scene goes back to "RUN!"
caught = function()
    phase = "caught"
    takeControl()
    danger = 1
    spawn(function()
        slow(0.4, 10)
        local kx, ky = kane()
        local x0, y0 = figure.x, figure.y
        during(0.18, function(p)
            figure.x, figure.y = lerp(x0, kx + 5, p), lerp(y0, ky - 2, p)
        end)
        figure.flash = 0.1
        fx.shake(0.5)
        fx.play("soft", kx, ky, 1, 0.6)
        lie()
        waitReal(0.35)
        fadeTo(1, 0.6)
        waitReal(0.9)
        slow(1, 99)
        fadeTo(0, 0.5)
        retry() -- this task stops here (resetTasks)
    end)
end

-- ------------------------------------------------------------------ the slam: it rides a boulder at him
-- the boulder it rides: coming up out of the ground it shows only above the ground's line in front of its foot; riding,
-- cyan afterimages of it and the figure stay behind it a moment (ghosts: {x, y, z, r, age}). (Or, `quad` and `alone`:
-- a rock it throws, its afterimages without the figure)
function SLAB.make(quad, alone)
    quad = quad or SLAB.quad
    local s = makeBoulder(quad, 15, true)
    s.ghosts, s.alone = {}, alone
    local body = s.body
    function s.body(self, tint)
        if self.z < 0 and not self.wet then
            love.graphics.setShader()
            love.graphics.stencil(function()
                love.graphics.rectangle("fill", self.x - 30, self.y + 1 - 80, 60, 80)
            end, "replace", 1)
            love.graphics.setStencilTest("greater", 0)
            require("src/gameplay/focusview").resume()
            body(self, tint)
            love.graphics.setStencilTest()
        else
            body(self, tint)
        end
    end
    objectsManager.actors[#objectsManager.actors + 1] = s
    return s
end

-- what stays on the ground where a rock tore out of it or came down into it (drawn under everything standing): parts
-- {image, quad, ox, oy} from (x, y); a its alpha
function SLAB.addBed(x, y, parts)
    local bed = { x = x, y = y, a = 0, parts = parts }
    SLAB.beds[#SLAB.beds + 1] = bed
    return bed
end

-- the crater the boulder it rides makes, driven down into the summit, and the furrow it ploughs from there to (x, y),
-- where it rests (crater.png): the boulder sits SLAB.sink px down in its end, the soil heaped in front of its foot
-- drawn over it; glow: the power still in the pit's cracks. ploughing: it has just struck (SLAB.plough shows it on its
-- way)
function SLAB.crater(x, y, glow, ploughing)
    local bed = SLAB.addBed(x, y, { { SLAB.craterImage, SLAB.craterQuads[0], -48, -48 } })
    bed.a, bed.glow, bed.glowQuad = 1, glow or 0, SLAB.craterQuads[2]
    if ploughing then
        SLAB.plough(bed, CARRY.span)
    else
        boulder.y, boulder.baseY, boulder.noShadow, boulder.lip = y + SLAB.sink, y, true, { x = x, y = y }
    end
    return bed
end

-- the crater with the boulder's foot j px east of where it will rest: the furrow dug that far, the soil it pushes
-- heaped in front of it (and drawn over it)
function SLAB.plough(bed, j)
    local q = SLAB.craterStages[j]
    bed.parts[1][2] = q[1]
    boulder.lip = { x = bed.x, y = bed.y, quad = q[2] }
end

-- a prop of the map (`name`, its foot within 24 px of (x, y)) smashed: off the map with its colliders, splinters
-- flying (quiet: no splinters, for a retry). (The sign by the summit road stands where the boulder comes down.)
function SLAB.smash(name, x, y, quiet)
    for i, e in ipairs(objectsManager.trees) do
        if e.name == name and dist(e.x + 24, e.y + 44, x, y) < 24 then
            table.remove(objectsManager.trees, i)
            local list = _G.currentWorld.bump_collidables or {}
            for k = #list, 1, -1 do
                local item = list[k]
                if item.layer == e.layer and item.x >= e.x and item.y >= e.y and item.x + item.width <= e.x + 48
                    and item.y + item.height <= e.y + 48 then
                    if world:hasItem(item) then
                        world:remove(item)
                    end
                    table.remove(list, k)
                end
            end
            if not quiet then
                local wood = { { 0.62, 0.50, 0.33 }, { 0.48, 0.38, 0.25 }, { 0.36, 0.27, 0.17 } }
                for _ = 1, 10 do
                    fx.bit(e.x + 24 + fx.rand(-6, 6), e.y + 44, fx.rand(4, 20), fx.rand(-110, 20), fx.rand(-40, 40),
                        fx.rand(60, 140), fx.pick(wood), 0.9, { bounce = 0.3 })
                end
                fx.play("plank", e.x + 24, e.y + 44, 0.7, 0.8)
            end
            return true
        end
    end
end

-- It goes for him: a boulder tears up out of the ground under its feet, it stands on it, winds up and rides it at him
-- faster than anything, bursting any wall between them, and hits him: the end of him (back to the stage's start).
-- opts.burst: wall cells that burst first (the charged wall, when he wasn't there)
function SLAB.go(opts)
    if opts.burst then
        wallbreak.burst(opts.burst, -1, 0, { power = 230 })
        hitStop(0.05)
    end
    local s = SLAB.make()
    local x0, y0 = figure.x, figure.y - 0.5
    s.x, s.y, s.z, s.baseY, s.hidden, s.glow = x0, y0, -24, y0, false, 0.7
    local bed = SLAB.addBed(x0, y0, { { partsImage, SLAB.bedQuads[1], -24, -44 },
        { partsImage, SLAB.bedQuads[2], -24, -44 } })
    figure.r, figure.kneel, figure.air, figure.hold, figure.face = 0, false, false, false, "kane"
    local function ride()
        figure.x, figure.y, figure.z = s.x, s.y + 0.5, math.max(0, s.z + SLAB.top)
        s.baseY = s.y
    end
    local function frame(rate, zoom) -- both of them in view (Kane always: at most 110 px towards it)
        local kx, ky = kane()
        local w = math.min(0.5, 110 / math.max(1, dist(kx, ky, s.x, s.y)))
        look(kx + (s.x - kx) * w, ky + (s.y - ky) * w - 12, rate, zoom)
    end
    -- its eyes on him: the ground under it tears open and the boulder comes up under its feet
    figure.flash = 0.12
    fx.play("rip", x0, y0, 0.9, 0.7)
    fx.ring(x0, y0, 4, 30, 0.5, 0.35, GLOW, 0.9)
    fx.shake(0.4)
    for _ = 1, 10 do
        fx.bit(x0 + fx.rand(-12, 12), y0 + fx.rand(-3, 3), 1, fx.rand(-40, 40), fx.rand(-15, 15), fx.rand(40, 100),
            fx.pick(fx.SOIL), fx.rand(0.5, 0.9), { bounce = 0.3 })
    end
    for side = -1, 1, 2 do
        fx.dust(x0 + side * 10, y0, side * 24, fx.rand(-4, 4), 0.6, 1)
    end
    during(SLAB.up, function(p)
        s.z = lerp(-24, SLAB.hover, 1 - (1 - p) ^ 3)
        bed.a = math.min(1, p * 4)
        ride()
        frame(6, 1.05)
        if math.random() < 0.4 then -- soil falling off it
            fx.bit(s.x + fx.rand(-10, 10), s.y, math.max(0, s.z) + fx.rand(2, 12), fx.rand(-8, 8), fx.rand(-3, 3), 0,
                fx.pick(fx.SOIL), 0.5)
        end
    end)
    -- it winds up: it trembles, its light gathering
    fx.play("charge", x0, y0, 0.8, 1.15) -- (at its loudest as it goes)
    during(SLAB.windup, function(p)
        s.glow = 0.7 + 0.3 * p
        s.x = x0 + ((p > 0.3 and math.random() < 0.5) and (math.random() < 0.5 and -1 or 1) or 0)
        s.z = SLAB.hover + math.sin(p * math.pi) * 1.5
        ride()
        frame(6, 1.05)
        if math.random() < 0.5 then
            local a = fx.rand(0, math.pi * 2)
            fx.bit(x0 + math.cos(a) * 28, y0 + math.sin(a) * 12, fx.rand(6, 26), -math.cos(a) * 60, -math.sin(a) * 26, 0,
                GLOW, 0.4, { gravity = 0 })
        end
    end)
    s.x = x0
    -- it goes
    fx.play("launch", x0, y0, 1, 1.0)
    fx.ring(x0, y0, 4, 46, 0.5, 0.3, GLOW, 1)
    fx.ring(x0, y0 - SLAB.hover - 12, 2, 18, 1, 0.15, { 1, 1, 1 }, 0.9)
    fx.shake(0.6)
    for k = 1, 8 do
        local a = k / 8 * math.pi * 2
        fx.dust(x0 + math.cos(a) * 10, y0 + math.sin(a) * 5, math.cos(a) * 40, math.sin(a) * 18, fx.rand(0.4, 0.7), 1)
    end
    -- the walls in the map: a wall cell in its way bursts as it gets there
    local cells = {}
    for _, e in ipairs(objectsManager.trees) do
        if e.layerName == "stonewall" then
            cells[e.cellX .. "," .. e.cellY] = true
        end
    end
    local hitWall
    local function burstAt(cx, cy, dx, dy)
        -- the cell and the next one along the wall's run, on the side it comes through
        local other
        if cells[(cx - 1) .. "," .. cy] or cells[(cx + 1) .. "," .. cy] then
            local side = (s.x % 16 < 8) and -1 or 1
            other = cells[(cx + side) .. "," .. cy] and { cx + side, cy } or { cx - side, cy }
        else
            local side = (s.y % 16 < 8) and -1 or 1
            other = cells[cx .. "," .. (cy + side)] and { cx, cy + side } or { cx, cy - side }
        end
        local list = { { cx, cy } }
        if cells[other[1] .. "," .. other[2]] then
            list[2] = other
        end
        for _, b in ipairs(list) do
            cells[b[1] .. "," .. b[2]] = nil
        end
        wallbreak.burst(list, dx, dy, { power = 300 })
        if not hitWall then -- (one hit stop: a slanting ride goes through a few cells of a run, one after another)
            hitWall = true
            hitStop(0.03)
        end
    end
    local v, travelled, lastGhost = 0, 0, 0
    local kx, ky = kane()
    local ux, uy = 0, 0
    while true do
        kx, ky = kane()
        local d = gap(s, kx, ky)
        if d < SLAB.hit then
            break
        end
        if frameDt > 0 then
            v = math.min(SLAB.speed, v + SLAB.speed / SLAB.accel * frameDt)
            local dl = math.max(0.01, dist(s.x, s.y, kx, ky))
            ux, uy = (kx - s.x) / dl, (ky - s.y) / dl
            -- in steps of at most 4 px, so it never skips a wall's cell
            local step = math.min(d - SLAB.hit * 0.5, v * frameDt)
            local n = math.max(1, math.ceil(step / 4))
            for i = #s.ghosts, 1, -1 do
                local g = s.ghosts[i]
                g.age = g.age + frameDt
                if g.age > SLAB.fade then
                    table.remove(s.ghosts, i)
                end
            end
            for k = 1, n do
                moveTowards(s, kx, ky, step / n / frameDt, frameDt, false)
                local cx, cy = math.floor(s.x / 16), math.floor(s.y / 16)
                if cells[cx .. "," .. cy] then
                    burstAt(cx, cy, ux, uy)
                end
                WALL.shatterNear(s.x, s.y)
                -- its afterimages all along the way (older the further back, as if left in the steps of this frame)
                travelled = travelled + step / n
                if travelled - lastGhost >= SLAB.trail then
                    lastGhost = travelled
                    table.insert(s.ghosts, { x = math.floor(s.x + 0.5), y = math.floor(s.y + 0.5),
                        z = math.floor(s.z + 0.5), r = figure.r, age = frameDt * (1 - k / n) })
                end
            end
            -- standing on it, leaning into the ride; dust blown up under it
            s.z = SLAB.hover + math.sin(clock * 30) * 0.5
            figure.r = lerp(figure.r, (ux >= 0 and 1 or -1) * 0.28, math.min(1, frameDt * 12))
            ride()
            if math.random() < 0.6 then
                fx.dust(s.x + fx.rand(-6, 6), s.y, -ux * 30, -uy * 18, fx.rand(0.3, 0.5))
            end
        end
        frame(10, 1.1)
        coroutine.yield()
    end
    -- it hits him
    kx, ky = kane()
    takeControl()
    danger = 1
    hitStop(0.12)
    SLAB.flash = 1
    figure.flash = 0.16
    fx.shake(1.4)
    fx.play("land", kx, ky, 1, 0.65)
    fx.play("stone", kx, ky, 1, 0.75)
    fx.play("soft", kx, ky, 1, 0.55)
    fx.ring(kx, ky, 4, 60, 0.5, 0.4, GLOW, 1)
    fx.ring(kx, ky, 2, 26, 0.5, 0.2, { 1, 1, 1 }, 1)
    fx.star(kx, ky - 16)
    fx.chips(kx, ky, 6, 12, ux, uy, 150)
    for k = 1, 10 do
        local a = math.atan2(uy, ux) + (k / 10 - 0.5) * 2.4
        fx.dust(kx + math.cos(a) * 6, ky + math.sin(a) * 3, math.cos(a) * fx.rand(30, 60), math.sin(a) * fx.rand(12, 24),
            fx.rand(0.5, 0.8), 1)
    end
    lie()
    local ax, ay = player.x, player.y
    local tx, ty = ax + ux * SLAB.fling, ay + uy * SLAB.fling * 0.8
    spawn(function()
        during(0.3, function(p)
            local e = 1 - (1 - p) ^ 2
            player.x, player.y = world:move(player, lerp(ax, tx, e), lerp(ay, ty, e), function(_, other)
                return mapSolid(other) and "slide" or nil
            end)
        end)
    end)
    -- the boulder stops dead where it hit him and drops
    local z0 = s.z
    s.ghosts = {}
    spawn(function()
        during(0.15, function(p)
            s.z = z0 * (1 - p * p)
            figure.r = lerp(figure.r, 0, p)
            ride()
        end)
        s.glow = 0.3
    end)
    waitReal(0.25)
    fadeTo(1, 0.3)
    waitReal(0.5)
    fadeTo(0, 0.5)
    retry() -- this task stops here (resetTasks)
end

-- too slow, the wrong way, standing still, down, or shut out: it goes for him
slam = function(opts)
    phase = "slam"
    danger = 1
    figure.inRace, figure.kneel = true, false
    if race then
        race.mode = "slam"
    end
    spawn(function() SLAB.go(opts or {}) end)
end

-- where a kick from (x, y) at height z lands it: worked out like its flight (drag, gravity, the gorge's ledges)
local function kickLanding(x, y, z, vx, vy)
    local a, vz, h = { x = x, y = y, z = z, level = cliffs.levelAt(x, y) }, 70, 1 / 60
    for _ = 1, 300 do
        local drag = math.exp(-KICK_DRAG * h)
        vx, vy = vx * drag, vy * drag
        local px, py = a.x, a.y
        a.x, a.y = a.x + vx * h, a.y + vy * h
        wallbreak.overEdge(a, px, py)
        vz = vz - 380 * h
        a.z = a.z + vz * h
        if a.z <= 0 then
            break
        end
    end
    return a.x, a.y
end

-- the kick: into the river below (the hole can be anywhere along the west wall: the first of a few ways that lands it
-- in the water)
local function aimKick(x, y, z)
    for _, vy in ipairs({ KICK[2], -120, -60, -150, -30, -180, 0, -210, 30, -240 }) do
        local lx, ly = kickLanding(x, y, z, KICK[1], vy)
        if water.isWater(lx, ly) then
            return KICK[1], vy
        end
    end
    return KICK[1], KICK[2]
end

-- The kick: it flies off over the road and down the gorge into the river, the master drops onto the road, and Kane
-- is up again
local function kick()
    hitStop(0.12)
    danger = 0
    figure.flash = 0.14
    fx.shake(0.9)
    fx.play("soft", figure.x, figure.y, 1, 0.55)
    fx.play("land", figure.x, figure.y, 0.8, 1.25)
    fx.ring(figure.x, figure.y, 3, 26, 0.5, 0.25, { 1, 1, 1 }, 0.8)
    fx.star(figure.x + 4, figure.y - 16)
    for _ = 1, 6 do
        fx.dust(figure.x + fx.rand(-4, 4), figure.y, fx.rand(-60, -20), fx.rand(-20, 0), fx.rand(0.4, 0.7))
    end
    slow(1, 6)
    playerCamera.zoomRate = 4
    -- he stays down until it has flown past him, over him; then he gets up and is his own again
    spawn(function()
        local kx, t = kane(), 0
        while figure.x > kx - 8 and t < 0.5 do
            t = t + frameReal
            coroutine.yield()
        end
        local beat = race and race.beat
        if beat and beat.fallQuad then
            during(0.3, function(p)
                RACE.fallPose(beat.fallQuad, 1 - p * p, math.sin(p * math.pi) * 2)
            end)
            crouch("right")
            local x, y = kane()
            fx.dust(x - 5, y, -8, 1, 0.3)
            wait(0.12)
        end
        kaneAnim("idle", "right")
        giveControl()
    end)
    -- it flies off over the road and down into the gorge, ledge after ledge (wallbreak.overEdge), tumbling
    local z0 = math.max(figure.z, 6)
    local kvx, kvy = aimKick(figure.x, figure.y, z0)
    spawn(function()
        local vx, vy, vz = kvx, kvy, 70
        figure.level = cliffs.levelAt(figure.x, figure.y)
        figure.z, figure.air = z0, true
        while true do
            local drag = math.exp(-KICK_DRAG * frameDt)
            vx, vy = vx * drag, vy * drag
            local px, py = figure.x, figure.y
            figure.x, figure.y = figure.x + vx * frameDt, figure.y + vy * frameDt
            wallbreak.overEdge(figure, px, py)
            figure.r = figure.r - 9 * frameDt
            vz = vz - 380 * frameDt
            figure.z = figure.z + vz * frameDt
            if figure.z <= 0 then
                break
            end
            coroutine.yield()
        end
        -- down below: on its back, or into the river
        figure.z = 0
        local turn = figure.r % (2 * math.pi)
        figure.r = (turn < math.pi) and math.pi / 2 or -math.pi / 2
        if water.isWater(figure.x, figure.y) then
            fx.splash(figure.x, figure.y, 16, vx, vy, 1, 1, 0.75)
            -- down it goes, slowing, seen through the water
            figure.wet, figure.waterY, figure.noShadow = true, math.floor(figure.y + 0.5), true
            during(1.6, function(p)
                figure.z = -26 * (1 - (1 - p) ^ 2)
                figure.alpha = 1 - math.max(0, (p - 0.7) / 0.3)
            end)
            figure.hidden = true
        else
            fx.play("land", figure.x, figure.y, 0.9, 0.7)
            fx.shake(0.25)
            for side = -1, 1, 2 do
                fx.dust(figure.x + side * 8, figure.y, side * 16, -2, 0.7, 1)
            end
            eyes = 3 -- its eyes go dark
        end
    end)
    -- the master drops onto the road and is up again
    local x1, y1, z1 = master.x, master.y, master.z
    during(0.28, function(p) -- (beside Kane's feet, not on them: he lies there)
        master.x, master.y = lerp(x1, x1 - 2, p), lerp(y1, y1 - 7, p)
        master.z = lerp(z1, 0, p * p)
        master.r = lerp(1.3, 0, p)
    end)
    master.air = false
    fx.dust(master.x - 4, master.y, -12, 2, 0.5)
    fx.dust(master.x + 4, master.y, 12, 2, 0.5)
    fx.play("skid", master.x, master.y, 0.6, 1.1)
    race.trail = {}
    phase = "bridge"
    playerCamera.focus = nil
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
end

-- He made it round: the west wall bursts right beside him and the figure comes out at him. He flinches back and
-- freezes; it walks at him, the edges of the screen beat, the camera closes in, and right in front of him it rears up
-- to strike: he is cooked, he thinks. But the master, up again when the wall went, is already running across the
-- yard, faster and faster (the camera pulls back to show him coming), and he flies through the hole at full speed and
-- dropkicks it just as it rears up.
ambush = function()
    phase = "west"
    local kx, ky = kane()
    local hx, hy = wallbreak.burst(RACE.cells, -1, 0, { power = 230 })
    hitStop(0.06)
    takeControl()
    danger = 1
    local beat = {}
    race.beat = beat
    -- the burst throws him off his feet, away from the hole, onto his back, and he lies there
    local ux, uy = kx - hx, (ky - hy) * 0.6
    local ul = math.sqrt(ux * ux + uy * uy)
    if ul < 1 then
        ux, uy, ul = -1, 0, 1
    end
    ux, uy = ux / ul, uy / ul
    beat.fallTo = { x = kx + ux * RACE.fall, y = ky + uy * RACE.fall * 0.8 }
    beat.fallQuad = frameQuad("right", 0, 40)
    beat.stand = { x = beat.fallTo.x + STAND_OFF[1],
        y = math.max(hy - 12, math.min(hy + 12, beat.fallTo.y + STAND_OFF[2])) }
    spawn(function()
        local ax, ay = player.x, player.y
        local tx, ty = ax + ux * RACE.fall, ay + uy * RACE.fall * 0.8
        fx.play("soft", kx, ky, 0.9, 0.8)
        fx.star(kx + 2, ky - 24)
        during(0.42, function(p)
            local e = 1 - (1 - p) ^ 2
            player.x, player.y = world:move(player, lerp(ax, tx, e), lerp(ay, ty, e), function(_, other)
                return mapSolid(other) and "slide" or nil
            end)
            RACE.fallPose(beat.fallQuad, math.min(1, p * 1.4), math.sin(math.min(1, p * 1.25) * math.pi) * RACE.hop)
        end)
        RACE.fallPose(beat.fallQuad, 1, 0)
        local x, y = kane()
        fx.dust(x - 8, y, -14, 2, 0.5)
        fx.dust(x + 6, y, 10, 2, 0.4)
        fx.play("skid", x, y, 0.6, 1.0)
        fx.shake(0.3)
    end)
    -- it: its eyes flaring, from where it threw, through the hole and the dust, straight at him: a march (it doesn't
    -- stop and doesn't hurry); right in front of him it rears up
    spawn(function()
        figure.flash, figure.face = 0.15, "kane"
        beat.arrive = clock + dist(figure.x, figure.y, beat.stand.x, beat.stand.y) / RACE.out
        local rearing, steps = false, 0
        while not beat.kicked do -- (on through the master's leap: he catches it in its stride)
            local kx2, ky2 = kane()
            -- in front of him, but level with the hole (the master flies through it along that line)
            local tx, ty = kx2 + STAND_OFF[1], math.max(hy - 12, math.min(hy + 12, ky2 + STAND_OFF[2]))
            if not rearing and gap(figure, tx, ty) > 0.5 then
                moveTowards(figure, tx, ty, RACE.out, frameDt, false)
                steps = steps + frameDt
                figure.z = math.abs(math.sin(steps * 6)) * 1.1
                figure.r = lerp(figure.r, -0.08, math.min(1, frameDt * 4)) -- leaning into its march
            else
                -- right in front of him: it rears up to strike, slowly, and trembles there
                rearing = true
                figure.z = math.min(4, figure.z + 6 * frameDt)
                figure.r = math.min(0.2, figure.r + 0.5 * frameDt)
                if figure.z >= 4 then
                    figure.r = 0.2 + fx.rand(-0.04, 0.04)
                end
            end
            coroutine.yield()
        end
    end)
    -- the master: up when the wall goes, and after it, faster and faster (between the training posts or north of
    -- them), to where he leaps from: LEAP px before his feet meet it
    spawn(function()
        local via = { 1800, hy >= 300 and 313 or 272 }
        -- (off screen) he gets up in time to be there MASTER_DELAY s after it has reached Kane: his run from a
        -- standstill (MASTER_ACCEL, up to MASTER_TOP) to where he leaps, the leap
        local run = dist(master.x, master.y, via[1], via[2])
            + dist(via[1], via[2], beat.stand.x + 7 + LEAP, beat.stand.y)
        local reach = MASTER_TOP * MASTER_TOP / (2 * MASTER_ACCEL)
        local tRun = run <= reach and math.sqrt(2 * run / MASTER_ACCEL)
            or MASTER_TOP / MASTER_ACCEL + (run - reach) / MASTER_TOP
        waitUntil(function()
            return beat.arrive and clock >= beat.arrive + MASTER_DELAY - (0.2 + tRun + LEAP_TIME)
        end)
        during(0.2, function(t) master.r = lerp(-1.5, 0, t) end)
        local v, puff = 0, 0
        while true do
            v = math.min(MASTER_TOP, v + MASTER_ACCEL * frameDt)
            local lx, ly = figure.x + 7 + LEAP, figure.y
            local past = master.x <= via[1] + 2
            local left = moveTowards(master, past and lx or via[1], past and ly or via[2], v, frameDt, false)
            beat.masterLeft = past and left or left + gap({ x = via[1], y = via[2] }, lx, ly)
            local s = v / MASTER_TOP
            master.z = math.abs(math.sin(clock * (9 + 8 * s))) * (0.8 + 0.8 * s)
            master.r = -0.2 * s -- leaning into his run
            puff = puff - frameDt
            if puff <= 0 then
                puff = 0.08
                fx.dust(master.x + 4, master.y, 18 * s, fx.rand(-3, 3), 0.25 + 0.2 * s)
            end
            if past and left < 1 then
                break
            end
            coroutine.yield()
        end
        -- the leap: at full speed, feet first, through the hole
        beat.leap = true
        master.air = true
        local mx0, my0, mz0, mr0 = master.x, master.y, master.z, master.r
        during(LEAP_TIME, function(p)
            -- his feet (the point he turns round) at its side, at its middle
            master.x, master.y = lerp(mx0, figure.x + 7, p), lerp(my0, figure.y - 1, p)
            master.z = lerp(mz0, 0, p) + math.sin(p * math.pi) * 10 + (11 + figure.z) * p
            master.r = lerp(mr0, 1.3, math.min(1, p * 1.5))
        end)
        beat.kicked = true
        kick()
    end)
    -- the camera: on him and it, closing in slowly; when the master is near, back and over to the hole, so you see
    -- him coming
    spawn(function()
        playerCamera.zoomRate = 1.5
        while not beat.leap do
            local kx2, ky2 = kane()
            local r = RACE.flying
            if r then
                beat.rx, beat.ry = r.x, r.y - r.z
            end
            if r or (RACE.landed and clock < RACE.landed + 0.45 and beat.rx) then
                -- first the rock going on into the river (him and it in view)
                look((kx2 + beat.rx) / 2, (ky2 + beat.ry) / 2 - 12, 4, 1)
            elseif beat.masterLeft and beat.masterLeft < REVEAL then
                playerCamera.zoomRate = 4
                look(lerp((kx2 + figure.x) / 2, hx + 40, 0.6), (ky2 + hy) / 2 - 12, 5, 1.2)
            else
                look((kx2 + figure.x) / 2, (ky2 + figure.y) / 2 - 12, 3, 1.55)
            end
            coroutine.yield()
        end
    end)
end

-- From here to the opening's script, one block (not indented): the file is at Lua's limit of 200 locals at once, and
-- a block's locals stop counting where it ends. What the rest needs goes out through `part`.
local part = {}
do
-- ------------------------------------------------------------------ over the bridge: the cut, the rise, the pine
-- the end of what is built: black, "to be continued", the scene stops
local function theEnd()
    phase = "end"
    spawn(function()
        fadeTo(1, 1.2)
        waitReal(1.3)
        caption = { text = "to be continued", t = 0 }
        waitReal(1.8)
        caption = nil
        chase.stop()
        fadeTo(0, 0.6)
    end)
end

-- the map's rope bridge and its shadow: their tilesets, and their sprites in STI's batch hidden (the scene draws it)
local art = {} -- the bridge's picture: image, shadow, quads
local function takeBridge()
    for _, ts in ipairs(currentWorld.tilesets) do
        if ts.name == "sketch_ropebridge" or ts.name == "sketch_ropebridge_shadow" then
            for _, inst in ipairs(currentWorld.tileInstances[ts.firstgid] or {}) do
                inst.batch:set(inst.id, 0, 0, 0, 0, 0)
            end
            if ts.name == "sketch_ropebridge" then
                art.image = ts.image
            else
                art.shadow = ts.image
            end
        end
    end
    local w, h = art.image:getDimensions()
    local B = BRIDGE
    art.quads = {
        west = love.graphics.newQuad(0, 0, B.deck0, h, w, h),
        deck = love.graphics.newQuad(B.deck0, 0, B.deck1 - B.deck0, h, w, h),
        east = love.graphics.newQuad(B.deck1, 0, w - B.deck1, h, w, h),
    }
end

-- The cut bridge (under everything standing, over the cliffs): the posts stay on both rims, the deck swings down from
-- the east posts (seen from above: shorter and sloping down the map) and fades into the gorge
function chase.drawBridge()
    if not bridge then
        return
    end
    local B = BRIDGE
    if bridge.shadowA > 0 then
        love.graphics.setColor(1, 1, 1, bridge.shadowA)
        love.graphics.draw(art.shadow, B.x, B.shadowY)
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(art.image, art.quads.west, B.x, B.y)
    love.graphics.draw(art.image, art.quads.east, B.x + B.deck1, B.y)
    if bridge.alpha > 0 then
        love.graphics.setColor(1, 1, 1, bridge.alpha)
        love.graphics.draw(art.image, art.quads.deck, B.x + B.deck1, B.y + B.pivot, 0, math.cos(bridge.phi), 1,
            B.deck1 - B.deck0, B.pivot, 0, -math.sin(bridge.phi))
    end
    love.graphics.setColor(1, 1, 1, 1)
end

-- On the ground, under everything standing: the hollows its rocks tore out of and the crater, the ground torn open round
-- the foot of each stone of its walls, and the line a wall will come up along (lit with the power, pulsing, with
-- where its stones will be shown faintly; the light is drawn without the focus look, like the power's other light)
function chase.drawWalls()
    local function part(image, quad, x, y)
        love.graphics.draw(image, quad, x, y)
    end
    for _, bed in ipairs(SLAB.beds) do
        if bed.a > 0 then
            love.graphics.setColor(1, 1, 1, bed.a)
            for _, p in ipairs(bed.parts) do
                local x, y = math.floor(bed.x + p[3] + 0.5), math.floor(bed.y + p[4] + 0.5)
                if p[5] then -- mirrored (p[5]: its width)
                    love.graphics.draw(p[1], p[2], x + p[5], y, 0, -1, 1)
                else
                    part(p[1], p[2], x, y)
                end
            end
            if bed.glow and bed.glow > 0 then -- the power still in its cracks
                local p = bed.parts[1]
                local x, y = math.floor(bed.x + p[3] + 0.5), math.floor(bed.y + p[4] + 0.5)
                love.graphics.setShader()
                love.graphics.setBlendMode("add")
                love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], bed.glow)
                if p[5] then
                    love.graphics.draw(p[1], bed.glowQuad, x + p[5], y, 0, -1, 1)
                else
                    part(p[1], bed.glowQuad, x, y)
                end
                love.graphics.setBlendMode("alpha")
                require("src/gameplay/focusview").resume()
            end
        end
    end
    if #WALL.list == 0 then
        love.graphics.setColor(1, 1, 1, 1)
        return
    end
    for _, w in ipairs(WALL.list) do
        for _, q in ipairs(w.pieces) do
            if q.torn then
                love.graphics.setColor(1, 1, 1, math.min(1, q.torn * 4))
                love.graphics.draw(WALL.image, WALL.quads[q.v][2], q.x - 16, q.y - 32)
            end
        end
    end
    love.graphics.setShader()
    local pulse = 0.55 + 0.45 * math.sin(love.timer.getTime() * 16)
    for _, w in ipairs(WALL.list) do
        if w.line > 0 then
            for _, q in ipairs(w.pieces) do
                if q.hidden and not q.sunk then
                    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.16 * w.line * pulse)
                    love.graphics.ellipse("fill", q.x + 0.5, q.y + 0.5, 6, 3.5)
                end
            end
            for _, c in ipairs(w.cells) do
                love.graphics.setColor(0.17, 0.12, 0.08, 0.85 * math.min(1, w.line * 2))
                love.graphics.rectangle("fill", c.x, c.y, 1, 1)
                love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], w.line * (0.3 + 0.4 * pulse))
                love.graphics.rectangle("fill", c.x - 1, c.y, 1, 1)
                love.graphics.rectangle("fill", c.x + 1, c.y, 1, 1)
                love.graphics.rectangle("fill", c.x, c.y + 1, 1, 1)
                love.graphics.setColor(0.85, 1, 1, w.line * (0.45 + 0.55 * pulse))
                love.graphics.rectangle("fill", c.x, c.y, 1, 1)
            end
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    require("src/gameplay/focusview").resume()
end

-- the master cuts it: the deck falls (instant: already gone, for a retry)
local function cutBridge(instant)
    takeBridge()
    if instant then
        addBlock(RIM_BLOCK[1], RIM_BLOCK[2], RIM_BLOCK[3], RIM_BLOCK[4])
        bridge = { phi = 1.5, v = 0, alpha = 0, shadowA = 0 }
        return
    end
    bridge = { phi = 0, v = 0, alpha = 1, shadowA = 1 }
    spawn(function()
        local t, splashed = 0, false
        while bridge and bridge.alpha > 0 do
            -- swinging down from the far posts like a pendulum, fading as it goes into the gorge
            bridge.v = bridge.v + (16 * math.cos(bridge.phi) - 1.5 * bridge.v) * frameDt
            bridge.phi = math.min(1.7, bridge.phi + bridge.v * frameDt)
            bridge.shadowA = math.max(0, 1 - t / 0.35)
            if bridge.phi > 0.6 then
                bridge.alpha = math.max(0, bridge.alpha - frameDt / 0.45)
            end
            if not splashed and bridge.phi > 1.1 then
                splashed = true
                fx.splash(RISE[1], RISE[2] - 30, 40, 0, 0, 1, 0.9, 0.7)
                fx.splash(RISE[1] - 20, RISE[2] + 10, 24, 0, 0, 0.6, 0.6, 0.9)
            end
            t = t + frameDt
            coroutine.yield()
        end
    end)
end

-- the pine by the summit's stairs: taken off the map's trees and drawn by the scene (it turns as it falls)
local function takePine()
    if pine then
        return pine
    end
    for i, e in ipairs(objectsManager.trees) do
        if e.width == 150 and math.abs(e.x + 75 - TREE_FOOT[1]) < 1 and math.abs(e.y + 132 - TREE_FOOT[2]) < 1 then
            table.remove(objectsManager.trees, i)
            pine = { x = TREE_FOOT[1], y = TREE_FOOT[2], baseY = TREE_FOOT[2], r = 0, image = e.image, quad = e.quad }
            function pine.draw(self)
                love.graphics.draw(self.image, self.quad, self.x, self.y, self.r, 1, 1, 75, 132)
            end
            table.insert(objectsManager.actors, 1, pine)
            return pine
        end
    end
end

-- what the fallen pine blocks: the stairs' head, and boxes along it
local function pineBlocks()
    addBlock(STAIRS_BLOCK[1], STAIRS_BLOCK[2], STAIRS_BLOCK[3], STAIRS_BLOCK[4])
    local dx, dy = math.sin(TREE_FALL), -math.cos(TREE_FALL)
    for s = 10, TREE_LEN - 10, 10 do
        addBlock(TREE_FOOT[1] + dx * s - 7, TREE_FOOT[2] + dy * s - 7, 14, 14)
    end
end

-- it falls (instant: it lies there)
local function fellPine(instant)
    local p = takePine()
    if not p then
        return
    end
    pineBlocks()
    if instant then
        p.r, p.baseY = TREE_FALL, TREE_FOOT[2] - 30
        return
    end
    spawn(function()
        fx.play("wood", TREE_FOOT[1], TREE_FOOT[2], 0.9, 0.55) -- the trunk cracks
        wait(0.12)
        during(0.75, function(t)
            p.r = TREE_FALL * t * t
        end)
        -- the crash: it bounces a little, dust and needles along it
        p.baseY = TREE_FOOT[2] - 30 -- lying, people beside it stand in front of it
        fx.shake(0.6)
        fx.play("land", TREE_FOOT[1] - 40, TREE_FOOT[2] + 30, 1, 0.55)
        fx.play("wood", TREE_FOOT[1] - 40, TREE_FOOT[2] + 30, 0.8, 0.7)
        local dx, dy = math.sin(TREE_FALL), -math.cos(TREE_FALL)
        for s = 15, TREE_LEN, 12 do
            local x, y = TREE_FOOT[1] + dx * s, TREE_FOOT[2] + dy * s
            fx.dust(x + fx.rand(-6, 6), y + fx.rand(-3, 3), fx.rand(-14, 14), fx.rand(-6, 6), fx.rand(0.5, 0.9), 1)
            fx.bit(x + fx.rand(-10, 10), y, fx.rand(6, 20), fx.rand(-10, 10), fx.rand(-4, 4), fx.rand(10, 40),
                fx.pick({ { 0.30, 0.45, 0.30 }, { 0.22, 0.36, 0.25 }, { 0.38, 0.52, 0.32 } }), fx.rand(1.6, 2.4),
                { gravity = 60, sway = fx.rand(0, 6.28), leaf = true })
        end
        during(0.18, function(t)
            p.r = TREE_FALL + 0.05 * math.sin(t * math.pi)
        end)
    end)
end

-- the boulder at rest beside the stump, solid
local function restBoulder(x, y)
    boulder.x, boulder.y, boulder.z, boulder.glow, boulder.hidden, boulder.alpha = x, y, 0, 0, false, 1
    boulder.baseY = y
    addBlock(x - 12, y - 6, 24, 6)
end

-- the figure stands on the boulder
local function ride()
    figure.x, figure.y, figure.z = boulder.x, boulder.y + 0.5, boulder.z + BOULDER_TOP
    figure.alpha = boulder.alpha
end

-- The rocks that come up with it (MATES): one, under the water at first (or lying where it fell: `lying`)
function MATES.make(d, i)
    local m = makeBoulder(MATES.quads[d[1]], d[1] <= 4 and 8 or 5)
    m.def, m.phase, m.hover, m.noShadow, m.hidden = d, i * 1.9, 0, true, false
    local draw = m.draw
    function m.draw(self) -- once it is up, it bobs on its own
        local z = self.z
        self.z = z + self.hover * math.sin(clock * 1.6 + self.phase) * 1.6
        draw(self)
        self.z = z
    end
    MATES.rocks[i] = m
    objectsManager.actors[#objectsManager.actors + 1] = m
    return m
end

-- made under the water round the rise; pebbles come up among them, and motes of light rise off it while its power
-- holds them all
function MATES.start()
    MATES.rocks, MATES.pebbles, MATES.floating = {}, {}, true
    for i, d in ipairs(MATES.list) do
        local m = MATES.make(d, i)
        m.x, m.y, m.z = RISE[1] + d[2], RISE[2] + d[3], -40
        m.baseY, m.wet, m.waterY = m.y, true, math.floor(m.y + 0.5)
    end
    for i = 1, 9 do
        local a = (i + fx.rand(-0.3, 0.3)) / 9 * math.pi * 2
        MATES.pebbles[i] = { dx = math.cos(a) * fx.rand(12, 28), dy = math.sin(a) * fx.rand(4, 9), dz = fx.rand(-12, 40),
            delay = fx.rand(0.1, 0.7) }
    end
    spawn(function()
        while MATES.floating do
            if math.random() < 0.35 and not figure.hidden then
                fx.bit(figure.x + fx.rand(-9, 9), figure.y + fx.rand(-2, 2), figure.z + fx.rand(4, 34), fx.rand(-4, 4),
                    fx.rand(-1, 1), fx.rand(10, 22), GLOW, fx.rand(0.45, 0.8), { gravity = 0 })
            end
            coroutine.yield()
        end
    end)
end

-- s s into the rise: each comes up a little after the boulder (its delay), from under the water (seen through it), out
-- of it with a small splash, the water running off it
function MATES.rise(s)
    local spray = { { 0.85, 0.95, 0.96 }, { 0.68, 0.86, 0.90 } }
    for _, m in ipairs(MATES.rocks) do
        local d = m.def
        local q = math.max(0, math.min(1, (s - d[5]) / (RISE_TIME - d[5])))
        m.z = lerp(-40, DEPTH + d[4], 1 - (1 - q ^ 1.4) ^ 3)
        m.hover = math.max(0, math.min(1, (q - 0.5) / 0.5))
        m.glow = 0.3 + 0.45 * q
        if not m.broke and m.z > -2 then
            m.broke = true
            fx.ring(m.x, m.y, 2, d[1] <= 4 and 12 or 8, 0.5, 0.45, spray[1], 0.8)
            for _ = 1, d[1] <= 4 and 6 or 3 do
                local a = fx.rand(0, math.pi * 2)
                fx.bit(m.x + math.cos(a) * 3, m.y, 1, math.cos(a) * fx.rand(10, 30), math.sin(a) * fx.rand(5, 12),
                    fx.rand(40, 90), fx.pick(spray), 2, { splash = true })
            end
        end
        if m.broke and q < 0.9 and math.random() < 0.2 then
            fx.bit(m.x + fx.rand(-4, 4), m.y, m.z + fx.rand(1, 6), fx.rand(-3, 3), fx.rand(-1, 1), fx.rand(-6, 4),
                fx.pick(spray), 2, { splash = true })
        end
    end
    for _, pb in ipairs(MATES.pebbles) do
        if not pb.bit and s >= pb.delay then
            pb.bit = fx.bit(RISE[1] + pb.dx, RISE[2] + pb.dy, 0, 0, 0, 0, fx.pick(fx.PEBBLES), 99,
                { held = true, hover = 0, phase = fx.rand(0, 6.28) })
        end
        if pb.bit then
            local q = math.max(0, math.min(1, (s - pb.delay) / (RISE_TIME - pb.delay)))
            pb.bit.hover = (DEPTH + pb.dz) * (1 - (1 - q) ^ 3)
        end
    end
end

-- It lets them go: their light flickers out and they drop into the river under them (and sink, seen through the
-- water), the pebbles too. One splash
-- sound for them all, when the first goes in (a row of splashes at different pitches would be heard as a tune).
function MATES.sink()
    MATES.floating = false
    local spray = { { 0.85, 0.95, 0.96 }, { 0.68, 0.86, 0.90 } }
    local heard = false
    for i, m in ipairs(MATES.rocks) do
        spawn(function()
            local g0 = m.glow
            during(0.1 + 0.02 * i, function(p)
                m.glow = (math.floor(p * 10) % 2 == 0) and g0 or g0 * 0.3
            end)
            m.glow, m.hover = 0, 0
            local vz = fx.rand(-8, 12)
            while m.z > 0 do
                vz = vz - 420 * frameDt
                m.z = m.z + vz * frameDt
                coroutine.yield()
            end
            m.z = 0
            local big = m.def[1] <= 4
            if not heard then
                heard = true
                fx.play("splash", m.x, m.y, 0.9, 0.85)
                fx.shake(0.15)
            end
            fx.ring(m.x, m.y, 2, big and 16 or 10, 0.5, 0.5, spray[1], 0.9)
            fx.ring(m.x, m.y, 2, big and 10 or 6, 0.5, 0.45, spray[2], 0.7, 0.15)
            for _ = 1, big and 10 or 5 do
                local a = fx.rand(0, math.pi * 2)
                local sp = fx.rand(15, 50)
                fx.bit(m.x + math.cos(a) * 3, m.y, 1, math.cos(a) * sp, math.sin(a) * sp * 0.5, fx.rand(60, 130),
                    fx.pick(spray), 2, { splash = true })
            end
            -- and down it goes, slowing, seen through the water
            during(1.3, function(p)
                m.z = -(big and 32 or 26) * (1 - (1 - p) ^ 2)
                m.alpha = 1 - math.max(0, (p - 0.7) / 0.3)
            end)
            m.hidden = true
        end)
    end
    for _, pb in ipairs(MATES.pebbles) do
        local b = pb.bit
        if b then
            b.held, b.vx, b.vy, b.vz, b.splash = false, fx.rand(-6, 6), fx.rand(-2, 2), fx.rand(0, 10), true
            b.life = b.age + 3
        end
    end
end

-- Up out of the river on the boulder, held by its power, to the summit's height; it stands there as if nothing had
-- touched it
local function rise()
    boulder.x, boulder.y, boulder.z, boulder.baseY = RISE[1], RISE[2], RISE_FROM, RISE[2]
    boulder.hidden, boulder.alpha, boulder.glow = false, 1, 0.4
    boulder.wet, boulder.waterY = true, RISE[2]
    figure.hidden, figure.r, figure.flash, figure.noShadow = false, 0, 0, true
    figure.wet, figure.waterY = true, RISE[2]
    figure.air, figure.face = false, "down_left" -- (towards them on the summit, both its eyes to be seen)
    eyes = 1
    ride()
    MATES.start() -- the rocks that come up with it, under the water yet
    -- the water stirs: rings of light under it
    for i = 0, 2 do
        fx.ring(RISE[1], RISE[2], 3, 24, 0.5, 0.6, GLOW, 0.7, i * 0.22)
    end
    fx.play("rip", RISE[1], RISE[2], 0.5, 0.6)
    wait(0.35)
    -- a dark shape comes up under the water, its outline lit (seen through the water: figure.wet, boulder.wet); its
    -- head breaks the surface (the splash), then the boulder (spray), and up it goes to the summit's height
    local head, broke, heard = false, false, false
    local p = 0
    local function step(p)
        local e = 1 - (1 - p ^ 1.8) ^ 3
        boulder.z = lerp(RISE_FROM, DEPTH, e)
        boulder.glow = 0.4 + 0.6 * p
        ride()
        if not heard and p * RISE_TIME > 0.35 then
            heard = true
            fx.play("charge", RISE[1], RISE[2], 0.8, 0.8)
        end
        if not head and figure.z + 31 > 0 then
            head = true
            fx.splash(RISE[1], RISE[2], 14, 0, 0, 0.7, 0.9, 0.8)
        end
        if not broke and boulder.z > -2 then
            broke = true -- (no second splash sound: two at different pitches read as a tune)
            local spray = { { 0.85, 0.95, 0.96 }, { 0.68, 0.86, 0.90 } }
            fx.ring(RISE[1], RISE[2], 3, 26, 0.5, 0.5, spray[1], 0.9)
            for _ = 1, 14 do
                local a = fx.rand(0, math.pi * 2)
                local sp = fx.rand(20, 60)
                fx.bit(RISE[1] + math.cos(a) * 10, RISE[2], 1, math.cos(a) * sp, math.sin(a) * sp * 0.5,
                    fx.rand(60, 140), fx.pick(spray), 2, { splash = true })
            end
        end
        -- water running off it, back into the river
        if broke and boulder.z < DEPTH - 10 and math.random() < 0.6 then
            fx.bit(RISE[1] + fx.rand(-12, 12), RISE[2], boulder.z + fx.rand(2, 14), fx.rand(-6, 6), fx.rand(-2, 2),
                fx.rand(-10, 10), fx.pick({ { 0.85, 0.95, 0.96 }, { 0.68, 0.86, 0.90 } }), 2, { splash = true })
        end
        MATES.rise(p * RISE_TIME)
    end
    while p < 1 do
        step(p)
        coroutine.yield()
        p = p + frameDt / RISE_TIME
    end
    step(1)
end

-- It lets the rocks that came up with it go (they drop back into the river), winds up where it floats, and hurls
-- itself and the boulder straight from there down into the ground by the road (CARRY), on the master: he turns to
-- run, but it comes down right behind him and he is thrown away north-west. It doesn't stop there: it ploughs on west
-- along the ground, a furrow behind it, and the figure steps off at its end.
local function carry()
    local C = CARRY
    local A, B = C.at, BOULDER_LAND
    local x0, g0 = boulder.x, boulder.y - DEPTH -- its foot where the summit's ground would be under it
    local xw, hw = x0 + C.back, C.up            -- where it winds up to (the same ground y, C.up px higher)
    boulder.wet, figure.wet = false, false
    boulder.ghosts, boulder.alone, boulder.top = {}, false, BOULDER_TOP
    C.diving = false
    figure.flash = 0.08
    fx.ring(RISE[1], RISE[2], 6, 44, 0.5, 0.45, GLOW, 0.6)
    MATES.sink()
    local t, heard, puff, v = 0, false, 0, 0
    local hit = C.dive + C.fall
    local len, lastGhost = dist(xw, g0 - hw, A[1], A[2]), 0 -- its way down on the screen
    local function at(t0, t1)
        return math.max(0, math.min(1, (t - t0) / (t1 - t0)))
    end
    while t < hit do
        -- the boulder: where it floats; winding up (up and back a little, trembling); hurled down, faster and faster
        local x, g, h, lean = x0, g0, 0, 0
        if t >= C.wind and t < C.dive then
            local u = at(C.wind, C.dive)
            local e = u * u * (3 - 2 * u)
            x, h = lerp(x0, xw, e), hw * e
            if u > 0.5 and math.random() < 0.5 then
                x = x + (math.random() < 0.5 and -1 or 1)
            end
            lean = 0.18 * e -- leaning back
            if not heard then
                heard = true -- the power gathering, at its loudest as it goes
                fx.play("charge", x, g, 0.8, 1.0)
            end
            boulder.glow = 1
        elseif t >= C.dive then
            C.diving = true
            local e = at(C.dive, hit) ^ 1.7
            x, g, h = lerp(xw, A[1], e), lerp(g0, A[2], e), hw * (1 - e)
            lean = -0.24
        end
        local gorge = x > RIM_BLOCK[1]
        boulder.x, boulder.y, boulder.z = x, gorge and g + DEPTH or g, gorge and h + DEPTH or h
        boulder.baseY = g
        ride()
        figure.r = lean
        RACE.ageGhosts(boulder)
        if C.diving and frameDt > 0 then -- afterimages behind it, as on the slam's ride
            local d = len * at(C.dive, hit) ^ 1.7
            if d - lastGhost >= SLAB.trail then
                lastGhost = d
                table.insert(boulder.ghosts, { x = math.floor(boulder.x + 0.5), y = math.floor(boulder.y + 0.5),
                    z = math.floor(boulder.z + 0.5), r = lean, age = 0 })
            end
        end
        -- the master, on guard: his sword out; he braces as it winds up; as it comes he turns and runs (too late)
        if t >= C.sword and t < C.dive + C.flee then
            master.sword = master.sword or { a = -0.6 }
            master.sword.a = lerp(-0.6, -1.1, at(C.sword, C.sword + 0.2))
            if t >= C.wind then
                local u = at(C.wind, C.wind + 0.15)
                master.sword.a = lerp(-1.1, -1.35, u)
                master.r = lerp(0, -0.1, u)
            end
        elseif t >= C.dive + C.flee then
            v = math.min(190, v + 750 * frameDt)
            master.x, master.y = master.x - v * frameDt, master.y - v * 0.12 * frameDt
            master.z = math.abs(math.sin(clock * 16)) * 1.4
            master.r = -0.22 -- leaning into his run
            if master.sword then
                master.sword.a = lerp(master.sword.a, 0.5, math.min(1, frameDt * 12))
                master.sword.behind = true -- trailing behind him
            end
            puff = puff - frameDt
            if puff <= 0 then
                puff = 0.06
                fx.dust(master.x + 4, master.y, 20, fx.rand(-3, 3), 0.3)
            end
        end
        coroutine.yield()
        t = t + frameDt
    end
    -- it comes down right behind him: the ground bursts open, and he is thrown away
    local ax, ay = A[1], A[2]
    boulder.x, boulder.y, boulder.z, boulder.baseY = ax, ay, 0, ay
    local crater = SLAB.crater(B[1], B[2], 1, true)
    boulder.noShadow = true -- (the crater's pictures have its shadow)
    SLAB.smash("sign", 1168, 240)
    ride()
    figure.r = -0.1
    hitStop(0.12)
    SLAB.flash = 0.6
    figure.flash = 0.1
    fx.shake(1.3)
    fx.play("land", ax, ay, 1, 0.6)
    fx.play("stone", ax, ay, 1, 0.7)
    fx.play("soft", master.x, master.y, 0.9, 0.6)
    fx.ring(ax, ay, 6, 70, 0.5, 0.45, GLOW, 1)
    fx.ring(ax, ay, 4, 34, 0.5, 0.22, { 1, 1, 1 }, 0.9)
    for k = 1, 12 do
        local a = k / 12 * math.pi * 2
        local w = -25 -- (more of it thrown west, the way it was going)
        fx.dust(ax + math.cos(a) * 12, ay + math.sin(a) * 5, math.cos(a) * fx.rand(30, 55) + w,
            math.sin(a) * fx.rand(12, 22), fx.rand(0.5, 0.9), 1)
        fx.bit(ax + math.cos(a) * 9, ay + math.sin(a) * 4, 2, math.cos(a) * fx.rand(30, 70) + w,
            math.sin(a) * fx.rand(15, 30), fx.rand(70, 130), fx.pick(fx.SOIL), 0.8, { bounce = 0.3 })
        if k % 3 == 0 then -- sods of turf torn up with it
            fx.bit(ax + math.cos(a) * 14, ay + math.sin(a) * 6, 2, math.cos(a) * fx.rand(40, 80) + w,
                math.sin(a) * fx.rand(18, 34), fx.rand(80, 140), { 0.36, 0.62, 0.29 }, 0.7, { bounce = 0.2 })
        end
    end
    fx.chips(ax, ay, 6, 8, 0, -1, 90)
    fx.star(master.x + 5, master.y - master.z - 18)
    master.sword = nil
    -- he is thrown on ahead of it, west, the way it was going (and a little off its way, north), tumbling head over
    -- heels; he comes down, bounces once and skids onto his back
    spawn(function()
        local mx, my, mz, mr = master.x, master.y, master.z, master.r
        master.air = true
        local P = MASTER_PUSHED
        local lx, ly = lerp(mx, P[1], 0.78), lerp(my, P[2], 0.78) -- where he first comes down
        local bx, by = lerp(mx, P[1], 0.9), lerp(my, P[2], 0.9)   -- and after his bounce
        during(0.42, function(p)
            local e = 1 - (1 - p) ^ 1.4
            master.x, master.y = lerp(mx, lx, e), lerp(my, ly, e)
            master.z = lerp(mz, 0, p) + math.sin(p * math.pi) * 20
            master.r = lerp(mr, -1.5 - 2 * math.pi, p) -- a full turn and more, head over heels
        end)
        master.air = false
        fx.shake(0.4)
        fx.play("soft", lx, ly, 0.8, 0.7)
        fx.dust(lx, ly, -30, 0, 0.55)
        fx.dust(lx + 6, ly, 10, 2, 0.4)
        during(0.14, function(p)
            master.x, master.y = lerp(lx, bx, p), lerp(ly, by, p)
            master.z = math.sin(p * math.pi) * 4
            master.r = -1.5 + math.sin(p * math.pi) * 0.25
        end)
        fx.dust(bx, by, -20, 0, 0.45)
        fx.play("skid", bx, by, 0.6, 0.9)
        during(0.24, function(p)
            local e = 1 - (1 - p) ^ 2
            master.x, master.y, master.z = lerp(bx, P[1], e), lerp(by, P[2], e), 0
            master.r = -1.5
        end)
        master.x, master.y, master.z, master.r = P[1], P[2], 0, -1.5
        fx.dust(P[1] - 6, P[2], -10, 1, 0.4)
    end)
    -- Kane, if he stands where it ploughs on: out of its way first (to the side he is on; ahead of it, on west too)
    local kx, ky = kane()
    local cy = ay - 6
    if kx > B[1] - 30 and kx < ax + 16 and math.abs(ky - cy) < 18 then
        local dx, dy = kx < B[1] - 16 and -12 or 0, (ky < cy and cy - 20 or cy + 16) - ky
        spawn(function()
            local px0, py0 = player.x, player.y
            during(0.2, function(p)
                player.x, player.y = world:move(player, px0 + dx * p, py0 + dy * p, function(_, other)
                    return mapSolid(other) and "slide" or nil
                end)
            end)
        end)
    end
    -- the power leaves it and the pit's cracks
    spawn(function()
        during(1.2, function(p)
            boulder.glow = math.max(0, 1 - p * 1.5)
            crater.glow = (1 - p) ^ 1.5
        end)
        boulder.glow, crater.glow = 0, 0
    end)
    -- it ploughs on west along the ground, the figure riding it, digging its furrow (the crater's picture for where its
    -- foot is, px by px: the furrow dug that far, the soil heaped up in front of it), soil and turf thrown up ahead of
    -- it and to the sides, slowing to a stop (as with friction)
    fx.play("skid", ax, ay, 1, 0.55)
    local spray = 0
    during(C.slide, function(p)
        local e = 1 - (1 - p) ^ 2
        local j = math.floor(C.span * (1 - e) + 0.5)
        local x, g = B[1] + j, lerp(ay, B[2], e)
        boulder.x, boulder.baseY, boulder.y = x, g, g + SLAB.sink * math.min(1, p * 2)
        SLAB.plough(crater, j)
        ride()
        figure.r = lerp(-0.1, 0.14, math.min(1, p * 2.5)) -- thrown back as it brakes
        RACE.ageGhosts(boulder)
        local speed = 1 - p
        spray = spray + frameDt
        while spray > 0.025 do
            spray = spray - 0.025
            local side = math.random() < 0.5 and -1 or 1
            fx.bit(x - 12 + fx.rand(-2, 2), g - 6 + side * fx.rand(2, 6), 2, -fx.rand(30, 90) * speed - 10,
                side * fx.rand(15, 45), fx.rand(50, 110), fx.pick(fx.SOIL), 0.7, { bounce = 0.3 })
            fx.dust(x - 10, g - 6 + side * 4, -40 * speed + fx.rand(-8, 8), side * fx.rand(4, 14), fx.rand(0.35, 0.6))
            if math.random() < 0.3 then
                fx.bit(x - 4, g - 6 + side * 8, 2, -fx.rand(10, 40) * speed, side * fx.rand(20, 50), fx.rand(60, 110),
                    { 0.36, 0.62, 0.29 }, 0.7, { bounce = 0.2 })
            end
        end
    end)
    -- at rest at the end of its furrow
    boulder.x, boulder.y, boulder.baseY = B[1], B[2] + SLAB.sink, B[2]
    boulder.noShadow, boulder.ghosts = true, nil
    SLAB.plough(crater, 0)
    fx.shake(0.4)
    fx.play("land", B[1], B[2], 0.6, 0.9)
    for k = -2, 2 do
        fx.dust(B[1] - 14, B[2] - 6 + k * 3, -fx.rand(20, 40), k * 6, fx.rand(0.45, 0.7), 1)
    end
    addBlock(B[1] - 12, B[2] - 6, 24, 6)
    -- the figure stands on it a moment, and steps off
    wait(0.45)
    figure.face = "kane"
    local fx0, fy0, fz0 = figure.x, figure.y, figure.z
    figure.noShadow = false
    during(0.3, function(p)
        figure.x, figure.y = lerp(fx0, FIGURE_STAND[1], p), lerp(fy0, FIGURE_STAND[2], p)
        figure.z = lerp(fz0, 0, p) + 6 * math.sin(math.pi * p)
        figure.r = lerp(0.14, 0, p)
    end)
    figure.z, figure.r = 0, 0
    fx.dust(FIGURE_STAND[1], FIGURE_STAND[2], 0, 0, 0.4)
end

-- He makes for the stairs: it sees it. It kneels and puts its hands on the ground, the ground shakes (he hardly dares
-- to move), a crack lit with the power runs over the ground from it to the pine, the ground there glows, and a stone
-- spike bursts up out of it into the trunk: the pine falls over the stairs' head before he is there. It stands up.
-- (instant: all of it done, for a retry)
local function spikePine(instant)
    local spike = SPIKE.actor
    local fx0, fy0 = figure.x, figure.y -- it stamps where it stands (instant, for a retry: where it stepped off)
    if instant then
        fx0, fy0 = FIGURE_STAND[1], FIGURE_STAND[2]
    end
    SPIKE.started = true
    local cells, len = crackCells(fx0, fy0 + 1, SPIKE.at[1] + 2, SPIKE.at[2] - 1)
    SPIKE.crack = { cells = cells, shown = 0, glow = 1, pool = 0, torn = false }
    local c = SPIKE.crack
    local function burst()
        spike.hidden, spike.up = false, 1
        c.torn, c.pool = true, 0
        addBlock(SPIKE.at[1] - 8, SPIKE.at[2] - 4, 14, 6)
    end
    SPIKE.done = instant
    if instant then
        c.shown, c.glow = len, 0
        burst()
        return
    end
    -- it drops to its knees and its hands slap down on the ground: a ring, and the ground starts to shake
    figure.flash = 0.12
    during(0.1, function(p) figure.z = 2 * math.sin(p * math.pi) end)
    figure.z, figure.kneel = 0, true
    fx.shake(0.5)
    fx.ring(fx0, fy0, 3, 26, 0.5, 0.3, GLOW, 0.9)
    for side = -1, 1, 2 do
        fx.dust(fx0 + side * 11, fy0, side * 20, 0, 0.45)
    end
    fx.play("land", fx0, fy0, 0.7, 0.6)
    fx.play("rip", fx0, fy0, 0.9, 0.55)
    -- he hardly dares to move while the ground shakes: slowly, no running
    player.fear = { slow = SPIKE.nerves }
    spawn(function()
        local kick = 0
        while not SPIKE.done do
            fx.shake(SPIKE.rumble)
            kick = kick - frameDt
            if kick <= 0 then
                -- the ground under his feet trembles too: grit hops
                kick = 0.07
                local kx, ky = kane()
                fx.bit(kx + fx.rand(-10, 10), ky + fx.rand(-3, 4), 0, fx.rand(-6, 6), fx.rand(-3, 3), fx.rand(25, 50),
                    fx.pick(fx.PEBBLES), 0.35)
            end
            coroutine.yield()
        end
        wait(0.25)
        if player.fear and not player.fear.face then
            player.fear = nil
        end
    end)
    -- the crack runs to the pine, the ground splitting with dust and hopping crumbs at its tip
    local puff = 0
    while c.shown < len do
        c.shown = math.min(len, c.shown + SPIKE.speed * frameDt)
        puff = puff - frameDt
        if puff <= 0 then
            puff = 0.05
            local tip = cells[1]
            for _, q in ipairs(cells) do
                if q.d <= c.shown then tip = q end
            end
            fx.dust(tip.x, tip.y, fx.rand(-8, 8), fx.rand(-4, 4), 0.35)
            fx.bit(tip.x, tip.y, 0, fx.rand(-15, 15), fx.rand(-8, 8), fx.rand(40, 80), fx.pick(fx.SOIL), 0.5)
        end
        coroutine.yield()
    end
    -- the ground there glows and trembles
    fx.play("charge", SPIKE.at[1], SPIKE.at[2], 0.8, 1.3)
    fx.ring(SPIKE.at[1], SPIKE.at[2], 18, 4, 0.6, SPIKE.glow, GLOW, 0.8)
    during(SPIKE.glow, function(p)
        c.pool = p
        if math.random() < 0.4 then
            fx.bit(SPIKE.at[1] + fx.rand(-9, 9), SPIKE.at[2] + fx.rand(-4, 4), 0, 0, 0, fx.rand(30, 60),
                fx.pick(fx.PEBBLES), 0.4)
        end
    end)
    -- it bursts up: the ground tears open, its tip strikes the trunk
    burst()
    spike.glow, spike.up = 1, 0
    fx.play("launch", SPIKE.at[1], SPIKE.at[2], 0.9, 0.9)
    fx.play("land", SPIKE.at[1], SPIKE.at[2], 1, 0.7)
    fx.shake(0.7)
    fx.ring(SPIKE.at[1], SPIKE.at[2], 6, 40, 0.55, 0.35, GLOW, 1)
    for k = 1, 10 do
        local a = k / 10 * math.pi * 2
        fx.dust(SPIKE.at[1] + math.cos(a) * 9, SPIKE.at[2] + math.sin(a) * 5, math.cos(a) * fx.rand(20, 40),
            math.sin(a) * fx.rand(8, 16), fx.rand(0.5, 0.8), 1)
        fx.bit(SPIKE.at[1] + math.cos(a) * 6, SPIKE.at[2] + math.sin(a) * 3, 2, math.cos(a) * fx.rand(30, 60),
            math.sin(a) * fx.rand(15, 30), fx.rand(60, 120), fx.pick(fx.SOIL), 0.8, { bounce = 0.3 })
    end
    during(SPIKE.rise, function(p)
        spike.up = 1 - (1 - p) ^ 2
    end)
    spike.up = 1
    -- the strike
    hitStop(0.08)
    fx.play("wood", SPIKE.tip[1], SPIKE.tip[2], 1, 0.75)
    fx.play("stone", SPIKE.tip[1], SPIKE.tip[2], 0.9, 0.8)
    fx.chips(SPIKE.tip[1] - 2, SPIKE.tip[2] + 31, 31, 8, -1, -0.3, 80)
    fx.star(SPIKE.tip[1] - 2, SPIKE.tip[2])
    fellPine(false)
    SPIKE.done, SPIKE.wasDown = true, true -- (a retry on the summit keeps it down)
    figure.kneel = false -- it stands up again
    -- the power leaves it and the crack
    spawn(function()
        during(0.9, function(p)
            spike.glow, c.glow = 1 - p, 1 - p
        end)
        spike.glow, c.glow = 0, 0
    end)
end

-- it walks after Kane, on the way he went: a catch goes back to stagePath
local function startPursuit(delay)
    phase = "pursuit"
    retry = stagePath
    race.fv, race.ki, race.scan = 0, #race.trail, 0
    race.wait = delay or 0
    race.mode = "follow"
    race.walls, race.wallBusy, race.pseg, race.kvx, race.kvy, race.lk = 0, false, 1, 0, 0, nil
    race.kneel = false
end

-- ------------------------------------------------------------------ the walls of rock on the footpath
local knockDown

-- one stone of a wall, under the ground yet: x, y the middle of its foot, v its picture (1-6), (nx, ny) along the
-- wall; up (0-1: how far it is out of the ground), glow (its power), torn (0-1: the ground torn open round it)
function WALL.piece(x, y, v, nx, ny)
    local q = { x = x, y = y, baseY = y, v = v, up = 0, glow = 1, hidden = true }
    -- its box: 8 px along the wall, about as much across it (the feet's depth of the view: 6 across an east-west one)
    local hw, hh = 4 * math.abs(nx) + 4 * math.abs(ny), 4 * math.abs(ny) + 3 * math.abs(nx)
    q.box = { x - hw, y - hh, hw * 2, hh * 2 }
    q.draw = WALL.drawPiece
    objectsManager.actors[#objectsManager.actors + 1] = q
    return q
end

-- a stone, sorted with Kane by its foot: coming up, only what is above the ground's line in front of its foot shows
function WALL.drawPiece(self)
    if self.up <= 0 then
        return
    end
    local x, y = self.x - 16, self.y - 32 + math.floor((1 - self.up) * WALL.depth + 0.5)
    local stencil = self.up < 1
    if stencil then
        love.graphics.setShader()
        love.graphics.stencil(function()
            love.graphics.rectangle("fill", self.x - 20, self.y + 6 - 60, 40, 60)
        end, "replace", 1)
        love.graphics.setStencilTest("greater", 0)
        require("src/gameplay/focusview").resume()
    end
    local quads = WALL.quads[self.v]
    if self.glow > 0 then
        -- held by the power: its outline and a little sheen, and its cracks lit
        rockthrow.drawGlowing(WALL.image, quads[0], x, y, self.glow * 0.6)
        love.graphics.setShader()
        love.graphics.setBlendMode("add")
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], self.glow)
        love.graphics.draw(WALL.image, quads[1], x, y)
        love.graphics.setBlendMode("alpha")
        require("src/gameplay/focusview").resume()
    else
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(WALL.image, quads[0], x, y)
    end
    if stencil then
        love.graphics.setStencilTest()
    end
    love.graphics.setColor(1, 1, 1, 1)
end

-- the line a wall will come up along: a pixel every px from its first stone to its last, wavering a pixel now and then
-- (across the wall: along (ux, uy))
function WALL.line(spots, ux, uy)
    local a, b = spots[1], spots[#spots]
    local len = math.max(1, math.ceil(dist(a[1], a[2], b[1], b[2])))
    local cells, wob = {}, 0
    for k = 0, len do
        if k % 5 == 0 then
            wob = math.max(-1, math.min(1, wob + math.random(-1, 1)))
        end
        local t = k / len
        cells[#cells + 1] = { x = math.floor(lerp(a[1], b[1], t) + ux * wob + 0.5),
            y = math.floor(lerp(a[2], b[2], t) + uy * wob + 0.5) }
    end
    return cells
end

-- Where wall n goes: across his way where he will be when it is up, at the pace he goes now (standing: across the path
-- ahead of him), its open end WALL.near px past his line on his right or left (WALL.gaps[n], else the other side). Each
-- stone on his level's ground, clear of anything solid and of the figure; the stones across his line must all be
-- there, and there must be room for him past the open end. Nil when there is no room for it.
function WALL.place(n)
    local kx, ky = kane()
    local level = cliffs.levelAt(kx, ky)
    local vx, vy = race.kvx, race.kvy
    local sp = math.sqrt(vx * vx + vy * vy)
    local ux, uy
    if sp > 20 then
        ux, uy = vx / sp, vy / sp
    else
        local _, seg = project(WALL.segs, kx, ky, race.pseg)
        local s = WALL.segs[seg]
        ux, uy = (s.b[1] - s.a[1]) / s.len, (s.b[2] - s.a[2]) / s.len
    end
    local ahead = math.max(WALL.ahead, sp * (WALL.tell + WALL.rise + 0.1))
    local cx, cy = kx + ux * ahead, ky + uy * ahead
    local function free(x, y, w, h)
        local _, len = world:queryRect(x, y, w, h, mapSolid)
        return len == 0 and cliffs.levelAt(x + w / 2, y + h / 2) == level
    end
    for _, side in ipairs({ WALL.gaps[n], -WALL.gaps[n] }) do
        local nx, ny = -uy * side, ux * side -- from its closed end to its open one
        local ok, spots = true, {}
        for d = -(WALL.len - WALL.near), WALL.near, WALL.step do
            local x, y = cx + nx * d, cy + ny * d
            if free(x - 4, y - 4, 8, 6) and cliffs.levelAt(x, y + 5) == level
                and dist(x, y, figure.x, figure.y) > 22 then
                spots[#spots + 1] = { x, y }
            elseif math.abs(d) <= 8 then
                ok = false
            end
        end
        local ex, ey = cx + nx * (WALL.near + 14), cy + ny * (WALL.near + 14)
        if ok and #spots >= 4 and free(ex - 7, ey - 3, 14, 6) then
            return { cx = cx, cy = cy, ux = ux, uy = uy, nx = nx, ny = ny, spots = spots }
        end
    end
end

-- a stone is solid (from halfway up): if he stands where it comes up, it throws him down, back the way he came
function WALL.solid(q, w)
    local b = q.box
    if phase == "pursuit" and player.x < b[1] + b[3] and player.x + 12 > b[1] and player.y < b[2] + b[4]
        and player.y + 2 > b[2] then
        knockDown(-w.ux, -w.uy)
    end
    q.item = addBlock(b[1], b[2], b[3], b[4], true)
end

-- one stone bursting up out of the ground (fast, a little past its height, and back)
function WALL.risePiece(q, w)
    if q.sunk then
        return
    end
    q.hidden = false
    fx.dust(q.x, q.y + 1, fx.rand(-10, 10), fx.rand(-4, 4), fx.rand(0.35, 0.55))
    fx.bit(q.x + fx.rand(-3, 3), q.y, 2, fx.rand(-25, 25), fx.rand(-10, 10), fx.rand(50, 100), fx.pick(fx.SOIL), 0.6,
        { bounce = 0.3 })
    during(WALL.rise, function(p)
        if q.sunk then
            return
        end
        q.up = 1 + 2.2 * (p - 1) ^ 3 + 1.2 * (p - 1) ^ 2
        q.torn = math.max(q.torn or 0, p)
        if not q.item and p >= 0.4 then
            WALL.solid(q, w)
        end
    end)
    if not q.sunk then
        q.up = 1
    end
end

-- Wall n: the line lights up where it will be, then it comes up across his way, from its closed end to its open one
function WALL.raise(n)
    local spot = WALL.place(n)
    if not spot then
        race.wallBusy = false
        return
    end
    local w = { pieces = {}, cells = WALL.line(spot.spots, spot.ux, spot.uy), line = 0, ux = spot.ux, uy = spot.uy }
    for i, s in ipairs(spot.spots) do
        w.pieces[i] = WALL.piece(s[1], s[2], (n * 3 + i) % #WALL.quads + 1, spot.nx, spot.ny)
    end
    WALL.list[#WALL.list + 1] = w
    fx.play("rip", spot.cx, spot.cy, 0.55, 0.95)
    during(WALL.tell, function(p)
        w.line = math.min(1, 0.4 + p)
        if math.random() < 0.45 then -- grit hopping along it
            local q = w.pieces[math.random(#w.pieces)]
            fx.bit(q.x + fx.rand(-3, 3), q.y + fx.rand(-2, 2), 0, fx.rand(-6, 6), fx.rand(-3, 3), fx.rand(20, 45),
                fx.pick(fx.PEBBLES), 0.35)
        end
    end)
    fx.play("launch", spot.cx, spot.cy, 0.7, 1.2)
    fx.play("stone", spot.cx, spot.cy, 0.8, 0.85)
    fx.shake(0.45)
    for i, q in ipairs(w.pieces) do
        spawn(function()
            wait((i - 1) * WALL.zip)
            WALL.risePiece(q, w)
        end)
    end
    wait(#w.pieces * WALL.zip + WALL.rise)
    race.wallBusy = false
    -- the power goes out of it
    during(0.6, function(p)
        w.line = 1 - p
        for _, q in ipairs(w.pieces) do
            q.glow = math.min(q.glow, 1 - p)
        end
    end)
end

-- The far stairs: two walls close in over their head from both sides, the last stone (in the middle) T s on. T is
-- worked out from his pace when it starts, so that at that pace he gets there just before the gap is too narrow for
-- him (three of its four steps in); standing about, he has to run for it.
function WALL.close()
    local G = WALL.gate
    local kx, ky = kane()
    local sp = math.sqrt(race.kvx ^ 2 + (race.kvy / 0.8) ^ 2)
    local d = math.sqrt((kx - G.x) ^ 2 + ((ky - G.y) / 0.8) ^ 2)
    local T = math.max(0.8, math.min(2.2, (d / math.max(60, sp) + 0.15) * 4 / 3))
    local spots = {}
    for x = G.x0, G.x1, WALL.step do
        spots[#spots + 1] = { x, G.y }
    end
    local w = { pieces = {}, cells = WALL.line(spots, 0, 1), line = 1, ux = 0, uy = 1 }
    for i, s in ipairs(spots) do
        w.pieces[i] = WALL.piece(s[1], s[2], (i * 5) % #WALL.quads + 1, 1, 0)
    end
    WALL.list[#WALL.list + 1] = w
    G.T = T
    fx.play("rip", G.x, G.y, 0.7, 0.85)
    fx.play("launch", G.x, G.y, 0.7, 1.1)
    local n = #w.pieces
    for i, q in ipairs(w.pieces) do
        local k = math.min(i - 1, n - i) -- 0 at both ends, the most in the middle
        spawn(function()
            wait(T * k / math.floor(n / 2))
            WALL.risePiece(q, w)
        end)
    end
    wait(T + WALL.rise)
    G.shut = true
    fx.play("stone", G.x, G.y, 0.9, 0.75)
    fx.shake(0.35)
    during(0.6, function(p)
        w.line = 1 - p
        for _, q in ipairs(w.pieces) do
            q.glow = math.min(q.glow, 1 - p)
        end
    end)
end

-- the far stairs' head shut at once (a retry on the second ledge, below them)
function WALL.shutGate()
    local G = WALL.gate
    local spots = {}
    for x = G.x0, G.x1, WALL.step do
        spots[#spots + 1] = { x, G.y }
    end
    local w = { pieces = {}, cells = WALL.line(spots, 0, 1), line = 0, ux = 0, uy = 1 }
    for i, s in ipairs(spots) do
        local q = WALL.piece(s[1], s[2], (i * 5) % #WALL.quads + 1, 1, 0)
        q.hidden, q.up, q.glow, q.torn = false, 1, 0, 1
        q.item = addBlock(q.box[1], q.box[2], q.box[3], q.box[4], true)
        w.pieces[i] = q
    end
    WALL.list[#WALL.list + 1] = w
    WALL.closing, G.shut = true, true
end

-- a stone goes: it sinks back into the ground (or, `smash`: it shatters)
function WALL.drop(q, smash)
    q.sunk = true
    if q.item and world:hasItem(q.item) then
        world:remove(q.item)
    end
    if q.hidden then
        return -- (not up yet: it stays down)
    end
    if smash then
        q.hidden = true
        fx.chips(q.x, q.y, 8, 8, 0, -1, 90)
        fx.dust(q.x, q.y, fx.rand(-20, 20), fx.rand(-8, 8), 0.5, 1)
        return
    end
    fx.dust(q.x, q.y + 1, fx.rand(-8, 8), fx.rand(-3, 3), 0.45)
    spawn(function()
        local u0 = q.up
        during(0.22, function(p)
            q.up = u0 * (1 - p)
        end)
        q.hidden = true
    end)
end

-- it walks through its own walls: the stones in its way sink back into the ground for it
function WALL.sinkNear(x, y)
    for _, w in ipairs(WALL.list) do
        for _, q in ipairs(w.pieces) do
            if not q.sunk and (q.x - x) ^ 2 + ((q.y - y) / 0.8) ^ 2 < WALL.part * WALL.part then
                if not q.hidden and not w.sank then
                    w.sank = true
                    fx.play("skid", q.x, q.y, 0.45, 0.7)
                end
                WALL.drop(q, false)
            end
        end
    end
end

-- riding at him it smashes through them
function WALL.shatterNear(x, y)
    for _, w in ipairs(WALL.list) do
        for _, q in ipairs(w.pieces) do
            if not q.sunk and (q.x - x) ^ 2 + ((q.y - y) / 0.8) ^ 2 < 18 * 18 then
                WALL.drop(q, true)
            end
        end
    end
end

-- a wall came up under him: he is thrown down, and it goes for him (the slam)
knockDown = function(dx, dy)
    local function bumpFilter(_, other)
        return mapSolid(other) and "slide" or nil
    end
    phase = "downed"
    takeControl()
    danger = 1
    hitStop(0.07)
    local kx, ky = kane()
    fx.shake(0.8)
    fx.play("soft", kx, ky, 1, 0.75)
    fx.star(kx, ky - 22)
    lie()
    spawn(function()
        local ax, ay = player.x, player.y
        local tx, ty = ax + dx * WALL.knock, ay + dy * WALL.knock * 0.8
        local puff = 0
        during(0.35, function(p)
            local e = 1 - (1 - p) ^ 2
            local nx, ny = world:move(player, lerp(ax, tx, e), lerp(ay, ty, e), bumpFilter)
            player.x, player.y = nx, ny
            puff = puff - frameDt
            if puff <= 0 then
                puff = 0.08
                local x, y = kane()
                fx.dust(x, y, -dx * 10, -dy * 6, 0.35)
            end
        end)
        fx.play("skid", player.x + 6, player.y + 1, 0.6, 1.1)
    end)
    spawn(function()
        wait(0.3)
        slam()
    end)
end

local function updatePursuit(dt)
    local kx, ky = kane()
    recordTrail(kx, ky)
    if race.wait > 0 then
        race.wait = race.wait - dt
    elseif race.kneel then
        figure.z = 0 -- on its knees: it doesn't walk
    else
        local v = figureSpeed(FOLLOW_SPEED, gap(figure, kx, ky), dt)
        local tx, ty = chaseTarget(kx, ky, v)
        moveTowards(figure, tx, ty, v, dt, true)
        figure.z = math.abs(math.sin(clock * 6)) * 0.9 -- walking, not running
        WALL.sinkNear(figure.x, figure.y)
    end
    local d = dist(kx, ky, figure.x, figure.y)
    if phase == "pursuit" then
        -- his speed (smoothed), and the walls: one at a time, when he gets to WALL.at along the footpath
        if race.lk and dt > 0 then
            local a = math.min(1, dt * 20)
            race.kvx = lerp(race.kvx, (kx - race.lk[1]) / dt, a)
            race.kvy = lerp(race.kvy, (ky - race.lk[2]) / dt, a)
        end
        race.lk = { kx, ky }
        local p, seg = project(WALL.segs, kx, ky, race.pseg)
        race.pseg = seg
        if not race.wallBusy and not race.kneel and race.walls < #WALL.at and p >= WALL.at[race.walls + 1] then
            race.walls = race.walls + 1
            race.wallBusy = true
            local n = race.walls
            spawn(function() WALL.raise(n) end)
        end
        -- near the summit's straight stairs (or onto the footpath's first stretch): it brings the pine down, at once
        if not SPIKE.started and (dist(kx, (ky - SPIKE.head[2]) / 0.8 + SPIKE.head[2], SPIKE.head[1], SPIKE.head[2])
                < SPIKE.near or (kx < SPIKE.head[1] + 20 and kx > SPIKE.cut and ky > SPIKE.path)) then
            race.kneel = true
            spawn(function()
                spikePine(false)
                race.kneel, race.wait, race.fv = false, 0.15, 0 -- it turns to him again
            end)
        end
        -- the far stairs: their head closes as he comes
        local G = WALL.gate
        if not WALL.closing and ky < G.y and math.sqrt((kx - G.x) ^ 2 + ((ky - G.y) / 0.8) ^ 2) < G.near then
            WALL.closing = true
            spawn(WALL.close)
        end
        danger = math.max(0, math.min(1, (FOLLOW_DANGER - d) / 60))
        if d < CATCH then
            caught()
            return
        end
        if kx > G.x0 + 12 and kx < G.x1 - 12 and ky > G.below then
            part.startLedge() -- down the old stairs: the fight on the rim
        elseif G.shut and ky < G.y then
            slam() -- shut, with him on this side of it
            return
        end
    end
    if race.kneel then
        look((kx + TREE_FOOT[1] - 40) / 2, (ky + TREE_FOOT[2] + 30) / 2 - 10, 5, 1) -- him and the stairs
    else
        local w = math.max(0, 1 - d / 300) * 0.3
        look(kx + (figure.x - kx) * w, ky - 10 + (figure.y - ky) * w, 6, 1)
    end
end

-- the script from the cut on (Kane has control all the way: the player can walk while it happens)
local function overTheBridge()
    phase = "cut"
    SPIKE.wasDown = false
    addBlock(RIM_BLOCK[1], RIM_BLOCK[2], RIM_BLOCK[3], RIM_BLOCK[4]) -- no going back onto it now
    -- he is too frightened to run: he backs away slowly, his eyes on the gorge, then on it
    player.fear = { slow = FEAR, face = function()
        if phase == "cut" then
            return master.x + 20, master.y
        elseif phase == "rise" then
            return RISE[1], RISE[2]
        end
        return figure.x, figure.y
    end }
    master.face = "right" -- (the bridge)
    walk(master, { MASTER_CUT }, 110)
    local kx = kane()
    look((kx + BRIDGE.x + 60) / 2, 196, 4, 1.25)
    -- the sword out and up, and down across the ropes
    master.sword = { a = -0.6 }
    during(0.22, function(p)
        master.sword.a = lerp(-0.6, -1.6, p)
        master.r = lerp(0, -0.12, p)
    end)
    wait(0.12)
    fx.play("launch", MASTER_CUT[1] + 12, MASTER_CUT[2], 0.35, 1.9) -- the swing
    during(0.07, function(p)
        master.sword.a = lerp(-1.6, 1.0, p)
        master.r = lerp(-0.12, 0.22, p)
    end)
    master.sword.slash = 0
    hitStop(0.05)
    fx.play("plank", BRIDGE.x + 12, 192, 0.9, 1.4) -- the ropes snap
    for _, ry in ipairs({ 176, 208 }) do
        for _ = 1, 4 do
            fx.bit(BRIDGE.x + 14, ry, 8, fx.rand(10, 50), fx.rand(-10, 10), fx.rand(20, 60),
                fx.pick({ { 0.62, 0.50, 0.33 }, { 0.48, 0.38, 0.25 } }), 0.6)
        end
    end
    cutBridge(false)
    -- the camera: him and the gorge while he is near it; it keeps him in view if he walks on. While it comes up (and
    -- floats there) it looks lower, at the water where it rises (wy), so what comes up under the surface is seen
    spawn(function()
        while phase == "cut" or phase == "rise" or phase == "carry" do
            local x, y = kane()
            local w = math.max(0, math.min(1, (x - 900) / 260)) * 0.5
            local tx, ty, wy = RISE[1], 205, nil
            if phase == "carry" and CARRY.diving then
                tx, ty = CARRY.at[1] - 24, CARRY.at[2] - 30 -- where it comes down, on the master, and ploughs on
                w = math.max(0, 1 - dist(x, y, tx, ty) / 300) * 0.5
            elseif phase ~= "cut" then -- (and up with it as it rises out of the water and winds up)
                ty, wy = RISE[2] - 20 - math.max(0, boulder.z) * 0.9, 0.6
            end
            look(lerp(x, tx, w), lerp(y - 8, ty, wy or w), 3, lerp(1, 1.15, w * 2))
            coroutine.yield()
        end
    end)
    spawn(function()
        local s = 0
        while master.sword and master.sword.slash do
            master.sword.slash = master.sword.slash + frameDt
            s = s + frameDt
            if s > 0.9 then
                break
            end
            coroutine.yield()
        end
        during(0.2, function(p) master.r = lerp(0.22, 0, p) end)
        master.sword = nil
        walk(master, { MASTER_GUARD }, 60) -- on guard by the road's south edge, between Kane and the gorge
    end)
    wait(0.7)
    say(master, "Go!", { hold = 0.8 })
    -- it comes up out of the river, on a boulder, as if nothing had touched it
    phase = "rise"
    wait(0.3)
    rise()
    wait(0.5)
    kx = kane()
    if kx > GO_AGAIN_X then
        -- still watching
        say(master, "GO!", { big = true, cps = 99, hold = 0.9 })
    end
    -- it drops the rocks and drives the boulder down by the master, on him, and steps off
    phase = "carry"
    carry()
    player.fear = nil -- he can move again
    -- it walks after him: walls of rock as he goes west, the pine if he makes for the stairs
    startPursuit(0.3)
end

-- the master follows Kane over the bridge, a little behind him on the way he went
local function updateBridge(dt)
    local kx, ky = kane()
    local trail = race.trail
    local last = trail[#trail]
    if not last or dist(last[1], last[2], kx, ky) >= 2 then
        trail[#trail + 1] = { kx, ky }
    end
    -- the point on his trail 26 px behind him
    local tx, ty, back = kx, ky, 0
    for i = #trail, 2, -1 do
        back = back + dist(trail[i][1], trail[i][2], trail[i - 1][1], trail[i - 1][2])
        tx, ty = trail[i - 1][1], trail[i - 1][2]
        if back >= 26 then
            break
        end
    end
    if back < 26 then
        tx, ty = master.x, master.y -- (Kane has only just set off: he waits, or he would walk right into him)
    end
    local d = dist(master.x, master.y, tx, ty)
    if d > 0.5 then
        -- he runs when Kane gets away from him (Kane sprints 150): up to 180 px/s, so he is never left behind and the
        -- cut comes while Kane is still by the bridge
        local step = math.min(d, math.min(180, 115 + math.max(0, d - 4) * 4) * dt)
        master.x, master.y = master.x + (tx - master.x) / d * step, master.y + (ty - master.y) / d * step
        master.z = math.abs(math.sin(clock * 12)) * 1
    else
        master.z = 0
    end
    -- over: once he is off it, west of the master, the master cuts it behind them
    if master.x < CUT_AT and kx < master.x - 4 then
        phase = "cut"
        master.z = 0
        spawn(overTheBridge)
    end
end

-- ------------------------------------------------------------------ the scene
-- "RUN!": the stage as it is right after the east wall burst, at once (a retry, or shift + F1)
stageRun = function()
    resetTasks()
    line, caption = nil, nil
    reloadMap()
    local entry = objectsManager.takeRock(BOULDER[1], BOULDER[2], 30)
    if entry then
        rockthrow.place(entry, THROW_AT[1] - (entry.box.x + entry.box.w / 2), THROW_AT[2] - (entry.box.y + entry.box.h / 2))
    end
    wallbreak.burst(EAST_HOLE, -1, 0, { instant = true })
    master.x, master.y, master.r = MASTER_HIT[1], MASTER_HIT[2], -1.5
    figure.hidden, figure.x, figure.y, figure.alpha, figure.r = false, FIGURE_IN[1], FIGURE_IN[2], 1, 0
    eyes = 1
    takeControl()
    kaneAt(KANE_COVER[1], KANE_COVER[2])
    kaneAnim("idle", "right")
    cut(KANE_COVER[1] - 10, KANE_COVER[2] - 14)
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    danger, dangerShown = 0, 0
    say(master, "RUN!", { big = true, cps = 99, hold = 1.0 })
    retry = stageRun
    startRace()
end

-- The summit after the boulder came down (a catch on the summit starts here again): the bridge cut, the boulder in its
-- crater by the road, the master thrown back, the figure on the road, Kane on the summit road; the pine over the
-- stairs and the spike by the stump if it fell before (or from alt + shift + F1)
stagePath = function()
    resetTasks()
    line, caption = nil, nil
    reloadMap()
    cutBridge(true)
    restBoulder(BOULDER_LAND[1], BOULDER_LAND[2])
    SLAB.crater(BOULDER_LAND[1], BOULDER_LAND[2])
    SLAB.smash("sign", 1168, 240, true)
    if SPIKE.wasDown then
        fellPine(true)
        spikePine(true)
    end
    master.x, master.y, master.r, master.z = MASTER_PUSHED[1], MASTER_PUSHED[2], -1.5, 0
    figure.hidden, figure.x, figure.y, figure.z, figure.alpha, figure.r = false, FIGURE_STAND[1], FIGURE_STAND[2], 0, 1, 0
    figure.noShadow = false
    eyes = 1
    takeControl()
    kaneAt(KANE_PATH[1], KANE_PATH[2])
    kaneAnim("idle", "down")
    cut(KANE_PATH[1], KANE_PATH[2] + 20)
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    danger, dangerShown = 0, 0
    giveControl()
    say(master, "GO!", { big = true, cps = 99, hold = 0.9 })
    race = { trail = { { KANE_PATH[1], KANE_PATH[2] } }, ki = 1, scan = 0, fv = 0, t = 0 }
    startPursuit(0.8)
end

-- Right after the dropkick (alt + F1): Kane on the road beside the west wall at the turn to the bridge, the master
-- behind him, the figure gone into the river
function part.stageBridge()
    resetTasks()
    line, caption = nil, nil
    reloadMap()
    wallbreak.burst(EAST_HOLE, -1, 0, { instant = true })
    wallbreak.burst({ { 104, 17 }, { 104, 18 } }, -1, 0, { instant = true })
    master.x, master.y, master.r = 1612, 286, 0
    figure.hidden = true
    takeControl()
    kaneAt(1624, 262)
    kaneAnim("idle", "up")
    cut(1624, 250)
    playerCamera.focus = nil
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    danger, dangerShown = 0, 0
    race = { trail = { { 1624, 262 } }, ki = 1, scan = 0, fv = 0, t = 0 }
    phase = "bridge"
    retry = stagePath
    SPIKE.wasDown = false
    giveControl()
end

-- ------------------------------------------------------------------ after the far stairs: the fight on the rim
-- (see LEDGE at the top) his way from where he is: how far he is from the road (the normal path), up and down counting
-- 1 / 0.8
function LEDGE.toRoad(kx, ky)
    local R = LEDGE.road
    local dx = math.max(R.x0 - kx, 0, kx - R.x1)
    local dy = math.max(R.y0 - ky, 0, ky - R.y1)
    return math.sqrt(dx * dx + (dy / 0.8) ^ 2)
end

-- how long he still needs to the next stairs at his frightened pace (LEDGE.walk: across, up and down), from where he is
function LEDGE.left(kx, ky)
    local R = LEDGE.road
    local w = LEDGE.walk
    return LEDGE.toRoad(kx, ky) * 0.8 / w[1] + math.max(0, LEDGE.endY - math.max(ky, R.y0 + 55)) / w[2]
end

-- the master's sword swings from angle a0 to a1 in t s (fast at first), its white arc following the blade
function LEDGE.swing(a0, a1, t)
    local s = { a = a0, arc0 = a0, arcA = 1 }
    master.sword = s
    fx.play("launch", master.x, master.y, 0.3, 1.9) -- the swing (as when he cut the bridge)
    during(t, function(p)
        s.a = lerp(a0, a1, 1 - (1 - p) ^ 2)
    end)
    spawn(function()
        during(0.18, function(p)
            s.arcA = 1 - p
        end)
    end)
end

-- someone runs to (x, y), picking up speed (accel px/s^2, up to top), slowing down at the end unless `through`;
-- `stop` () -> true stops him on the way. His steps bob him.
function LEDGE.run(a, x, y, top, accel, through, stop)
    local v = a.v or 0
    while gap(a, x, y) > 0.5 and not (stop and stop()) do
        local d = gap(a, x, y)
        v = math.min(top, v + accel * frameDt)
        if not through then
            v = math.min(v, d * 10)
        end
        moveTowards(a, x, y, math.max(v, 20), frameDt, false)
        a.z = math.abs(math.sin(clock * 14)) * math.min(1.2, v / 80)
        coroutine.yield()
    end
    a.v = through and v or 0
    a.z = 0
end

-- the stone the master throws: a small stone as the map has them (rocks_parts.png row 0, column 6, the flat slab,
-- 9 px; a few pixels of his own were too small to see), plain (no glow: he has no power), its shadow on the ground
-- under it while it flies
function LEDGE.pebble()
    local p = makeBoulder(MATES.quads[6], 4, true)
    p.hidden = false
    objectsManager.actors[#objectsManager.actors + 1] = p
    return p
end

-- a stone it lifts out of the ground (a medium rock or a small stone from rocks_parts.png, column col; rx its shadow's
-- half width): its hollow stays; it hangs glowing. half: -1 / 1, only its west / east half shows (a stone he cut in two)
function LEDGE.stone(col, x, y, half, rx)
    local s = makeBoulder(MATES.quads[col], rx or 4, true)
    s.x, s.y, s.z, s.baseY, s.hidden, s.glow, s.ghosts, s.alone = x, y, 0, y, false, 1, {}, true
    if half then
        local body = s.body
        function s.body(self, tint)
            love.graphics.setShader()
            love.graphics.stencil(function()
                local cx = math.floor(self.x + 0.5)
                love.graphics.rectangle("fill", half < 0 and cx - 30 or cx, self.y - self.z - 60, 30, 80)
            end, "replace", 1)
            love.graphics.setStencilTest("greater", 0)
            require("src/gameplay/focusview").resume()
            body(self, tint)
            love.graphics.setStencilTest()
        end
    end
    objectsManager.actors[#objectsManager.actors + 1] = s
    return s
end

-- a stone flies straight from where it is to (tx, ty) at height tz, at v px/s, cyan afterimages behind it; `stop` (s)
-- -> true stops it on the way (and fly returns true)
function LEDGE.fly(s, tx, ty, tz, v, stop)
    local x0, y0, z0 = s.x, s.y, s.z
    local T, t, travelled, lastGhost = math.max(0.02, dist(x0, y0, tx, ty) / v), 0, 0, 0
    while t < T do
        t = math.min(T, t + frameDt)
        local p = t / T
        local px, py = s.x, s.y
        s.x, s.y, s.z = lerp(x0, tx, p), lerp(y0, ty, p), lerp(z0, tz, p)
        s.baseY = s.y
        RACE.ageGhosts(s)
        travelled = travelled + dist(px, py, s.x, s.y)
        if travelled - lastGhost >= 6 then
            lastGhost = travelled
            s.ghosts[#s.ghosts + 1] = { x = math.floor(s.x + 0.5), y = math.floor(s.y + 0.5), z = math.floor(s.z + 0.5),
                r = 0, age = 0 }
        end
        if stop and stop(s) then
            return true
        end
        coroutine.yield()
    end
end

-- a stone drops from where it is to the ground and lies there (a little bounce), its glow going out
function LEDGE.drop(s, vx)
    spawn(function()
        local z0, x0 = s.z, s.x
        s.ghosts = {}
        during(math.max(0.12, math.sqrt(math.max(1, z0) / 380 * 2)), function(p)
            s.z, s.x = z0 * (1 - p * p), x0 + (vx or 0) * p * 0.2
            s.glow = math.min(s.glow, 1 - p * 0.6)
        end)
        fx.play("stone", s.x, s.y, 0.35, 1.5)
        fx.dust(s.x, s.y, fx.rand(-8, 8), fx.rand(-3, 3), 0.35)
        during(0.14, function(p)
            s.z = 3 * math.sin(p * math.pi)
        end)
        s.z = 0
        during(0.4, function(p)
            s.glow = math.min(s.glow, 0.4 * (1 - p))
        end)
        s.glow = 0
    end)
end

-- a slab it raises out of the ground in front of it (a stone like the walls on the footpath)
function LEDGE.slab(x, y, v)
    local q = WALL.piece(x, y, v, 0, 1)
    local w = { pieces = { q }, cells = {}, line = 0, ux = 1, uy = 0 }
    WALL.list[#WALL.list + 1] = w
    fx.play("rip", x, y, 0.6, 1.0)
    fx.play("launch", x, y, 0.5, 1.25)
    fx.ring(x, y, 3, 16, 0.5, 0.25, GLOW, 0.8)
    spawn(function()
        WALL.risePiece(q, w)
        during(0.7, function(p)
            q.glow = math.min(q.glow, 1 - p * 0.7)
        end)
    end)
    return q
end

-- the spike of rock that bursts up under the master: the pine's spike mirrored, leaning east, out over the ledge; its
-- crater on the ground (mirrored too)
function LEDGE.spike(x, y)
    local s = { x = x, y = y, baseY = y + 6, up = 0, glow = 1, hidden = false }
    function s.draw(self)
        local bx = math.floor(self.x + 0.5)
        local y0 = self.y - 54 + math.floor((1 - self.up) * SPIKE.depth + 0.5)
        love.graphics.push()
        love.graphics.translate(bx, 0)
        love.graphics.scale(-1, 1)
        love.graphics.translate(-bx, 0)
        local stencil = self.up < 1
        if stencil then -- coming up out of the ground: nothing of it below the ground's line in front of its base
            love.graphics.setShader()
            love.graphics.stencil(function()
                love.graphics.rectangle("fill", bx - 30, self.y + 7 - 80, 60, 80)
            end, "replace", 1)
            love.graphics.setStencilTest("greater", 0)
        end
        if self.glow > 0 then
            rockthrow.drawGlowing(SPIKE.image, SPIKE.quads[0], bx - 24, y0, self.glow * 0.5)
            love.graphics.setShader()
            love.graphics.setBlendMode("add")
            love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], self.glow)
            love.graphics.draw(SPIKE.image, SPIKE.quads[1], bx - 24, y0)
            love.graphics.setBlendMode("alpha")
            require("src/gameplay/focusview").resume()
        else
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(SPIKE.image, SPIKE.quads[0], bx - 24, y0)
        end
        if stencil then
            love.graphics.setStencilTest()
        end
        love.graphics.pop()
        love.graphics.setColor(1, 1, 1, 1)
    end
    objectsManager.actors[#objectsManager.actors + 1] = s
    return s
end

-- the figure's afterimages as it leaps (cyan silhouettes, fading), drawn just behind it
function LEDGE.trail()
    local t = { baseY = 0, ghosts = {}, hidden = false }
    function t.draw(self)
        if #self.ghosts == 0 then
            return
        end
        love.graphics.setShader(silhouette)
        for _, g in ipairs(self.ghosts) do
            local a = 0.5 * (1 - g.age / SLAB.fade)
            if a > 0 then
                love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], a)
                FIGURE.ghost(g.x, g.y - g.z, g.r)
            end
        end
        love.graphics.setShader()
        require("src/gameplay/focusview").resume()
        love.graphics.setColor(1, 1, 1, 1)
    end
    objectsManager.actors[#objectsManager.actors + 1] = t
    return t
end

-- where the master comes down: in front of Kane where he will be when it lands on him (LEDGE.ahead s on at the pace he
-- goes, LEDGE.kv): ahead of him and off his way on the side away from the rim (so they fight beside his way, not on it,
-- and he is driven on towards the ledge's south edge), or beside the road on the cliff's side, a little ahead of him,
-- if he is on it; never on him, a tree or a rock
function LEDGE.landing(kx, ky)
    local R = LEDGE.road
    local vx, vy = LEDGE.kv[1], LEDGE.kv[2]
    local px, py = kx + vx * LEDGE.ahead, ky + vy * LEDGE.ahead
    local s = math.sqrt(vx * vx + vy * vy)
    local hx, hy, x, y
    if px >= R.x0 - 8 and py >= R.y0 then
        hx, hy = 0, 1
        x, y = R.x0 - 20, py + 24
    else
        hx, hy = 1, 0 -- standing: towards the road
        if s > 10 then
            hx, hy = vx / s, vy / s
        end
        local sx, sy = -hy, hx -- (to his side away from the rim)
        if sy < 0 then
            sx, sy = -sx, -sy
        end
        x, y = px + hx * 36 + sx * 44, py + hy * 36 + sy * 44
    end
    local G = LEDGE.groundBox
    local function clampIn()
        x, y = math.max(G[1], math.min(x, R.x0 - 20)), math.max(G[3], math.min(y, G[4]))
    end
    clampIn()
    for _ = 1, 5 do
        local bad = dist(x, y, px, py) < 26 or dist(x, y, kx, ky) < 26
        for _, e in ipairs(objectsManager.trees) do
            if not bad and e.baseY and e.width and math.abs(e.x + e.width / 2 - x) < 20 and math.abs(e.baseY - y) < 14 then
                bad = true
            end
        end
        if not bad then
            break
        end
        x, y = x + hx * 16, y + hy * 16
        clampIn()
    end
    return x, y
end

-- the pit it drives him into (pit.png: the ground, the rim in front of him, the glow of its cracks): the ground under
-- everything standing, the rim as a thing of its own just in front of him, solid for Kane
function LEDGE.pit(x, y)
    local bed = SLAB.addBed(x, y, { { LEDGE.pitImage, LEDGE.pitQuads[0], -48, -48 } })
    bed.a, bed.glow, bed.glowQuad = 1, 1, LEDGE.pitQuads[2]
    local lip = { x = x, y = y, baseY = y + 1, hidden = false }
    function lip.draw(self)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(LEDGE.pitImage, LEDGE.pitQuads[1], math.floor(self.x + 0.5) - 48, math.floor(self.y + 0.5) - 48)
    end
    objectsManager.actors[#objectsManager.actors + 1] = lip
    addBlock(x - 18, y - 16, 36, 13)
    -- Kane, if he stands on it: out of it first (to the side he is on)
    local kx, ky = kane()
    if math.abs(kx - x) < 24 and ky > y - 20 and ky < y + 2 then
        local dy = (ky < y - 9 and y - 22 or y + 6) - ky
        spawn(function()
            local px0, py0 = player.x, player.y
            during(0.2, function(p)
                player.x, player.y = world:move(player, px0, py0 + dy * p, function(_, other)
                    return mapSolid(other) and "slide" or nil
                end)
            end)
        end)
    end
    return bed
end

-- what the camera holds besides him: the fight (both of them, the master only while he is in it; their feet, lifted by
-- their height), or where it looks while he flies
function LEDGE.bounds()
    if LEDGE.lookAt then
        return LEDGE.lookAt[1], LEDGE.lookAt[2], LEDGE.lookAt[1], LEDGE.lookAt[2]
    end
    local x0, y0, x1, y1 = figure.x, figure.y - figure.z, figure.x, figure.y - figure.z
    if not master.hidden and not LEDGE.mOut then
        x0, x1 = math.min(x0, master.x), math.max(x1, master.x)
        y0, y1 = math.min(y0, master.y - master.z), math.max(y1, master.y - master.z)
    end
    return x0, y0, x1, y1
end

-- Kane is through the far stairs: down the old stairs onto the second ledge, the figure goes to the rim above him
function part.startLedge()
    phase = "ledge"
    retry = part.stageLedge
    LEDGE.ready, LEDGE.finaleAt, LEDGE.deadline, LEDGE.eyesOn, LEDGE.lookAt, LEDGE.crack = false, nil, nil, false, nil,
        nil
    LEDGE.kv, LEDGE.kp, LEDGE.zoom = { 0, 0 }, nil, 1
    LEDGE.marching, LEDGE.fBusy, LEDGE.mBusy, LEDGE.ground, LEDGE.mOut = false, false, false, false, false
    player.fear = { slow = LEDGE.fear } -- the mountain shakes with it: he can't run
    BLUE.sadN, BLUE.sadAt = 0, nil
    master.hidden, master.r, master.z, master.alpha, master.noShadow, master.sword = true, 0, 0, 1, false, nil
    master.x, master.y, master.v = LEDGE.masterFrom[1], LEDGE.masterFrom[2], 0
    master.face, master.watch, master.air, master.crouch, master.low = figure, false, false, false, false
    figure.kneel, figure.r, figure.z, figure.v, figure.face = false, 0, 0, 0, "kane"
    spawn(LEDGE.fight)
end

-- the line along the summit's rim they fight on (a little north of its edge: LEDGE.rimLine, straight between its
-- points)
function LEDGE.rimAt(x)
    local P = LEDGE.rimLine
    if x <= P[1][1] then
        return P[1][2]
    end
    for i = 2, #P do
        if x <= P[i][1] then
            return lerp(P[i - 1][2], P[i][2], (x - P[i - 1][1]) / (P[i][1] - P[i - 1][1]))
        end
    end
    return P[#P][2]
end

-- one frame of the fight going along the rim with Kane: the figure walks east at his pace (LEDGE.march), the master
-- gives ground ahead of it; neither while busy (LEDGE.fBusy, LEDGE.mBusy)
function LEDGE.marchStep()
    local F, M, P = figure, master, LEDGE.march
    local kx = kane()
    if not LEDGE.fBusy then
        local v = math.max(P.min, math.min(P.max, LEDGE.kv[1] + (kx + P.lead - F.x) * 1.5))
        if F.x >= P.fmax then
            v = 0
        end
        F.x = math.min(P.fmax, F.x + v * frameDt)
        F.y = F.y + (LEDGE.rimAt(F.x) - F.y) * math.min(1, frameDt * 5)
        F.z = v > 3 and math.abs(math.sin(clock * 7)) * 0.9 or 0
    end
    if not LEDGE.mBusy and not M.hidden then
        if M.x - F.x < P.gap and M.x < P.mmax then
            local v = math.min(90, math.max(20, (P.gap - (M.x - F.x)) * 4))
            M.x = math.min(P.mmax, M.x + v * frameDt)
            M.z = math.abs(math.sin(clock * 14)) * 0.6
        else
            M.z = 0
        end
        M.y = M.y + (LEDGE.rimAt(M.x) - M.y) * math.min(1, frameDt * 4)
    end
end

-- on the ground: the way from the figure to the master (the way he is driven), and a point kept on the ledge
function LEDGE.away()
    local dx, dy = master.x - figure.x, master.y - figure.y
    local l = math.max(1, math.sqrt(dx * dx + dy * dy))
    return dx / l, dy / l
end

function LEDGE.onLedge(x, y)
    local G = LEDGE.groundBox
    return math.max(G[1], math.min(G[2], x)), math.max(G[3], math.min(G[4], y))
end

-- the master is driven d px away from it in t s (hop px up, tilted by tilt, righting himself: he faces it, west, so
-- under 0 he leans into it, over 0 it knocks him back), his feet
-- scraping up dust
function LEDGE.pushed(d, t, hop, tilt)
    local M = master
    M.air = true -- (skidding, no steps)
    local ax, ay = LEDGE.away()
    local x0, y0 = M.x, M.y
    local x1, y1 = LEDGE.onLedge(x0 + ax * d, y0 + ay * d)
    during(t, function(p)
        local e = 1 - (1 - p) ^ 2
        M.x, M.y = lerp(x0, x1, e), lerp(y0, y1, e)
        M.z, M.r = hop * math.sin(math.min(1, p * 1.6) * math.pi), tilt * (1 - p)
        if p > 0.4 and math.random() < 0.4 then
            fx.dust(M.x, M.y, -ax * 20, -ay * 10, 0.35)
        end
    end)
    M.r, M.z, M.air = 0, 0, false
end

-- after a hit on him: the fight holds a moment (t s), and until the stone's flicker has been seen (BLUE.sad.settle s
-- after it comes out), so the two don't come at once
function LEDGE.hold(t)
    local s = 0
    while s < (t or 0) or (BLUE.sadAt and clock < BLUE.sadAt + BLUE.sad.settle) do
        s = s + frameDt
        coroutine.yield()
    end
end

-- the scene from the far stairs on (Kane walks all the way: the player can walk while it happens)
function LEDGE.fight()
    local F, M = figure, master
    -- it goes to the rim above him, to jump down after him (faster, the further it has to go; round the east end of
    -- the stones over the stairs' head, so they stay up)
    local R = LEDGE.rim
    for _, p in ipairs(F.x < 606 and F.y < 418 and { { 606, 404 }, R } or { R }) do
        while gap(F, p[1], p[2]) > 0.5 do
            local v = math.min(140, 70 + gap(F, R[1], R[2]) * 0.5)
            moveTowards(F, p[1], p[2], v, frameDt, false)
            F.z = math.abs(math.sin(clock * 7)) * 0.9
            coroutine.yield()
        end
    end
    F.z = 0
    -- it crouches at the edge, its eyes on him, about to spring: grit trickles off the rim, it trembles more and more
    F.kneel, F.flash = true, 0.08
    LEDGE.eyesOn = true
    fx.play("rip", F.x, F.y, 0.45, 0.8)
    -- meanwhile the master comes running along the rim from the east (he got up after the boulder)
    local hit = false
    spawn(function()
        M.hidden = false
        LEDGE.run(M, 850, 404, 270, 900, true)
        LEDGE.run(M, LEDGE.masterAt[1], LEDGE.masterAt[2], 270, 900)
        -- he throws a stone at its head
        say(M, "HEY!", { big = true, cps = 99, hold = 0.7 })
        during(0.1, function(p) M.r = 0.2 * p end) -- leaning back for it
        local pb = LEDGE.pebble()
        -- from his hand to its head (on its knees the figure is 22 px tall: the stone's foot 13 px up puts it on the hood)
        local x0, y0, z0 = M.x - 4, M.y, 11
        during(0.3, function(p)
            M.r = lerp(0.2, -0.25, math.min(1, p * 3))
            pb.x, pb.y = lerp(x0, F.x + 3, p), lerp(y0, F.y + 1, p)
            pb.z = lerp(z0, 13, p) + 10 * 4 * p * (1 - p)
            pb.baseY = pb.y
        end)
        hit = true
        -- tok: it bounces off its head, back and away from the rim (north of the line the figure walks along next), and
        -- drops onto the summit
        fx.play("stone", F.x, F.y, 0.45, 2.0)
        fx.star(F.x + 1, F.y - 20)
        spawn(function() during(0.2, function(p) M.r = lerp(-0.25, 0, p) end) end)
        local bx, by, bz = pb.x, pb.y, pb.z
        during(0.42, function(p)
            pb.x, pb.y = bx + 16 * p, by - 14 * p
            pb.z = math.max(0, bz * (1 - p) + 14 * 4 * p * (1 - p))
            pb.baseY = pb.y
        end)
        pb.z = 0
        fx.play("stone", pb.x, pb.y, 0.18, 1.4)
        fx.dust(pb.x, pb.y, 8, fx.rand(-3, 3), 0.4)
        bx = pb.x
        during(0.16, function(p) -- a small hop, then it lies there
            pb.x, pb.z = bx + 4 * p, 3 * 4 * p * (1 - p)
        end)
        pb.z = 0
    end)
    local s = 0
    while not hit do
        s = s + frameDt
        local k = math.min(1, s / 1.2)
        F.x = R[1] + ((k > 0.35 and math.random() < 0.3 + 0.5 * k) and (math.random() < 0.5 and -1 or 1) or 0)
        local kx = kane()
        F.r = lerp(F.r, kx > F.x + 20 and 0.12 or (kx < F.x - 20 and -0.12 or 0), math.min(1, frameDt * 4))
        if math.random() < 0.12 then -- grit off the edge, down the face onto the ledge
            fx.bit(F.x + fx.rand(-8, 8), R[2] + 34, 30, fx.rand(-6, 6), fx.rand(0, 4), 0, fx.pick(fx.SOIL), 0.7)
        end
        coroutine.yield()
    end
    -- the stone strikes its head: it jerks, rises, its eyes leave Kane
    F.x, F.kneel, F.flash, F.face = R[1] - 2, false, 0.06, M -- (from here on its eyes are on the master)
    LEDGE.eyesOn = false
    eyes = 2
    local kx, ky = kane()
    LEDGE.deadline = clock + LEDGE.toRoad(kx, ky) / LEDGE.pace + LEDGE.budget
    local B = LEDGE.beats
    LEDGE.readyBy = clock + B.rim + B.vault[1] + B.rock[1] + B.shield[1] -- when its exchanges will be done
    during(0.22, function(p)
        F.r = lerp(-0.3, 0, p)
    end)
    F.r, eyes = 0, 1
    -- it turns to him (a ring of its power); from now on the fight goes east with Kane (LEDGE.marchStep), the master
    -- giving ground before it, sword up
    fx.ring(F.x, F.y, 3, 22, 0.5, 0.35, GLOW, 0.7)
    F.flash = 0.06
    say(M, "Your fight is with me!", { cps = 32, hold = 0.45 })
    M.sword = { a = -2.6 }
    spawn(function()
        during(0.25, function(p) M.sword.a = lerp(-2.6, -1.9, p) end) -- his sword out and up
    end)
    LEDGE.marching = true
    M.watch = true -- he keeps his eyes on it from here on: giving ground he walks backwards
    spawn(function()
        while LEDGE.marching do
            LEDGE.marchStep()
            coroutine.yield()
        end
    end)

    -- 1. On the rim, as they go: two stones come up out of the ground round it while he talks (their hollows stay),
    -- carried along with it, and go at him one after another. He cuts the first in two and bats the second back: it
    -- stops it in the air and lets it drop.
    local stones = {}
    fx.play("rip", F.x, F.y, 0.6, 1.1)
    fx.play("charge", F.x, F.y, 0.5, 1.05)
    for i, v in ipairs(LEDGE.volley) do
        local st = LEDGE.stone(v[3], F.x + v[1], F.y + v[2])
        st.z, st.top, st.ox, st.oy = -6, 18 + i * 3, v[1], v[2]
        stones[i] = st
        SLAB.addBed(st.x, st.y, { { partsImage, love.graphics.newQuad(v[3] * 48, 96, 48, 48, partsImage:getDimensions()),
            -24, -44 }, { partsImage, love.graphics.newQuad(v[3] * 48, 48, 48, 48, partsImage:getDimensions()), -24, -44 } }).a = 1
        fx.bit(st.x, st.y, 1, fx.rand(-20, 20), fx.rand(-8, 8), fx.rand(40, 80), fx.pick(fx.SOIL), 0.6, { bounce = 0.3 })
    end
    local bob, risen = true, 0
    spawn(function() -- they rise, then bob round it as it walks
        while bob do
            risen = risen + frameDt
            for i, st in ipairs(stones) do
                if not st.flying then
                    local u = math.max(0, math.min(1, (risen / 0.5 - (i - 1) * 0.08) / 0.6))
                    st.x, st.y = F.x + st.ox, F.y + st.oy
                    st.baseY = st.y
                    st.z = lerp(-6, st.top, 1 - (1 - u) ^ 3) + (u >= 1 and math.sin(clock * 5 + i) * 1.2 or 0)
                end
            end
            if risen < 0.5 and math.random() < 0.4 then -- motes drawn into them
                local a = fx.rand(0, math.pi * 2)
                fx.bit(F.x + math.cos(a) * 30, F.y + math.sin(a) * 12, fx.rand(10, 30), -math.cos(a) * 50,
                    -math.sin(a) * 20, 0, GLOW, 0.4, { gravity = 0 })
            end
            coroutine.yield()
        end
    end)
    wait(0.85)
    local function fire(st)
        st.flying = true
        fx.play("launch", st.x, st.y, 0.55, 1.15) -- (the same pitch for all: different ones would be a tune)
        F.flash = 0.04
    end
    -- the first: he cuts it in two
    local st = stones[1]
    fire(st)
    LEDGE.mBusy = true
    LEDGE.fly(st, M.x - 2, M.y - 1, 15, 420, function(s1)
        return s1.x > M.x - 12
    end)
    LEDGE.swing(-1.7, -4.0, 0.07)
    st.hidden = true
    fx.play("stone", st.x, st.y, 0.7, 1.7)
    fx.star(st.x, st.y - st.z)
    local halves = { LEDGE.stone(LEDGE.volley[1][3], st.x, st.y, -1), LEDGE.stone(LEDGE.volley[1][3], st.x, st.y, 1) }
    for h, hs in ipairs(halves) do
        hs.z, hs.glow = st.z, 0.6
        local tx, ty = st.x + 56, st.y + (h == 1 and -26 or 46) -- one north-east over the summit, one off the rim
        spawn(function()
            LEDGE.fly(hs, tx, ty, h == 1 and 4 or 0, 300)
            LEDGE.drop(hs, 30)
        end)
    end
    LEDGE.mBusy = false
    M.sword = { a = -1.9 }
    wait(0.4)
    -- the second: he bats it back; it stops it dead in the air by itself, and lets it fall
    st = stones[2]
    fire(st)
    LEDGE.mBusy = true
    LEDGE.fly(st, M.x - 4, M.y - 1, 15, 380, function(s3)
        return s3.x > M.x - 13
    end)
    LEDGE.swing(2.5, 4.1, 0.07) -- a backhand, up
    fx.play("stone", st.x, st.y, 0.75, 1.45)
    fx.star(st.x, st.y - st.z)
    LEDGE.mBusy = false
    LEDGE.fly(st, F.x + 16, F.y - 1, 18, 330)
    F.flash = 0.08
    st.glow = 1
    fx.ring(st.x, st.y - st.z, 2, 14, 1, 0.25, GLOW, 1)
    fx.play("rip", st.x, st.y, 0.35, 1.4)
    st.ghosts = {}
    wait(0.25)
    LEDGE.drop(st, 0)
    bob = false
    M.sword = { a = -1.9 }
    wait(0.3)

    -- 2. It has had enough of him up here. A crack runs to his feet and a spike of rock bursts up under him, throwing
    -- him off the rim and down in front of Kane; it leaps after him and comes down on him, driving him into the ground.
    LEDGE.marching, LEDGE.fBusy, LEDGE.mBusy = false, true, true
    F.z, M.z = 0, 0
    F.flash = 0.1
    fx.ring(F.x, F.y, 4, 34, 0.5, 0.3, GLOW, 1)
    fx.play("launch", F.x, F.y, 0.8, 0.8)
    fx.shake(0.7)
    for side = -1, 1, 2 do
        fx.dust(F.x + side * 9, F.y, side * 26, 0, 0.45)
    end
    local cells, len = crackCells(F.x + 4, F.y + 1, M.x - 2, M.y + 1)
    LEDGE.crack = { cells = cells, shown = 0, glow = 1 }
    during(len / 520, function(p)
        LEDGE.crack.shown = len * p
    end)
    local sp = LEDGE.spike(M.x - 2, M.y + 1)
    SLAB.addBed(sp.x, sp.y, { { SPIKE.image, SPIKE.quads[2], -24, -54, 48 } }).a = 1
    fx.play("rip", sp.x, sp.y, 0.8, 0.9)
    fx.play("stone", sp.x, sp.y, 0.9, 0.8)
    during(0.1, function(p)
        sp.up = 1 - (1 - p) ^ 2
    end)
    sp.up = 1
    hitStop(0.07)
    fx.play("soft", M.x, M.y, 0.9, 0.9)
    fx.star(M.x, M.y - 10)
    fx.chips(sp.x, sp.y, 4, 10, 1, 0.5, 110)
    M.sword, M.air = nil, true
    -- he flies out over the edge, tumbling, to where it means him to land
    kx, ky = kane()
    local Lx, Ly = LEDGE.landing(kx, ky)
    local m0x, m0y = M.x, M.y
    local trail = LEDGE.trail()
    LEDGE.lookAt = { (m0x + Lx) / 2, (m0y + Ly) / 2 }
    spawn(function()
        during(0.62, function(p)
            M.x, M.y = lerp(m0x, Lx + 13, p), lerp(m0y, Ly - 4, p)
            M.z = 46 * 4 * p * (1 - p) + 10 * (1 - p)
            M.r = -math.pi * 3 * p - 1.5 * p
        end)
        M.z, M.r, M.air = 0, -1.5, false
        fx.play("land", Lx, Ly, 0.6, 0.9)
        fx.dust(Lx, Ly, fx.rand(-20, 20), 0, 0.5, 1)
    end)
    -- it leaps after him
    wait(0.12)
    fx.play("launch", F.x, F.y, 0.7, 0.95)
    fx.dust(F.x, F.y, -20, 4, 0.5, 1)
    local f0x, f0y = F.x, F.y
    local T, t, lastGhost = 0.62, 0, 0
    while t < T do
        t = math.min(T, t + frameDt)
        local p = t / T
        F.x, F.y = lerp(f0x, Lx + 2, p), lerp(f0y, Ly - 3, p)
        F.z = 40 * 4 * p * (1 - p) + 4
        F.r = lerp(0, 0.35, math.min(1, p * 3)) * (1 - p)
        trail.baseY = F.y - 0.5
        RACE.ageGhosts(trail)
        lastGhost = lastGhost + frameDt
        if lastGhost >= 0.035 then
            lastGhost = 0
            trail.ghosts[#trail.ghosts + 1] = { x = math.floor(F.x + 0.5), y = math.floor(F.y + 0.5),
                z = math.floor(F.z + 0.5), r = F.r, age = 0 }
        end
        LEDGE.lookAt = { lerp(LEDGE.lookAt[1], Lx, frameDt * 3), lerp(LEDGE.lookAt[2], Ly, frameDt * 3) }
        coroutine.yield()
    end
    -- the smash
    LEDGE.crack.glow = 0
    hitStop(0.12)
    SLAB.flash = 0.7
    F.flash = 0.14
    fx.shake(1.3)
    fx.play("land", Lx, Ly, 1, 0.6)
    fx.play("stone", Lx, Ly, 1, 0.7)
    fx.play("soft", Lx, Ly, 1, 0.55)
    fx.ring(Lx, Ly - 6, 4, 64, 0.5, 0.45, GLOW, 1)
    fx.ring(Lx, Ly - 6, 2, 26, 0.5, 0.2, { 1, 1, 1 }, 1)
    fx.star(Lx, Ly - 18)
    fx.chips(Lx, Ly - 6, 4, 14, 0.6, 0.8, 130)
    for k = 1, 12 do
        local a = k / 12 * math.pi * 2
        fx.dust(Lx + math.cos(a) * 14, Ly - 6 + math.sin(a) * 7, math.cos(a) * fx.rand(30, 60),
            math.sin(a) * fx.rand(12, 24), fx.rand(0.5, 0.8), 1)
        fx.bit(Lx + math.cos(a) * 12, Ly - 6 + math.sin(a) * 6, 2, math.cos(a) * fx.rand(40, 90),
            math.sin(a) * fx.rand(20, 40), fx.rand(60, 130), fx.pick(fx.SOIL), fx.rand(0.6, 1), { bounce = 0.3 })
    end
    local pit = LEDGE.pit(Lx, Ly)
    M.x, M.y, M.z, M.r, M.noShadow = Lx + 13, Ly - 4, -2, -1.5, true
    F.x, F.y, F.z, F.r = Lx + 2, Ly - 3, 4, 0
    trail.ghosts = {}
    LEDGE.ground = true -- (it is down here with Kane now: touching it is a catch)
    spawn(function()
        during(1.2, function(p)
            pit.glow = 1 - p
        end)
        pit.glow = 0
    end)
    LEDGE.lookAt = nil
    eyes = 2
    wait(0.3)
    -- it steps off him, onto the pit's north-west side (between him and Kane's way, so it drives him away from it, but
    -- never close to Kane); he isn't done: he climbs out on the other side, sword up
    kx, ky = kane()
    local gx, gy
    for _, o in ipairs({ { -16, -14 }, { -22, -2 }, { -4, -22 } }) do
        local x, y = LEDGE.onLedge(Lx + o[1], Ly + o[2])
        if not gx or dist(x, y, kx, ky) >= 24 then
            gx, gy = x, y
            if dist(x, y, kx, ky) >= 24 then
                break
            end
        end
    end
    during(0.25, function(p)
        F.x, F.y = lerp(Lx + 2, gx, p), lerp(Ly - 3, gy, p)
        F.z = 4 * (1 - p) + 3 * math.sin(p * math.pi)
    end)
    F.z, eyes = 0, 1
    local ux, uy = LEDGE.onLedge(Lx + 12, Ly + 10)
    fx.play("soft", M.x, M.y, 0.5, 1.1)
    M.air = true
    during(0.45, function(p)
        local e = 1 - (1 - p) ^ 2
        M.x, M.y = lerp(Lx + 13, ux, e), lerp(Ly - 4, uy, e)
        M.r, M.z = lerp(-1.5, 0, e), 7 * math.sin(p * math.pi) - 2 * (1 - p)
        if p > 0.3 and math.random() < 0.3 then
            fx.bit(M.x + fx.rand(-6, 6), M.y, 4, fx.rand(-20, 20), fx.rand(-6, 6), fx.rand(20, 50), fx.pick(fx.SOIL), 0.6)
        end
    end)
    M.r, M.z, M.noShadow, M.air = 0, 0, false, false
    fx.dust(M.x, M.y, 14, 4, 0.4)
    M.sword = { a = -2.6 }
    during(0.2, function(p) M.sword.a = lerp(-2.6, -1.9, p) end)

    -- 3. On the ground, each only if Kane still needs long enough to the next stairs (LEDGE.beats, LEDGE.left).
    -- His trick: he comes at it again, it raises a slab in front of itself, he vaults it and lands a cut (its eyes go
    -- out a moment). Nothing: it rights itself and its power throws him back.
    if LEDGE.left(kane()) > B.vault[2] then
        local ax, ay = LEDGE.away()
        local sx, sy = F.x + ax * 20, F.y + ay * 20 + 1
        local q
        LEDGE.run(M, sx + ax * 14, sy + ay * 14, 280, 1000, true, function()
            if not q and dist(M.x, M.y, sx, sy) < 36 then
                q = LEDGE.slab(sx, sy, 5)
            end
            return dist(M.x, M.y, sx, sy) < 15
        end)
        M.v = 0
        q = q or LEDGE.slab(sx, sy, 5)
        local vx0, vy0 = M.x, M.y
        local vx1, vy1 = F.x + ax * 11, F.y + ay * 11 + 1
        fx.dust(vx0, vy0, -ax * 14, -ay * 6, 0.4)
        M.sword, M.air = { a = -1.9 }, true
        during(0.32, function(p)
            M.x, M.y = lerp(vx0, vx1, p), lerp(vy0, vy1, p)
            M.z = 24 * 4 * p * (1 - p)
            M.r = -math.pi * 2 * (1 - (1 - p) ^ 1.5)
        end)
        M.r, M.z, M.air = 0, 0, false
        LEDGE.swing(-1.6, -4.0, 0.08)
        hitStop(0.09)
        F.flash, eyes = 0.14, 3
        fx.play("soft", F.x, F.y, 0.9, 1.2)
        fx.play("stone", F.x, F.y, 0.55, 1.1)
        fx.shake(0.4)
        fx.star(F.x, F.y - 18)
        WALL.drop(q, false)
        local sx0, sy0 = F.x, F.y
        local bx, by = LEDGE.onLedge(sx0 - ax * 11, sy0 - ay * 11)
        F.air = true -- (staggering, no steps)
        kx, ky = kane()
        if dist(bx, by, kx, ky) < 22 then -- (never staggering into Kane)
            bx, by = sx0, sy0
        end
        during(0.32, function(p)
            local e = 1 - (1 - p) ^ 2
            F.x, F.y = lerp(sx0, bx, e), lerp(sy0, by, e)
            F.r = -0.38 * math.sin(math.min(1, p * 1.3) * math.pi * 0.5) * (1 - p * 0.4)
        end)
        eyes = 2
        wait(0.12)
        local r0 = F.r
        during(0.22, function(p)
            F.r = lerp(r0, 0, p)
        end)
        F.r, F.air, eyes, F.flash = 0, false, 1, 0.1
        fx.ring(F.x, F.y, 4, 40, 0.5, 0.35, GLOW, 1)
        fx.ring(F.x, F.y - 14, 2, 14, 1, 0.15, { 1, 1, 1 }, 0.8)
        fx.play("launch", F.x, F.y, 0.6, 0.9)
        fx.shake(0.5)
        LEDGE.pushed(30, 0.34, 6, 0.25)
        BLUE.sadFor() -- the stone in Kane's pouch feels it
        M.sword = { a = -1.9 }
        LEDGE.hold(0.2)
    else
        LEDGE.readyBy = LEDGE.readyBy - B.vault[1]
    end
    -- The rock: it tears a rock out of the ground beside itself and drives it into him; he takes it on his sword and
    -- is driven back, skidding.
    if LEDGE.left(kane()) > B.rock[2] then
        local ax, ay = LEDGE.away()
        local side = ay > 0 and 1 or -1
        local rk = LEDGE.stone(3, F.x - ay * 15 * side, F.y + ax * 6 * side + 2, nil, 8)
        rk.z, rk.ghosts = -6, {}
        SLAB.addBed(rk.x, rk.y, { { partsImage, love.graphics.newQuad(3 * 48, 96, 48, 48, partsImage:getDimensions()),
            -24, -44 }, { partsImage, love.graphics.newQuad(3 * 48, 48, 48, 48, partsImage:getDimensions()), -24, -44 } }).a = 1
        fx.play("rip", rk.x, rk.y, 0.7, 0.95)
        fx.play("charge", rk.x, rk.y, 0.45, 1.0)
        fx.ring(rk.x, rk.y, 3, 18, 0.5, 0.25, GLOW, 0.8)
        for _ = 1, 5 do
            fx.bit(rk.x, rk.y, 1, fx.rand(-24, 24), fx.rand(-8, 8), fx.rand(40, 90), fx.pick(fx.SOIL), 0.6, { bounce = 0.3 })
        end
        during(0.35, function(p)
            rk.z = lerp(-6, 16, 1 - (1 - p) ^ 3)
        end)
        M.sword.a = -2.2 -- he braces, the blade towards it
        local rx0 = rk.x
        during(0.3, function(p)
            rk.z = 16 + math.sin(clock * 6) * 1.2
            rk.x = rx0 + ((p > 0.6 and math.random() < 0.5) and (math.random() < 0.5 and -1 or 1) or 0)
        end)
        rk.x = rx0
        F.flash = 0.06
        fx.play("launch", rk.x, rk.y, 0.7, 1.0)
        ax, ay = LEDGE.away()
        LEDGE.fly(rk, M.x - ax * 8, M.y - ay * 8, 14, 360)
        hitStop(0.06)
        fx.play("stone", M.x, M.y, 0.9, 1.5) -- it meets his blade
        fx.play("land", M.x, M.y, 0.6, 1.1)
        fx.star(M.x - ax * 6, M.y - 16)
        fx.chips(M.x - ax * 6, M.y - 6, 8, 12, -ax, -ay, 100)
        fx.shake(0.6)
        rk.glow = 0.6
        LEDGE.drop(rk, -ax * 30)
        LEDGE.pushed(44, 0.5, 4, -0.4)
        BLUE.sadFor()
        M.sword = { a = -1.9 }
        LEDGE.hold()
    else
        LEDGE.readyBy = LEDGE.readyBy - B.rock[1]
    end
    -- The shield: he goes at it, a slab it raises takes his cut and is shoved into him.
    if LEDGE.left(kane()) > B.shield[2] then
        local ax, ay = LEDGE.away()
        local sx, sy = F.x + ax * 18, F.y + ay * 18 + 1
        local q
        LEDGE.run(M, sx + ax * 11, sy + ay * 11, 260, 800, true, function()
            if not q and dist(M.x, M.y, sx, sy) < 34 then
                q = LEDGE.slab(sx, sy, 3)
            end
            return dist(M.x, M.y, sx, sy) < 12
        end)
        M.v = 0
        q = q or LEDGE.slab(sx, sy, 3)
        LEDGE.swing(-1.9, -3.9, 0.09)
        hitStop(0.05)
        fx.play("stone", sx, sy, 0.8, 1.55) -- steel on stone
        fx.star(sx, sy - 14)
        fx.chips(sx, sy, 14, 6, -ax, -ay, 70)
        wait(0.16)
        F.flash = 0.05
        local qx0, qy0 = q.x, q.y
        during(0.08, function(p)
            q.x, q.y = lerp(qx0, qx0 + ax * 9, p), lerp(qy0, qy0 + ay * 9, p)
        end)
        WALL.drop(q, true)
        fx.play("land", q.x, q.y, 0.8, 0.95)
        fx.shake(0.45)
        fx.chips(q.x, q.y, 10, 10, ax, ay, 120)
        LEDGE.pushed(40, 0.42, 9, 0.35)
        BLUE.sadFor()
        M.sword = { a = -1.9 }
        LEDGE.hold(0.25)
    else
        LEDGE.readyBy = LEDGE.readyBy - B.shield[1]
    end
    LEDGE.ready, LEDGE.readyBy = true, clock

    -- until its end comes (it waits for Kane, and for the stone's flicker after the last hit to have been seen:
    -- BLUE.sad.settle): it walks at him, he gives ground, sword up
    while not LEDGE.finaleAt or (BLUE.sadAt and clock < BLUE.sadAt + BLUE.sad.settle) do
        local ax, ay = LEDGE.away()
        local d = dist(F.x, F.y, M.x, M.y)
        kx, ky = kane()
        if d > 36 and dist(F.x + ax * 3, F.y + ay * 3, kx, ky) > 24 then
            F.x, F.y = F.x + ax * 14 * frameDt, F.y + ay * 14 * frameDt
            F.z = math.abs(math.sin(clock * 7)) * 0.9
        else
            F.z = 0
        end
        if d < 46 then
            M.x, M.y = LEDGE.onLedge(M.x + ax * 14 * frameDt, M.y + ay * 14 * frameDt)
        end
        M.sword.a = -1.9 + math.sin(clock * 3) * 0.08
        coroutine.yield()
    end
    F.z = 0

    -- 4. Its end: he calls to Kane, and a slab bursts up under his feet and swings him off the ledge, down onto the
    -- level below, where he lies (he will meet Kane again, later in the chase)
    phase = "finale"
    M.face = "kane"
    say(M, "Kane! Keep going!", { cps = 30, stopAt = #"Kane! Keep go" })
    wait(0.3)
    F.flash = 0.1
    fx.ring(F.x, F.y, 4, 30, 0.5, 0.3, GLOW, 1)
    fx.play("launch", F.x, F.y, 0.8, 0.85)
    for side = -1, 1, 2 do
        fx.dust(F.x + side * 9, F.y, side * 26, 0, 0.45)
    end
    waitUntil(function() return not line or line.shown >= #"Kane! Keep go" end)
    local ax, ay = LEDGE.away()
    LEDGE.slab(M.x - ax * 3, M.y - ay * 3 + 1, 1)
    wait(0.07)
    line = nil
    hitStop(0.08)
    fx.play("soft", M.x, M.y, 0.9, 0.85)
    fx.play("stone", M.x, M.y, 0.8, 0.9)
    fx.star(M.x, M.y - 14)
    fx.shake(0.8)
    M.sword, M.air = nil, true
    local m1x, m1y = M.x, M.y
    local tx, ty = math.max(LEDGE.fling[1], math.min(LEDGE.fling[2], m1x - 170)), LEDGE.below
    BLUE.sadFor(true, tx, ty - 10) -- the stone feels it: its flicker reaches after him as he falls
    local d1 = dist(m1x, m1y, tx, ty)
    local Tf, peak = 0.75 + d1 / 700, 34 + d1 * 0.1
    LEDGE.lookAt = { (m1x + tx) / 2, (m1y + ty) / 2 - 20 }
    M.noShadow = true
    during(Tf, function(p)
        M.x, M.y = lerp(m1x, tx, p), lerp(m1y, ty, p)
        M.z = peak * 4 * p * (1 - p)
        M.r = -math.pi * 2.5 * p
        LEDGE.lookAt = { lerp(LEDGE.lookAt[1], tx, frameDt * 2.5), lerp(LEDGE.lookAt[2], ty, frameDt * 2.5) }
    end)
    -- he comes down on the level below, bounces once and lies there
    M.z, M.noShadow, M.air = 0, false, false
    hitStop(0.05)
    fx.shake(0.6)
    fx.play("land", tx, ty, 0.8, 0.8)
    fx.play("soft", tx, ty, 0.7, 0.75)
    for k = 1, 8 do
        local a = k / 8 * math.pi * 2
        fx.dust(tx + math.cos(a) * 8, ty + math.sin(a) * 4, math.cos(a) * fx.rand(20, 40), math.sin(a) * fx.rand(8, 16),
            fx.rand(0.4, 0.6), 1)
    end
    local r0 = M.r % (math.pi * 2)
    during(0.35, function(p)
        M.x, M.y = tx - 10 * p, ty + 3 * p
        M.z = 5 * math.sin(math.min(1, p * 1.8) * math.pi)
        M.r = lerp(r0, math.pi * 2 - 1.5, 1 - (1 - p) ^ 2)
    end)
    M.z, M.r, M.low = 0, -1.5, true
    LEDGE.down = { M.x, M.y } -- (where he lies: for later)
    wait(0.3)
    LEDGE.lookAt, LEDGE.mOut = nil, true
    -- on the road (or on down the stairs already): it never looks at Kane, it isn't done with the master and goes after
    -- him (BLUE.goForMaster; until 2026-12-26 its eyes flared at Kane here first, and then it turned back to the master:
    -- the switch the user found strange). Anywhere else: it turns to Kane (its tell) and rides at him, unless he gets
    -- onto the road in those 0.3 s
    local function onRoad()
        kx, ky = kane()
        return LEDGE.toRoad(kx, ky) <= 0 or ky > LEDGE.endY
    end
    if not onRoad() then
        eyes, F.flash, F.face = 1, 0.08, "kane"
        LEDGE.eyesOn = true
        fx.ring(F.x, F.y, 3, 20, 0.5, 0.25, GLOW, 0.8)
        wait(0.3)
        if not onRoad() then
            slam()
            return
        end
    end
    BLUE.goForMaster()
end

-- He is on the road, and it has turned back to the master (BLUE.goForMaster): it walks along the ledge to the rim over
-- him (BLUE.walkToRim) and leaves Kane be, unless he isn't at the next stairs' head by BLUE.deadline (the screen's
-- edges darken over the last DANGER_SPAN s): then it rides at him. Touching it is still a catch. At the stairs' head
-- the stone reacts (BLUE)
function part.updateFlee(dt)
    local kx, ky = kane()
    recordTrail(kx, ky)
    if BLUE.lk and dt > 0 then -- the pace he goes, smoothed over about a tenth of a second
        BLUE.kv = lerp(BLUE.kv or 0, dist(kx, ky, BLUE.lk[1], BLUE.lk[2]) / dt, math.min(1, dt * 10))
    end
    BLUE.lk = { kx, ky }
    -- at the stairs' head, on the road (or off the stairs, on the level below: only the stairs lead there)
    if ky > BLUE.at or (ky > BLUE.top and kx > LEDGE.road.x0 and kx < LEDGE.road.x1) then
        BLUE.start()
        return
    end
    do -- the stone will come out about this long from now, if he goes on to the stairs' head at the pace he goes: his
        -- way there, his walk on down, then the stone's attention (it is there BLUE.lead s after that)
        local v = BLUE.kv or 0
        local left = math.max(0, BLUE.top - ky) + math.max(0, math.abs(kx - 984) - 24)
        local down = BLUE.walkTime(984, BLUE.top + 1, math.max(60, math.min(125, v)))
        BLUE.walkToRim(clock + left / math.max(30, v) + down + BLUE.toStone + BLUE.lead, dt)
    end
    if dist(kx, ky, figure.x, figure.y) < CATCH then
        caught()
        return
    end
    local late = clock - BLUE.deadline
    danger = math.max(0, math.min(0.85, (late + DANGER_SPAN) / DANGER_SPAN))
    if late >= 0 then
        slam()
        return
    end
    -- the camera: him and it on its way to the master (he stays in view)
    BLUE.frame({ BLUE.boxOf("kane"), BLUE.boxOf(figure) }, 3, 1, 0.875)
end

-- every frame of the fight: when its end comes, the danger, the camera
function part.updateLedge(dt)
    local kx, ky = kane()
    recordTrail(kx, ky)
    -- the pace he goes (for where the master comes down), smoothed over about an eighth of a second
    if LEDGE.kp and dt > 0 then
        local k = math.min(1, dt * 8)
        LEDGE.kv[1] = lerp(LEDGE.kv[1], (kx - LEDGE.kp[1]) / dt, k)
        LEDGE.kv[2] = lerp(LEDGE.kv[2], (ky - LEDGE.kp[2]) / dt, k)
    end
    LEDGE.kp = { kx, ky }
    local d = LEDGE.toRoad(kx, ky)
    if LEDGE.ready and not LEDGE.finaleAt and (d <= LEDGE.near or clock >= LEDGE.deadline) then
        LEDGE.finaleAt = clock
    end
    -- once it is down on the ledge with him, touching it is a catch
    local df = dist(kx, ky, figure.x, figure.y)
    if LEDGE.ground and df < CATCH then
        caught()
        return
    end
    -- the screen's edges: its eyes on him (on the road, less), or falling behind (by when it will be done with the
    -- master: about LEDGE.after s after its end comes, which is when its exchanges are done (LEDGE.readyBy) or at
    -- LEDGE.deadline, whichever is later, unless it came already), or close to it
    if LEDGE.eyesOn then
        danger = d > 0 and 0.85 or 0.3
    elseif LEDGE.deadline and d > 0 then
        local endAt = (LEDGE.finaleAt or math.max(LEDGE.readyBy, LEDGE.deadline)) + LEDGE.after
        local late = clock + d / LEDGE.pace - endAt + DANGER_SPAN
        danger = math.max(0, math.min(0.85, late / DANGER_SPAN))
    else
        danger = 0
    end
    if LEDGE.ground then
        danger = math.max(danger, math.min(0.85, (40 - df) / 25))
    end
    -- the camera: him and the fight above him, heads and all (zoomed out a step, LEDGE.zoomOut, while they don't fit;
    -- in again once they fit with room to spare); he always stays in view
    local x0, y0, x1, y1 = LEDGE.bounds()
    x0, y0, x1, y1 = math.min(x0, kx) - 26, math.min(y0, ky) - 44, math.max(x1, kx) + 26, math.max(y1, ky) + 18
    local base = math.ceil(playerCamera.globalScale * 16 - 0.0001) / 16
    local W, H = love.graphics.getWidth() / base, love.graphics.getHeight() / base
    local fit = math.max((x1 - x0) / W, (y1 - y0) / H)
    if fit > 1 then
        LEDGE.zoom = LEDGE.zoomOut
    elseif fit < 0.92 * LEDGE.zoomOut then
        LEDGE.zoom = 1
    end
    local w, h = W / LEDGE.zoom, H / LEDGE.zoom
    local tx = math.max(kx + 24 - w / 2, math.min(kx - 24 + w / 2, (x0 + x1) / 2))
    local ty = math.max(ky + 18 - h / 2, math.min(ky - 44 + h / 2, (y0 + y1) / 2))
    look(tx, ty, phase == "finale" and 6 or 4, LEDGE.zoom)
end

-- The second ledge at the foot of the far stairs (a catch there starts here again; ctrl + shift + F1): the stairs'
-- head shut behind him, the figure on the summit above them, the master on his way (he comes running along the rim)
-- the summit as the chase leaves it, for a stage that starts after it: the bridge cut, the boulder in its crater, the
-- sign gone, the pine and the spike down if they fell, the far stairs shut
function part.setSummit()
    reloadMap()
    cutBridge(true)
    restBoulder(BOULDER_LAND[1], BOULDER_LAND[2])
    SLAB.crater(BOULDER_LAND[1], BOULDER_LAND[2])
    SLAB.smash("sign", 1168, 240, true)
    if SPIKE.wasDown then
        fellPine(true)
        spikePine(true)
    end
    WALL.shutGate()
end

function part.stageLedge()
    resetTasks()
    line, caption = nil, nil
    part.setSummit()
    figure.hidden, figure.x, figure.y, figure.z, figure.alpha, figure.r = false, 588, 372, 0, 1, 0
    figure.noShadow, figure.kneel = false, false
    eyes = 1
    takeControl()
    kaneAt(568, 468)
    kaneAnim("idle", "down")
    cut(600, 452)
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    danger, dangerShown = 0, 0
    race = { trail = { { 568, 468 } }, ki = 1, scan = 0, fv = 0, t = 0, kvx = 0, kvy = 0 }
    giveControl()
    part.startLedge()
end

part.updateBridge, part.updatePursuit, part.theEnd = updateBridge, updatePursuit, theEnd
end

-- ------------------------------------------------------------------ the stone reacts (the fourth part)
-- (see BLUE at the top)

-- A point in the air given on the master's level (BLUE.base): x, its ground y and its height there, as if that ground
-- ran on under the cliffs. Put over the ground really under it (a higher level's top is cliffs.HEIGHT px further up
-- the map for every level, and the point that much lower over it): a.x, a.y, a.z, a.baseY
function BLUE.place(a, x, gy, gz)
    local H = cliffs.HEIGHT
    for L = 4, BLUE.base + 1, -1 do
        local y = gy - H * (L - BLUE.base)
        if cliffs.levelAt(x, y) >= L then
            a.x, a.y, a.z, a.baseY = x, y, gz - H * (L - BLUE.base), y
            return
        end
    end
    a.x, a.y, a.z, a.baseY = x, gy, gz, gy
end

-- and back: where something is (x, ground y, height), on the master's level
function BLUE.plane(a)
    local up = cliffs.HEIGHT * math.max(0, cliffs.levelAt(a.x, a.y) - BLUE.base)
    return a.x, a.y + up, a.z + up
end

-- the figure standing on its boulder
function BLUE.ride(s)
    figure.x, figure.y, figure.z = s.x, s.y + 0.5, math.max(0, s.z + SLAB.top)
end

-- where the stone sits in his pouch: on his belt, at his hip, by the way he faces (from his feet)
function BLUE.pocket()
    local kx, ky = kane()
    local o = BLUE.hip[player.dir] or { 0, -12 }
    return kx + o[1], ky + o[2]
end

-- the camera on all of these boxes ({x0, y0, x1, y1}, map px): zoomed out as far as it takes to fit them (down to
-- `min`), in to at most `max`
function BLUE.frame(boxes, rate, max, min)
    local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
    for _, b in ipairs(boxes) do
        x0, y0, x1, y1 = math.min(x0, b[1]), math.min(y0, b[2]), math.max(x1, b[3]), math.max(y1, b[4])
    end
    x0, y0, x1, y1 = x0 - 16, y0 - 12, x1 + 16, y1 + 10
    local base = math.ceil(playerCamera.globalScale * 16 - 0.0001) / 16
    local W, H = love.graphics.getWidth() / base, love.graphics.getHeight() / base
    local z = math.min(max or 1, 1 / math.max((x1 - x0) / W, (y1 - y0) / H))
    z = math.max(min or 0.75, math.floor(z * 16) / 16)
    look((x0 + x1) / 2, (y0 + y1) / 2, rate or 3, z)
end

-- a box round Kane, round someone standing (or on a boulder: z) or lying
function BLUE.boxOf(a, lying)
    if a == "kane" then
        local kx, ky = kane()
        return { kx - 10, ky - 34, kx + 10, ky + 4 }
    end
    if lying == "elbow" then -- the master, lying with his head to the west, or up on his elbow
        return { a.x - 34, a.y - a.z - 26, a.x + 4, a.y + 6 }
    end
    if lying then
        return { a.x - 18, a.y - a.z - 14, a.x + 18, a.y + 4 }
    end
    return { a.x - 8, a.y - a.z - 30, a.x + 8, a.y + 3 }
end

-- Kane's stone, out of his pouch: a small dark stone with a point of light in it, a soft light round it and a trail
-- of light behind it (trail: {x, y, age}, the screen's map px); a: how much its light shows; flare (0-1): its light
-- flaring up; ring (s): a pulse of its light going out from it; rim (0-1): in its own focus it is seen the way stones are
-- in focus, with a cyan rim (BLUE.RIM: the 12 pixels round it). (Also the stone the master gives him at the gate.)
-- Drawn in colour, also in focus mode, like the power's other light
function BLUE.drawStone(x, y, a, trail, flare, ring, rim)
    love.graphics.setShader()
    local f = flare or 0
    if f > 0 then
        love.graphics.setBlendMode("add")
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.16 * f)
        love.graphics.circle("fill", math.floor(x + 0.5) + 0.5, math.floor(y + 0.5) + 0.5, 6 + 5 * f)
        love.graphics.setBlendMode("alpha")
    end
    if ring then
        local p = math.min(1, ring / 0.35)
        local r = 3 + 12 * (1 - (1 - p) ^ 2)
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.8 * (1 - p))
        local seen = {}
        for i = 0, 59 do
            local px = math.floor(x + math.cos(i / 60 * math.pi * 2) * r + 0.5)
            local py = math.floor(y + math.sin(i / 60 * math.pi * 2) * r + 0.5)
            if not seen[px * 4096 + py] then
                seen[px * 4096 + py] = true
                love.graphics.rectangle("fill", px, py, 1, 1)
            end
        end
    end
    if trail then
        for _, p in ipairs(trail) do
            local k = 1 - p.age / BLUE.trailLife
            if k > 0 then
                love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.75 * k * a)
                love.graphics.rectangle("fill", math.floor(p.x + 0.5), math.floor(p.y + 0.5), 1, 1)
            end
        end
    end
    x, y = math.floor(x + 0.5), math.floor(y + 0.5)
    love.graphics.setBlendMode("add")
    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.13 * a)
    love.graphics.circle("fill", x + 0.5, y + 0.5, 6)
    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.22 * a)
    love.graphics.circle("fill", x + 0.5, y + 0.5, 3.5)
    love.graphics.setBlendMode("alpha")
    if rim and rim > 0.01 then
        love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], math.min(1, rim))
        for _, o in ipairs(BLUE.RIM) do
            love.graphics.rectangle("fill", x + o[1], y + o[2], o[3], 1)
        end
    end
    love.graphics.setColor(0.25, 0.29, 0.37, 1) -- the stone, 4x3, its corners cut
    love.graphics.rectangle("fill", x - 1, y - 1, 3, 1)
    love.graphics.rectangle("fill", x - 2, y, 4, 1)
    love.graphics.rectangle("fill", x - 1, y + 1, 3, 1)
    love.graphics.setColor(0.42, 0.47, 0.56, 1) -- lit from the top-left
    love.graphics.rectangle("fill", x - 1, y - 1, 1, 1)
    love.graphics.setColor(0.6 + 0.4 * a, 1, 1, 1) -- the point of light
    love.graphics.rectangle("fill", x, y, 1, 1)
    love.graphics.setColor(1, 1, 1, 1)
    require("src/gameplay/focusview").resume()
end

-- the stone in his pouch, wanting his attention: its light through the leather at his hip (g 0-1), pulsing
function BLUE.drawPouch(x, y, g)
    love.graphics.setShader()
    x, y = math.floor(x + 0.5), math.floor(y + 0.5)
    local pulse = 0.85 + 0.15 * math.sin(love.timer.getTime() * 14)
    love.graphics.setBlendMode("add")
    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.10 * g * pulse)
    love.graphics.circle("fill", x + 0.5, y + 0.5, 3 + 5 * g)
    love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], 0.22 * g * pulse)
    love.graphics.circle("fill", x + 0.5, y + 0.5, 1.5 + 2 * g)
    love.graphics.setBlendMode("alpha")
    love.graphics.setColor(0.7 + 0.3 * g, 1, 1, math.min(1, 0.3 + g))
    love.graphics.rectangle("fill", x, y, 1, 1)
    love.graphics.setColor(1, 1, 1, 1)
    require("src/gameplay/focusview").resume()
end

-- its trail of light fades
function BLUE.ageTrail(S)
    for i = #S.trail, 1, -1 do
        local p = S.trail[i]
        p.age = p.age + frameDt
        if p.age > BLUE.trailLife then
            table.remove(S.trail, i)
        end
    end
end

-- a small stone torn up out of the grass round it in its anger (rocks_parts.png row 0, column col): coming up, only
-- what is above the ground's line shows
function BLUE.smallStone(col, x, y)
    local st = makeBoulder(MATES.quads[col], 4, true)
    local body = st.body
    function st.body(self, tint)
        if self.z < 0 then
            love.graphics.setShader()
            love.graphics.stencil(function()
                love.graphics.rectangle("fill", self.x - 30, self.y + 1 - 80, 60, 80)
            end, "replace", 1)
            love.graphics.setStencilTest("greater", 0)
            require("src/gameplay/focusview").resume()
            body(self, tint)
            love.graphics.setStencilTest()
        else
            body(self, tint)
        end
    end
    st.x, st.y, st.z, st.baseY, st.hidden, st.glow, st.alone = x, y, -8, y, false, 0, true
    objectsManager.actors[#objectsManager.actors + 1] = st
    return st
end

-- The rock the stone works, held by its power the way the hero's power throws stone (rockthrow.drawRock, weaker): a
-- faint aura and a cyan outline round it, its cracks and pits lit (rocks_parts.png row 3), towards white while it
-- gathers (R.white), a white flash when it is blasted away (R.flash); trembling and pulled back by R.dx, R.dy.
-- lying: still in the ground (its tile has its shadow)
function BLUE.drawHeld(R, lying)
    local x = math.floor(R.x + R.dx + 0.5)
    local y = math.floor(R.y - R.z + R.dy + 0.5)
    local k = 1 / (1 + math.max(0, R.z) / 50)
    if not lying then
        love.graphics.setColor(38 / 255, 37 / 255, 37 / 255, 85 / 255 * (0.5 + 0.5 * k))
        love.graphics.ellipse("fill", math.floor(R.x + 0.5), math.floor(R.y + 0.5) - 1, 8 * k, 8 * k * 0.3)
    end
    local q, g, w = MATES.quads[BLUE.rockCol], R.power, R.white
    local c = { GLOW[1] + (1 - GLOW[1]) * w, GLOW[2] + (1 - GLOW[2]) * w, 1 }
    love.graphics.setShader(silhouette)
    for _, o in ipairs(BLUE.AURA) do
        love.graphics.setColor(c[1], c[2], c[3], (o[3] and 0.9 or 0.22) * g)
        love.graphics.draw(partsImage, q, x + o[1], y + o[2], 0, 1, 1, 24, 44)
    end
    love.graphics.setShader()
    require("src/gameplay/focusview").resume()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(partsImage, q, x, y, 0, 1, 1, 24, 44)
    local seen = require("src/gameplay/focusview").at(R.x, R.y)
    if seen > 0.01 then -- clear in the focus (the power's outline is round it already)
        rockthrow.drawSeen(partsImage, q, x, y, seen, nil, 24, 44, false)
    end
    love.graphics.setShader()
    love.graphics.setBlendMode("add")
    love.graphics.setColor(c[1], c[2], c[3], g)
    love.graphics.draw(partsImage, BLUE.rockGlow, x, y, 0, 1, 1, 24, 44)
    love.graphics.setBlendMode("alpha")
    if R.flash > 0 then
        love.graphics.setShader(silhouette)
        love.graphics.setColor(1, 1, 1, 0.85 * R.flash)
        love.graphics.draw(partsImage, q, x, y, 0, 1, 1, 24, 44)
    end
    love.graphics.setShader()
    love.graphics.setColor(1, 1, 1, 1)
    require("src/gameplay/focusview").resume()
end

-- The rock the stone uses, lying in the grass like the map's rocks (rocks.png: its shadow, the tufts and pebbles round
-- it) until it is torn up, then its stone alone (rocks_parts.png); and the stone, in his pouch (its light through the
-- leather, glow) or out of it (out: flying, x, y, z). Made with the cast (every reload of the map)
-- the glow mask (rocks_parts.png row 3) under a stone's quad in row 0
function BLUE.glowOf(q)
    local qx = q:getViewport()
    return love.graphics.newQuad(qx, 144, 48, 48, partsImage:getDimensions())
end

function BLUE.make()
    local r = makeBoulder(MATES.quads[BLUE.rockCol], 8, true)
    r.x, r.y, r.z, r.baseY, r.hidden, r.lying = BLUE.rock[1], BLUE.rock[2], 0, BLUE.rock[2], false, true
    r.power, r.white, r.flash, r.dx, r.dy, r.alone = 0, 0, 0, 0, 0, true
    local body = r.body
    function r.body(self, tint)
        if (self.power > 0 or self.flash > 0) and not tint then
            BLUE.drawHeld(self)
        else
            body(self, tint)
        end
    end
    local draw = r.draw
    function r.draw(self)
        if self.lying then
            local x, y = math.floor(self.x + 0.5), math.floor(self.y + 0.5)
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.draw(BLUE.rocksImage, BLUE.rockQuad, x - 24, y - 44)
            if self.power > 0 or self.flash > 0 then -- the stone's light taking hold of it, still in the ground
                BLUE.drawHeld(self, true)
            else
                local k = require("src/gameplay/focusview").at(self.x, self.y)
                if k > 0.01 then -- clear in the focus, like the map's rocks
                    rockthrow.drawSeen(partsImage, MATES.quads[BLUE.rockCol], x, y, k, BLUE.rockGlow, 24, 44)
                end
            end
        else
            draw(self)
        end
    end
    BLUE.rockActor = r
    BLUE.rockBlock = addBlock(BLUE.rock[1] - 7, BLUE.rock[2] - 4, 14, 4)
    local s = { x = 0, y = 0, z = 0, baseY = 0, hidden = false, glow = 0, out = false, trail = {}, flare = 0 }
    function s.draw(self)
        if self.out then
            BLUE.drawLink()
            local rim = BLUE.focus and (0.55 + 0.45 * require("src/gameplay/focusview").beat()) or 0
            BLUE.drawStone(self.x, self.y - self.z, 1, self.trail, self.flare, self.ring, rim)
        elseif self.glow > 0.01 then
            local x, y = BLUE.pocket()
            BLUE.drawPouch(x, y, self.glow)
        end
    end
    BLUE.stone = s
    -- Kane's own look flickering into focus with the stone's (his focus sheet over his frame; a: how much), drawn
    -- right over him (its baseY just under his feet, chase.update)
    local kl = { x = 0, y = 0, baseY = 0, hidden = false, a = 0 }
    function kl.draw(self)
        if self.a > 0.01 and not player.pose and player.anim and player.spriteSheetfocus then
            love.graphics.setShader()
            love.graphics.setColor(1, 1, 1, math.min(1, self.a))
            player.anim:draw(player.spriteSheetfocus, player.x + 6, player.y - 6, nil, 1, 1, 16, 30.5)
            love.graphics.setColor(1, 1, 1, 1)
            require("src/gameplay/focusview").resume()
        end
    end
    BLUE.kaneLook = kl
    objectsManager.actors[#objectsManager.actors + 1] = r
    objectsManager.actors[#objectsManager.actors + 1] = s
    objectsManager.actors[#objectsManager.actors + 1] = kl
    BLUE.cracks, BLUE.lifted, BLUE.step, BLUE.home, BLUE.down, BLUE.boulder = {}, {}, nil, false, false, nil
    BLUE.charging, BLUE.plan, BLUE.cam, BLUE.focus, BLUE.linkState = false, nil, false, nil, nil
    BLUE.flick, BLUE.lk, BLUE.kv = nil, nil, nil
    BLUE.deadline, BLUE.goTime = math.huge, nil
    require("src/gameplay/focusview").partial = nil
end

-- Back on the road after the fight on the rim (its end, or ctrl + alt + F1): it has looked at Kane, and it turns from
-- him back to the master, who it isn't done with: its eyes light, its power stirs the ground at its feet, and it walks
-- off along the ledge to the rim over him (part.updateFlee, BLUE.walkToRim), in view, the trees in front of it fading as
-- for him (seeThrough). Kane's fear goes; he has until BLUE.deadline to get to the next stairs' head (or it rides at
-- him). `delay`: s until it turns
function BLUE.goForMaster(delay)
    local F = figure
    local kx, ky = kane()
    phase = "flee"
    player.fear = nil
    LEDGE.eyesOn = false
    BLUE.lk, BLUE.kv = nil, nil
    BLUE.deadline = clock + math.max(0, BLUE.top - ky) / LEDGE.pace + BLUE.budget
    race.trail, race.ki, race.scan, race.fv, race.wait = { { kx, ky } }, 1, 0, 0, delay or 0.35
    F.seeThrough, F.face = true, master
    spawn(function()
        wait(race.wait)
        eyes = 1
        fx.ring(F.x, F.y, 3, 18, 0.5, 0.25, GLOW, 0.7)
        fx.play("rip", F.x, F.y, 0.35, 0.55)
        for _ = 1, 5 do
            fx.bit(F.x + fx.rand(-8, 8), F.y + fx.rand(-2, 2), 0, 0, 0, fx.rand(30, 60), fx.pick(fx.SOIL), 0.5,
                { bounce = 0.3 })
        end
    end)
end

-- the figure on its way to the rim over the master (BLUE.edge), once it has turned to him (race.wait), its steps
-- bobbing (a pixel even when it walks slowly): at the pace that has it where its boulder comes up (`onto` px before the
-- rim) at goTime, between BLUE.pace's. True once it is there
function BLUE.walkToRim(goTime, dt)
    local F, E = figure, BLUE.edge
    if race.wait > 0 then
        race.wait = race.wait - dt
        return false
    end
    local rest = gap(F, E[1], E[2])
    if rest <= BLUE.onto then
        F.z = 0
        return true
    end
    local want = (rest - BLUE.onto) / math.max(0.25, goTime - clock)
    local v = figureSpeed(math.max(BLUE.pace[1], math.min(BLUE.pace[2], want)), rest, dt)
    moveTowards(F, E[1], E[2], v, dt)
    F.z = math.abs(math.sin(clock * (6 + v / 12))) * math.max(1, math.min(1.5, v / 60))
    return false
end

-- At the stairs' head: the scene has him (from part.updateFlee)
function BLUE.start()
    local kx, ky = kane()
    local v = BLUE.kv or 80
    if cliffs.isStairs(kx, ky) then
        v = v * 2 -- the stairs halve his pace: on the flat he goes twice that
    end
    BLUE.v0 = math.max(60, math.min(125, v))
    phase = "blue"
    danger = 0
    takeControl()
    BLUE.base = cliffs.levelAt(master.x, master.y)
    spawn(BLUE.scene)
end

-- his pace walking on down (px/s on the flat; half that on the stairs): the pace he came, easing to a slow walk over
-- the last few steps
function BLUE.paceAt(y, ty, v0)
    local u = math.max(0, math.min(1, 1 - (ty - y) / BLUE.slowOver))
    return lerp(v0, BLUE.slowTo, u * u * (3 - 2 * u))
end

-- where he stops: at the stairs' foot (BLUE.stopY), or a step on if he is already past it
function BLUE.stopAt(ky)
    return math.max(BLUE.stopY, ky + 8)
end

-- how long his walk on down takes (for the figure's pace)
function BLUE.walkTime(kx, ky, v0)
    local x = math.max(BLUE.lane[1], math.min(BLUE.lane[2], kx))
    local t, ty = 0, BLUE.stopAt(ky)
    while ky < ty - 0.5 and t < 5 do
        local flat = BLUE.paceAt(ky, ty, v0)
        ky = ky + (cliffs.isStairs(x, ky) and flat * 0.5 or flat) / 60
        t = t + 1 / 60
    end
    return t
end

-- he walks on down by himself, down the middle of the stairs to BLUE.stopY (whatever the player does: he doesn't stop
-- because the player stops to look); the camera goes with him, closing in a little (the figure on its way to the master
-- shows at the pull. Framing it here too was tried on 2026-12-26: the camera went up to it and back down onto him for
-- the first flicker within half a second)
function BLUE.walkDown(v0)
    local kx, ky = kane()
    local ty, tx = BLUE.stopAt(ky), math.max(BLUE.lane[1], math.min(BLUE.lane[2], kx))
    while true do
        kx, ky = kane()
        local d = dist(kx, ky, tx, ty)
        if d < 0.5 then
            break
        end
        local flat = BLUE.paceAt(ky, ty, v0)
        local v = cliffs.isStairs(kx, ky) and flat * 0.5 or flat
        local step = math.min(d, v * frameDt)
        local vx, vy = (tx - kx) / d, (ty - ky) / d
        -- he runs on if he came running (and has the run), else walks, his steps slowing with him
        local kind = (flat > 112 and player.animations.run_down) and "run" or "walk"
        kaneAnim(kind, player.dirFromVector(vx, vy))
        kaneAt(kx + vx * step, ky + vy * step)
        player.anim:update(frameDt * (kind == "run" and 1 or math.max(0.6, math.min(1.5, flat / 80))))
        look(kx, ky - 14, 8, BLUE.walkZoom)
        coroutine.yield()
    end
end

function BLUE.scene()
    BLUE.t0, BLUE.charging, BLUE.plan = clock, false, nil
    do -- when the stone will come out: his walk on down, then the stone's attention, its pull, the master seeing it
        local kx, ky = kane()
        BLUE.goTime = clock + BLUE.walkTime(kx, ky, BLUE.v0) + BLUE.toStone + BLUE.lead
    end
    -- The figure doesn't care what the stone wants, and never stops: it walks on along the ledge to the rim over the
    -- master (it turned back to him at the end of the fight on the rim), at a pace that has it there at BLUE.goTime (set
    -- again when the stone comes out); where its next step comes down there a boulder comes up out of the ground, it
    -- steps onto it and goes
    spawn(function()
        while not BLUE.walkToRim(BLUE.goTime, frameDt) do
            coroutine.yield()
        end
        BLUE.charging = true
        BLUE.charge()
    end)
    BLUE.attention()
    BLUE.step = "stone"
    spawn(BLUE.director)
    wait(0.25) -- the camera on its way to him
    BLUE.work()
end

-- 1. He walks on down by himself (BLUE.walkDown), calmly (the stone's first flickers came in the fight on the rim:
-- BLUE.sad), the figure in view on its way to the master, and as he stops at their foot its focus flickers out round his
-- pouch and falls back (BLUE.flicker), the biggest yet, with a shake in his pouch; he looks down at it: "...?". 2. The
-- next pulls: its focus reaches out from him towards the master ("this way"), and he is drawn a step after it. 3. The
-- master pushes himself up on his elbow: he sees it coming along the ledge for the rim over him, and Kane looks up after
-- it. (If the figure is on its way already, the rest is left out.)
function BLUE.attention()
    local M, F = master, figure
    local function on(t) -- waits t s, unless the figure has started its charge
        local s = 0
        while s < t and not BLUE.charging do
            coroutine.yield()
            s = s + frameDt
        end
        return not BLUE.charging
    end
    BLUE.step = "attention"
    local function try(i, dirx, diry)
        local c = BLUE.flicks[i]
        local px, py = BLUE.pocket()
        fx.play("buzz", px, py, c.volume, 1)
        BLUE.flicker(c, dirx, diry)
    end
    BLUE.walkDown(BLUE.v0)
    kaneAnim("idle", "down")
    if not on(0.12) then
        return
    end
    local kx, ky = kane()
    try(1)
    BLUE.who = { x = kx, y = ky, z = 0, r = 0 }
    spawn(function() -- it makes him a little dizzy: the view sways
        during(0.7, function(p)
            if not BLUE.charging then
                look(kx + math.sin(p * math.pi * 3) * 2.5 * (1 - p), ky - 12, 8, 1.6)
            end
        end)
    end)
    if not on(0.2) then
        return
    end
    say(BLUE.who, "...?", { cps = 8, hold = 0.6 })
    if not on(0.5) then
        return
    end
    -- 2. its focus reaches out from him towards the master, and he is drawn a step after it; the camera follows the
    -- pull to the master, lying where the slab threw him, and the figure coming along the ledge for the rim over him
    do
        local dx, dy = M.x - kx, M.y - ky
        local d = math.max(1, math.sqrt(dx * dx + dy * dy))
        try(2, dx / d, dy / d)
    end
    kaneAnim("idle", "left")
    BLUE.step = "master"
    local cam = true
    spawn(function()
        while cam and not BLUE.charging do
            BLUE.frame({ BLUE.boxOf("kane"), BLUE.boxOf(M, "elbow"), BLUE.boxOf(F) }, 2.2, 1.3)
            coroutine.yield()
        end
    end)
    during(0.15, function(p) kaneAt(kx - 3 * math.sin(p * math.pi / 2), ky) end)
    -- 3. the master pushes himself up on his elbow, and holds himself there, trembling: he sees it come...
    spawn(function()
        local r0 = M.r
        during(0.35, function(p) M.r = lerp(r0, BLUE.elbow, 1 - (1 - p) ^ 2) end)
        while not BLUE.charging do
            M.r = BLUE.elbow + 0.018 * math.sin(clock * 29)
            coroutine.yield()
        end
    end)
    on(0.35)
    -- ...and Kane looks up after it, on its way along the ledge
    BLUE.step = "sees"
    kaneAnim("idle", "up_left")
    on(BLUE.see)
    cam = false
    kaneAnim("idle", "left")
end

-- the camera from when the stone comes out until the rock meets the boulder: close on Kane and the rock while the
-- stone comes out and takes hold of it; then (the rock held, and the charge) on Kane, the master, the rock and the
-- figure (on its boulder), zoomed out as far as it takes
function BLUE.director()
    BLUE.cam = true
    while BLUE.cam do
        if BLUE.step == "stone" then
            BLUE.frame({ BLUE.boxOf("kane"), BLUE.boxOf(BLUE.rockActor, true) }, 3, BLUE.closeZoom)
        else
            BLUE.frame({ BLUE.boxOf("kane"), BLUE.boxOf(master, "elbow"), BLUE.boxOf(BLUE.rockActor, true),
                BLUE.boxOf(figure) }, BLUE.charging and 4 or 2.5, 1.25)
        end
        coroutine.yield()
    end
end

-- its light streams from the stone to the rock while it works it (rate: how strongly, 100 = full; it flows faster
-- the stronger): called every frame, it keeps BLUE.drawLink on, which fades in when it starts and out when it stops
function BLUE.stream(rate)
    local L = BLUE.linkState
    if not L or clock - L.last > 0.2 then
        L = { start = clock }
        BLUE.linkState = L
    end
    L.last, L.want, L.speed = clock, math.min(1, rate / 100), 140 + rate
end

-- the stream: motes of its light flowing along the line from the stone to the rock (each at its own place and pace,
-- so it never strobes), wavering a little, faint where they leave the stone and where they reach the rock. It ties
-- the two together, so the eye goes from the glowing rock back to the stone over his hand
BLUE.RIM = { { -1, -2, 3 }, { -2, -1, 1 }, { 2, -1, 1 }, { -3, 0, 1 }, { 2, 0, 1 }, { -2, 1, 1 }, { 2, 1, 1 },
    { -1, 2, 3 } }
function BLUE.drawLink()
    local L, S, R = BLUE.linkState, BLUE.stone, BLUE.rockActor
    if not (L and R) then
        return
    end
    local a = L.want * math.max(0, 1 - (clock - L.last) / 0.12) * math.min(1, (clock - L.start) / 0.25)
    if a <= 0.01 then
        return
    end
    local x0, y0 = S.x, S.y - S.z
    local x1, y1 = R.x + (R.dx or 0), R.y + (R.dy or 0) - R.z - 6
    local dx, dy = x1 - x0, y1 - y0
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 6 then
        return
    end
    local nx, ny = -dy / d, dx / d
    local tail = 2.5 / d -- each mote has a fainter tail behind it, towards the stone
    love.graphics.setShader()
    for i = 1, math.floor(d / 2.5) do
        local h1 = (math.sin(i * 12.9898) * 43758.5453) % 1
        local h2 = (math.sin(i * 78.233) * 12543.613) % 1
        local u = (h1 + clock * L.speed * (0.8 + 0.4 * h2) / d) % 1
        local k = a * (0.75 + 0.25 * math.sin(clock * 37 + i * 2.1))
        for j = 1, 0, -1 do
            local v = math.max(0, u - j * tail)
            local w = math.sin(v * math.pi)
            local off = 1.6 * w * math.sin(v * 11 - clock * 5 + i * 0.7)
            love.graphics.setColor(GLOW[1], GLOW[2], GLOW[3], math.min(1, k * (0.2 + 0.8 * w) * (j == 1 and 0.45 or 1)))
            love.graphics.rectangle("fill", math.floor(x0 + dx * v + nx * off + 0.5),
                math.floor(y0 + dy * v + ny * off + 0.5), 1, 1)
        end
    end
    love.graphics.setColor(1, 1, 1, 1)
    require("src/gameplay/focusview").resume()
end

-- 4. The stone comes out of his pouch, up over his hand (BLUE.hand), and its focus tries to take hold (BLUE.tryFocus).
-- From there, at a distance (like the figure), it works the rock lying near him the way the hero's power throws stone,
-- only weaker: its light streams to it, a ring runs over the ground round it, it trembles and lights up, tears free and
-- rises, and is held there, bobbing in its light, ready, while the figure walks on to the rim. When the figure charges
-- (BLUE.plan, from BLUE.save) it gathers, turning white, and is blasted into the boulder's side.
function BLUE.work()
    local S, R, B = BLUE.stone, BLUE.rockActor, BLUE
    BLUE.step = "stone"
    local function len(t) -- what is left takes less time once the figure is on its way (it doesn't wait)
        return BLUE.charging and math.min(t, B.quick) or t
    end
    local kx, ky = kane()
    local px, py = BLUE.pocket()
    local o = B.hand[player.dir] or B.hand.left
    local from = { px, ky + 1, ky + 1 - py }         -- the stone leaves his pouch...
    local hand = { kx + o[1], ky + 1, 1 - o[2] }     -- ...to float over his hand
    local Rx, Ry = R.x, R.y
    local function hover() -- over his hand, bobbing in its light
        S.x, S.y, S.z = hand[1], hand[2], hand[3] + 0.6 * math.sin(clock * 9)
        BLUE.ageTrail(S)
    end
    if not BLUE.charging then -- the figure at the rim BLUE.lead s from now
        BLUE.goTime = clock + B.lead
    end
    -- out of the pouch: a flash, a ring, and its focus bursts out from it
    S.out, S.trail, S.glow, S.flare, S.ring = true, {}, 0, 1, 0
    S.x, S.y, S.z = from[1], from[2], from[3]
    fx.ring(kx, ky, 2, 14, 0.5, 0.3, GLOW, 0.8)
    fx.play("buzz", px, py, 1, 1)
    fx.play("launch", px, py, 0.25, 1.8)
    BLUE.tryFocus()
    during(len(B.out), function(p)
        local e = p * p * (3 - 2 * p)
        S.x, S.y = lerp(from[1], hand[1], e), hand[2]
        S.z = lerp(from[3], hand[3], e) + 3 * math.sin(p * math.pi)
        S.trail[#S.trail + 1] = { x = S.x, y = S.y - S.z, age = 0 }
        BLUE.ageTrail(S)
    end)
    -- its light takes hold of the rock: it streams from the stone to it, a ring runs over the ground round it, it
    -- trembles, its outline flickers on; the focus pushes out as far as the rock. It rips free as it lifts
    S.flare = 1
    BLUE.surge(120, 0.8, 92, 0.62)
    fx.ring(Rx, Ry, 8, 24, 0.45, 0.5, GLOW, 0.7)
    for side = -1, 1, 2 do
        fx.dust(Rx + side * 7, Ry + 1, side * fx.rand(6, 12), fx.rand(-2, 2), fx.rand(0.4, 0.6))
    end
    local grip, ripped = len(B.grip), false
    during(grip, function(p)
        hover()
        BLUE.stream(90)
        R.power = math.min(1, 0.25 + p) * ((math.floor(clock * 30) % 2 == 0) and 1 or 0.5)
        R.dx = (math.floor(clock * 50) % 2 == 0) and 0 or 1
        if not ripped and (1 - p) * grip <= 0.18 then
            ripped = true
            fx.play("rip", Rx, Ry, 0.6, 1.25)
        end
    end)
    -- it tears free and rises: its hollow stays, crumbs fall off it, loose pebbles float up beside it; the focus
    -- pushes out further
    R.lying, R.dx = false, 0
    if world:hasItem(B.rockBlock) then
        world:remove(B.rockBlock)
    end
    local bed = SLAB.addBed(Rx, Ry, { { partsImage, B.bedQuads[1], -24, -44 }, { partsImage, B.bedQuads[2], -24, -44 } })
    bed.a = 1
    fx.ring(Rx, Ry, 9, 26, 0.45, 0.5, GLOW, 0.35)
    for i = 1, 4 do
        local a = (i - 0.5) / 4 * math.pi * 2
        fx.dust(Rx + math.cos(a) * 7, Ry + math.sin(a) * 2, math.cos(a) * fx.rand(14, 24), math.sin(a) * 6)
    end
    local floaters = {}
    for _ = 1, 3 do
        floaters[#floaters + 1] = fx.bit(Rx + fx.rand(-12, 12), Ry + fx.rand(0, 4), 0, 0, 0, 0, fx.pick(fx.PEBBLES), 99,
            { hover = fx.rand(3, 7), phase = fx.rand(0, 6.28), held = true })
    end
    BLUE.surge(160, 0.85, 120, 0.7)
    during(len(B.lift), function(p)
        hover()
        BLUE.stream(90)
        R.z = B.liftPx * BLUE.overshoot(p)
        R.power = 0.85 + 0.15 * math.sin(clock * 9)
        if math.random() < 0.5 then
            fx.bit(Rx + fx.rand(-7, 7), Ry, math.max(0, R.z - 1), fx.rand(-4, 4), fx.rand(-2, 2), 0, fx.pick(fx.SOIL), 0.6,
                { bounce = 0 })
        end
    end)
    -- held there, bobbing in its light, until the figure is on its way and the time comes to gather it
    if not BLUE.charging then
        BLUE.step = "held"
    end
    while not (BLUE.plan and clock >= BLUE.plan.shot - B.gather) do
        hover()
        BLUE.stream(50)
        R.z = B.liftPx + 0.8 * math.sin(clock * 7)
        R.power = 0.85 + 0.15 * math.sin(clock * 9)
        coroutine.yield()
    end
    -- it gathers: bobbing, turning white, pulled back a little towards the stone, trembling at the end; motes of light
    -- fly into it, the charge sound peaks as it goes, and Kane's look flickers into focus
    local P = BLUE.plan
    local Hx, Hy, Hz = P.H[1], P.H[2], P.H[3]
    local rdx, rdy = Hx - Rx, Hy - Ry
    local rdl = math.max(1, math.sqrt(rdx * rdx + rdy * rdy))
    local g0, motes, charged = clock, 0, false
    local span = math.max(0.05, P.shot - g0)
    while clock < P.shot do
        local p = math.min(1, (clock - g0) / span)
        local e = p * p * (3 - 2 * p)
        hover()
        BLUE.stream(120)
        R.z = B.liftPx + math.sin(clock * 11) * 0.8
        R.power, R.white = 1, p * p * 0.6
        R.dx, R.dy = -rdx / rdl * 2 * e, -rdy / rdl * 2 * e
        if p > 0.5 and math.random() < 0.5 then
            R.dx = R.dx + (math.random() < 0.5 and -1 or 1)
        end
        if not charged and P.shot - clock <= 0.33 then
            charged = true
            fx.play("charge", Rx, Ry, 0.45, 1)
        end
        motes = motes + frameDt * 120
        while motes >= 1 do
            motes = motes - 1
            local a, d, life = fx.rand(0, math.pi * 2), fx.rand(12, 20), 0.1
            local mx, my, mz = Rx + math.cos(a) * d, Ry + math.sin(a) * d * 0.4, R.z + 6 + math.sin(a) * d * 0.5
            fx.bit(mx, my, mz, (Rx - mx) / life, (Ry - my) / life, (R.z + 6 - mz) / life, GLOW, life, { gravity = 0 })
        end
        if math.random() < frameDt * 6 then
            BLUE.kaneLook.a = math.max(BLUE.kaneLook.a, 0.7)
        end
        coroutine.yield()
    end
    -- blasted away: a small shockwave over the ground, a white burst, dust, a faint pulse at his feet, the pebbles blown
    -- along, a little shake (the ult's launch, weaker); the focus takes hold of everything for that moment
    R.flash, R.white, R.dx, R.dy = 1, 0.3, 0, 0
    R.ghosts = {}
    S.ring, S.flare = 0, 1
    BLUE.surge("far", 0.95, "far", 0.9)
    BLUE.kaneLook.a = 1
    fx.ring(Rx, Ry, 8, 30, 0.5, 0.3, GLOW, 0.65)
    fx.ring(Rx, Ry - R.z - 6, 2, 14, 0.8, 0.14, { 1, 1, 1 }, 0.7)
    for i = 1, 4 do
        local a = (i - 0.5) / 4 * math.pi * 2
        fx.dust(Rx + math.cos(a) * 7, Ry + math.sin(a) * 2, math.cos(a) * fx.rand(30, 50) - rdx / rdl * 14,
            math.sin(a) * fx.rand(12, 20) - rdy / rdl * 14, fx.rand(0.4, 0.6))
    end
    fx.ring(kx, ky, 3, 12, 0.45, 0.3, GLOW, 0.4)
    for _, b in ipairs(floaters) do
        b.held, b.hover = nil, nil
        b.vx, b.vy = rdx / rdl * fx.rand(80, 160) + fx.rand(-20, 20), rdy / rdl * fx.rand(80, 160)
        b.vz, b.life, b.age, b.bounce = fx.rand(20, 50), fx.rand(0.6, 0.9), 0, 0.3
    end
    fx.shake(0.2)
    fx.play("launch", Rx, Ry, 0.55, 1.15)
    -- at the boulder, its afterimages behind it
    local rockGhost = 0
    while clock < P.hit do
        local p = math.min(1, (clock - P.shot) / B.shot)
        local e = p ^ 1.15
        BLUE.place(R, lerp(Rx, Hx, e), lerp(Ry, Hy, e), lerp(B.liftPx, Hz, e))
        R.power, R.white = 1 - 0.3 * p, 0.3 * (1 - p)
        if rdl * e - rockGhost >= 9 then
            rockGhost = rdl * e
            table.insert(R.ghosts, { x = math.floor(R.x + 0.5), y = math.floor(R.y + 0.5),
                z = math.floor(R.z + 0.5), r = 0, age = 0 })
        end
        RACE.ageGhosts(R)
        hover()
        coroutine.yield()
    end
end

-- The stone's focus tries to take hold (focusview.partial; the user, 2026-12-24: the ult's effect, focus, "like it
-- wants to work but it doesnt really work"). The look of focus mode bursts out from the stone and stalls; with each pull
-- of the stone (BLUE.surge) it pushes further, holds a moment and falls back, never all the way; it wavers, its edge
-- breathing, and now and then it drops out for a frame or two. Kane's own look flickers into focus with it
-- (BLUE.kaneLook). When the rock is blasted away it takes hold of everything for that moment; then it breaks
-- (BLUE.focusBreak) and the colour floods back from the stone.
-- a flicker of its focus before it comes out (BLUE.flicks): it bursts out round his pouch, holds a moment and falls
-- back, fading, stuttering now and then; (dirx, diry): as it falls it reaches out that way, staying on him
function BLUE.flicker(c, dirx, diry)
    BLUE.flick = { t = 0, c = c, drop = 0, dirx = dirx or 0, diry = diry or 0 }
    if c.look then
        BLUE.kaneLook.a = math.max(BLUE.kaneLook.a, c.look)
    end
end

-- the stone feels the master being hit, in the fight on the rim (LEDGE.fight; BLUE.sad): a beat later a small, sad
-- flicker of its focus round Kane's pouch, leaning towards the master (or towards (tx, ty): where he is thrown) as it
-- falls back, a little bigger each time; `last`: as he is thrown off the ledge
function BLUE.sadFor(last, tx, ty)
    local S = BLUE.sad
    local delay = last and S.last.delay or S.delay
    if not last and BLUE.sadAt and clock + delay - BLUE.sadAt < S.gap then
        return
    end
    BLUE.sadAt = clock + delay -- (when it comes out: its end waits for it, LEDGE.fight)
    spawn(function()
        wait(delay)
        if phase ~= (last and "finale" or "ledge") then
            return
        end
        BLUE.sadN = (BLUE.sadN or 0) + 1
        local c = S.last
        if not last then
            local n = BLUE.sadN - 1
            c = { to = math.min(S.max, S.to + S.grow * n), str = S.str, rise = S.rise, hold = S.hold, fall = S.fall,
                drift = S.drift, volume = S.volume + S.louder * n }
        end
        local px, py = BLUE.pocket()
        local dx, dy = (tx or master.x) - px, (ty or master.y - 8) - py
        local d = math.max(1, math.sqrt(dx * dx + dy * dy))
        fx.play("buzz", px, py, c.volume, S.pitch)
        BLUE.flicker(c, dx / d, dy / d)
    end)
end

-- where a flicker spreads from: his pouch, where he is drawn this frame (so it sits on him however the camera moves);
-- the pouch's place by his facing eases over (BLUE.flickTick), so turning doesn't jerk it
function BLUE.flickAt()
    local k = BLUE.flick
    local kx, ky = kane()
    return kx + (k and k.ox or 0), ky + (k and k.oy or -10)
end

function BLUE.flickTick(dt)
    local k, view = BLUE.flick, require("src/gameplay/focusview")
    local c = k.c
    k.t = k.t + dt
    local o = BLUE.hip[player.dir] or { 0, -10 }
    local ease = math.min(1, dt * 20)
    k.ox, k.oy = k.ox and lerp(k.ox, o[1], ease) or o[1], k.oy and lerp(k.oy, o[2], ease) or o[2]
    local x, y = BLUE.flickAt()
    local reach, str, front, lean = nil, nil, nil, 0
    if k.t < c.rise then
        local p = k.t / c.rise
        reach, str, front = c.to * (1 - (1 - p) ^ 3), c.str, 1
    elseif k.t < c.rise + c.hold then
        reach, str, front = c.to, c.str, 1
    else
        local p = math.min(1, (k.t - c.rise - c.hold) / c.fall)
        if p >= 1 then
            BLUE.flick, view.partial = nil, nil
            return
        end
        local e = p * p * (3 - 2 * p)
        reach, str, front = c.to * (1 - 0.6 * e), c.str * (1 - e), 1 - e
        lean = (c.drift or 0) * (1 - (1 - p) ^ 2) -- reaching out towards the master (it stays on him)
    end
    if k.drop > 0 then -- it stutters: now and then it drops out for a frame or two
        k.drop = k.drop - dt
        str = str * 0.25
    elseif math.random() < dt * 4 then
        k.drop = fx.rand(0.03, 0.06)
    end
    reach = reach + 1.5 * math.sin(k.t * 23)
    view.partial = { x = x, y = y, at = BLUE.flickAt, reach = math.max(0, reach),
        strength = str * (0.9 + 0.1 * math.sin(k.t * 29)), lean = { k.dirx * lean, k.diry * lean },
        front = front * BLUE.flickFront, t = clock, ragged = BLUE.flickRagged, near = BLUE.flickNear }
end

function BLUE.tryFocus()
    BLUE.flick = nil
    BLUE.focus = { reach = 0, str = 0.75, front = 1, base = 46, baseStr = 0.55, t = 0, drop = 0,
        surge = { from = 0, to = 54, t = 0, rise = 0.18, str = 0.75 } }
    BLUE.kaneLook.a = 0.9
end

-- a pull of the stone: the focus pushes out to `to` px from it (or "far": past the view's corners) at strength str,
-- holds a moment, and falls back to `settle` px at settleStr
function BLUE.surge(to, str, settle, settleStr)
    local f = BLUE.focus
    if f and not f.flood then
        f.surge = { from = f.reach, to = to, t = 0, rise = 0.2, str = str }
        f.base, f.baseStr, f.front = settle, settleStr, 1
        f.full = to == "far" -- the shot: it holds, no dropping out now
        if f.full then
            f.drop = 0
        end
        BLUE.kaneLook.a = math.max(BLUE.kaneLook.a, 0.9)
    end
end

-- it breaks: the colour floods back from the stone
function BLUE.focusBreak()
    local f = BLUE.focus
    if f then
        f.flood, f.drop, f.str = 0, 0, math.max(f.str, 0.85)
    end
end

-- every frame while it tries (chase.update)
function BLUE.focusTick(dt)
    if not BLUE.focus then -- before it comes out: a flicker
        BLUE.flickTick(dt)
        return
    end
    local f, S = BLUE.focus, BLUE.stone
    local view = require("src/gameplay/focusview")
    f.t = f.t + dt
    local x, y
    if S.out then
        x, y = S.x, S.y - S.z
    else
        x, y = BLUE.pocket()
    end
    local far = view.farFrom(x, y)
    local function px(v)
        return v == "far" and far or v
    end
    if f.flood then
        f.flood = f.flood + dt
        local p = math.min(1, f.flood / 0.55)
        local flick = (math.floor(f.t * 30) % 3 == 0) and 0.6 or 1
        view.partial = { x = x, y = y, reach = far * p * p * (3 - 2 * p), strength = f.str * (1 - 0.5 * p) * flick,
            front = 0.8 * (1 - p), t = f.t, flood = true }
        if p >= 1 then
            BLUE.focus, view.partial = nil, nil
        end
        return
    end
    local reach, str = px(f.base), f.baseStr
    local s = f.surge
    if s then
        s.t = s.t + dt
        local to = px(s.to)
        if s.t < s.rise then
            local p = s.t / s.rise
            reach, str = lerp(s.from, to, 1 - (1 - p) ^ 3), s.str
        elseif s.t < s.rise + 0.12 then
            reach, str = to, s.str
        else
            local p = math.min(1, (s.t - s.rise - 0.12) / 0.55)
            local e = p * p * (3 - 2 * p)
            reach, str = lerp(to, px(f.base), e), lerp(s.str, f.baseStr, e)
            if p >= 1 then
                f.surge = nil
            end
        end
    end
    -- it wavers: its edge breathes, its strength wobbles, now and then it drops out for a frame or two (and his look
    -- with it), now and then his look flickers on
    reach = reach + 3 * math.sin(f.t * 17) + 2 * math.sin(f.t * 41)
    if f.drop > 0 then
        f.drop = f.drop - dt
        str = str * 0.3
    elseif not f.full and math.random() < dt * 2.5 then
        f.drop = fx.rand(0.03, 0.08)
        BLUE.kaneLook.a = 0
    elseif math.random() < dt * 1.5 then
        BLUE.kaneLook.a = math.max(BLUE.kaneLook.a, 0.55)
    end
    str = str * (0.9 + 0.1 * math.sin(f.t * 29))
    f.front = math.max(0.35, f.front - dt * 1.4)
    f.reach, f.str = reach, str
    view.partial = { x = x, y = y, reach = math.max(0, reach), strength = str, front = f.front, t = f.t }
end

-- 5. Not caring what the stone does: where its next step comes down the ground tears open and a boulder comes up out of
-- it (as when it rides at Kane); it steps up onto it as it comes, and without a stop flies up and charges at the master
function BLUE.charge()
    local F = figure
    BLUE.step = "charge"
    local E = BLUE.edge
    local L0 = math.max(BLUE.base, cliffs.levelAt(E[1], E[2]))
    local fx0, fy0, fz0 = F.x, F.y, F.z
    eyes, F.flash = 1, 0.12
    local s = SLAB.make()
    BLUE.boulder = s
    s.x, s.y, s.z, s.baseY, s.hidden, s.glow = E[1], E[2] - 0.5, -24, E[2] - 0.5, false, 0.7
    local bed = SLAB.addBed(E[1], E[2] - 0.5, { { partsImage, SLAB.bedQuads[1], -24, -44 },
        { partsImage, SLAB.bedQuads[2], -24, -44 } })
    fx.play("rip", E[1], E[2], 0.9, 0.7)
    fx.ring(E[1], E[2], 4, 30, 0.5, 0.35, GLOW, 0.9)
    fx.shake(0.35)
    for _ = 1, 10 do
        fx.bit(E[1] + fx.rand(-12, 12), E[2] + fx.rand(-3, 3), 1, fx.rand(-40, 40), fx.rand(-15, 15), fx.rand(40, 100),
            fx.pick(fx.SOIL), fx.rand(0.5, 0.9), { bounce = 0.3 })
    end
    during(SLAB.up * 0.8, function(p)
        s.z = lerp(-24, SLAB.hover, 1 - (1 - p) ^ 3)
        bed.a = math.min(1, p * 4)
        local e = p * p * (3 - 2 * p)
        F.x, F.y = lerp(fx0, s.x, e), lerp(fy0, s.y + 0.5, e)
        F.z = math.max(fz0 * (1 - p), (s.z + SLAB.top) * e)
        F.r = 0
    end)
    BLUE.ride(s)
    fx.play("launch", s.x, s.y, 0.7, 0.9)
    fx.ring(s.x, s.y, 4, 40, 0.5, 0.3, GLOW, 0.9)
    s.ghosts = {}
    BLUE.save(s, L0)
end

-- a rock coming up out of the ground the way the hero's power lifts it: fast, a little past where it stops, back
function BLUE.overshoot(p)
    return 1 + 2.7 * (p - 1) ^ 3 + 1.7 * (p - 1) ^ 2
end

-- 5. It charges at him: up at once, then down at him faster and faster, leaning into it, its afterimages behind it.
-- Where it is BLUE.hitAt of the way the stone's rock meets it: BLUE.plan tells BLUE.work when to blast it away (shot,
-- on the scene's clock) and where it strikes (H: its east side, its middle). One clock, so they meet.
function BLUE.save(s, L0)
    local M, F, B = master, figure, BLUE
    local up0 = cliffs.HEIGHT * (L0 - B.base)
    local A = { s.x, s.y + up0, s.z + up0 }          -- where it starts, on the master's level
    local Aim = { M.x - 14, M.y, 8 }                 -- at him: his middle (he lies with his head to the west)
    local T = math.max(B.T[1], B.T[2] + dist(A[1], A[2] - A[3], Aim[1], Aim[2] - Aim[3]) / B.T[3])
    local dirX = Aim[1] < A[1] and -1 or 1
    local function along(u) -- where it is u (0-1) along its charge
        local e = u ^ 1.4
        local rise = B.rise * (1 - (1 - math.min(1, u / 0.3)) ^ 2) * (1 - e) ^ 0.7
        return lerp(A[1], Aim[1], e), lerp(A[2], Aim[2], e), lerp(A[3], Aim[3], e) + rise
    end
    local tHit = T * B.hitAt ^ (1 / 1.4)
    local I = { along(tHit / T) }                    -- where they meet
    BLUE.plan = { shot = clock + tHit - B.shot, hit = clock + tHit, H = { I[1] + 7, I[2], I[3] + 5 } }
    local t, travelled, lastGhost = 0, 0, 0
    local lx, ly = s.x, s.y - s.z
    while t < tHit do
        local u = t / T
        BLUE.place(s, along(u))
        BLUE.ride(s)
        F.r = dirX * 0.22 * math.min(1, u * 4)
        local sx, sy = s.x, s.y - s.z
        travelled = travelled + dist(lx, ly, sx, sy)
        lx, ly = sx, sy
        if travelled - lastGhost >= SLAB.trail then
            lastGhost = travelled
            table.insert(s.ghosts, { x = math.floor(s.x + 0.5), y = math.floor(s.y + 0.5),
                z = math.floor(s.z + 0.5), r = F.r, age = 0 })
        end
        RACE.ageGhosts(s)
        -- the master sees it come: he lifts his head, then shrinks back (there is nothing he can do)
        M.r = lerp(M.r, u < 0.5 and -1.2 or -1.42, math.min(1, frameDt * 6))
        coroutine.yield()
        t = t + frameDt
    end
    BLUE.impact(s, I, dirX)
end

-- the first of these spots (offsets from x, y) where nothing would be drawn over what lands there, lying (its head
-- west) or standing up 6 px west of it: no tree, building or rock in front of it (objectsManager.covered, from their
-- pictures; until 2026-12-26 only a box round each tree's trunk was checked, and a wide crown could still cover it, the
-- user saw)
function BLUE.openSpot(x, y, offsets)
    for _, o in ipairs(offsets) do
        local px, py = x + o[1], y + o[2]
        if not objectsManager.covered(px, py, -1.5) and not objectsManager.covered(px - 6, py, 0) then
            return px, py
        end
    end
    return x + offsets[1][1], y + offsets[1][2]
end

-- the hole the boulder makes where it comes down beside the master (pit.png mirrored, so its soil is thrown on west,
-- the way it was going): the ground under everything standing, its front rim drawn over the boulder's foot, its cracks
-- lit with the power
function BLUE.pit(x, y)
    local bed = SLAB.addBed(x, y, { { LEDGE.pitImage, LEDGE.pitQuads[0], -48, -48, 96 } })
    bed.a, bed.glow, bed.glowQuad = 1, 1, LEDGE.pitQuads[2]
    local lip = { x = x, y = y, baseY = y + 1, hidden = false }
    function lip.draw(self)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.draw(LEDGE.pitImage, LEDGE.pitQuads[1], math.floor(self.x + 0.5) + 48, math.floor(self.y + 0.5) - 48,
            0, -1, 1)
    end
    objectsManager.actors[#objectsManager.actors + 1] = lip
    return bed
end

-- 5. They meet: the boulder is knocked just off its course, on past his head, and slams down into the ground beside
-- him (BLUE.miss px from his head); the figure is thrown off, the rock bounces back and drops, and the stone sinks back
-- into his pouch, warm. Then the figure gets up, and for the first time it is angry.
function BLUE.impact(s, I, dirX)
    local M, F, S, R = master, figure, BLUE.stone, BLUE.rockActor
    BLUE.step = "saved"
    BLUE.cam = false
    BLUE.focusBreak()
    local ix, iy, iz = s.x, s.y, s.z
    R.flash, R.white = 0, 0
    hitStop(0.12)
    SLAB.flash = 0.6
    F.flash, F.air = 0.12, true
    eyes = 3 -- (knocked senseless a moment)
    fx.shake(1.0)
    fx.play("stone", ix, iy, 1, 0.75)
    fx.ring(ix, iy, 4, 40, 0.5, 0.35, GLOW, 0.9)
    fx.ring(ix + 6, iy - iz - 10, 2, 20, 1, 0.16, { 1, 1, 1 }, 0.9)
    fx.star(ix + 8, iy - iz - 10)
    fx.chips(ix + 6, iy, iz + 10, 10, -dirX, 0.1, 140)
    -- where it comes down: past his head (he lies with it to the west), BLUE.miss px from it
    local D = { M.x - 31 - BLUE.miss - 13, M.y + 3 }
    -- the boulder, knocked just off its course: on past his head and down into the ground
    spawn(function()
        local x0, gy0, gz0 = BLUE.plane(s)
        local r0 = F.r
        during(0.18, function(p)
            BLUE.place(s, lerp(x0, D[1], p), lerp(gy0, D[2], p), gz0 * (1 - p * p))
            BLUE.ride(s)
            F.r = lerp(r0, -0.45, p) -- reeling
            RACE.ageGhosts(s)
        end)
        hitStop(0.07)
        fx.shake(1.2)
        fx.play("land", D[1], D[2], 1, 0.6)
        fx.play("stone", D[1], D[2], 0.8, 0.55)
        local pit = BLUE.pit(D[1], D[2] + 4)
        s.x, s.y, s.z, s.baseY, s.ghosts = D[1], D[2], -2, D[2], {} -- sunk into it
        fx.ring(D[1], D[2], 6, 50, 0.5, 0.45, GLOW, 0.9)
        fx.chips(D[1], D[2], 4, 8, -1, 0.2, 110)
        for k = 1, 10 do
            local a = k / 10 * math.pi * 2
            fx.dust(D[1] + math.cos(a) * 12, D[2] + math.sin(a) * 4, math.cos(a) * fx.rand(30, 50) - 12,
                math.sin(a) * fx.rand(10, 18), fx.rand(0.5, 0.8), k % 2)
        end
        for _ = 1, 14 do -- soil thrown on west
            fx.bit(D[1] + fx.rand(-10, 10), D[2] + fx.rand(-3, 3), 2, -fx.rand(30, 90), fx.rand(-20, 20),
                fx.rand(50, 110), fx.pick(fx.SOIL), fx.rand(0.6, 1), { bounce = 0.3 })
        end
        addBlock(D[1] - 13, D[2] - 7, 26, 7)
        -- the figure, thrown off: on west, head over heels, down onto the grass
        spawn(function()
            local fx0, fy0, fz0, fr0 = F.x, F.y, F.z, F.r
            local tx, ty = BLUE.openSpot(D[1], D[2], { { -16, 30 }, { 8, 34 }, { -36, 20 }, { -32, -12 }, { -4, 44 },
                { 24, 22 }, { -52, 30 } })
            F.noShadow = true
            during(0.5, function(p)
                F.x, F.y = lerp(fx0, tx, p), lerp(fy0, ty, p)
                F.z = lerp(fz0, 0, p) + 14 * math.sin(p * math.pi)
                F.r = lerp(fr0, -1.5 - math.pi * 2, p)
            end)
            F.noShadow, F.air, F.z, F.r = false, false, 0, -1.5
            fx.play("soft", tx, ty, 0.8, 0.6)
            fx.shake(0.4)
            fx.dust(tx - 10, ty, -24, 0, 0.5)
            fx.dust(tx + 4, ty, 10, 2, 0.4)
            during(0.25, function(p)
                F.x = tx - 6 * math.sin(p * math.pi / 2)
                F.z = 3 * math.sin(p * math.pi)
            end)
            F.z = 0
            BLUE.down = true
        end)
        during(1.2, function(p)
            pit.glow = 1 - p
            s.glow = 0.7 * (1 - p)
        end)
        s.glow = 0
    end)
    -- the rock bounces back off it and drops
    spawn(function()
        local x0, gy0, gz0 = BLUE.plane(R)
        local tx, ty = BLUE.openSpot(I[1], I[2], { { -dirX * 80, 5 }, { -dirX * 60, 20 }, { -dirX * 100, 0 },
            { -dirX * 44, 12 } })
        during(0.5, function(p)
            BLUE.place(R, lerp(x0, tx, p), lerp(gy0, ty, p), lerp(gz0, 0, p) + 12 * math.sin(p * math.pi))
            RACE.ageGhosts(R)
        end)
        R.z, R.baseY, R.ghosts = 0, R.y, {}
        fx.play("skid", R.x, R.y, 0.6, 1.2)
        fx.dust(R.x - dirX * 6, R.y, -dirX * 16, 0, 0.4)
        local x1 = R.x
        during(0.15, function(p) R.x = x1 - dirX * 4 * p end)
        addBlock(R.x - 7, R.y - 4, 14, 4)
        during(1.2, function(p) R.power = 1 - p end)
        R.power = 0
    end)
    -- the stone: it hangs over his hand a moment, its light settling, then sinks back into his pouch, warm
    spawn(function()
        local hx, hy, hz = S.x, S.y, S.z
        during(0.5, function(p)
            S.z = hz + math.sin(p * math.pi) * 1.5
            BLUE.ageTrail(S)
        end)
        during(0.35, function(p)
            local e = p * p * (3 - 2 * p)
            local qx, qy = BLUE.pocket()
            local kx, ky = kane()
            S.x, S.y = lerp(hx, qx, e), lerp(hy, ky + 1, e)
            S.z = lerp(hz, ky + 1 - qy, e) + 4 * math.sin(p * math.pi)
            S.trail[#S.trail + 1] = { x = S.x, y = S.y - S.z, age = 0 }
            BLUE.ageTrail(S)
        end)
        S.out, S.trail, S.glow = false, {}, 1
        local kx, ky = kane()
        fx.ring(kx, ky, 2, 12, 0.5, 0.35, GLOW, 0.7)
        fx.play("buzz", kx, ky, 0.45, 1)
        BLUE.home = true
        during(2.4, function(p) S.glow = lerp(1, 0.12, p) end)
    end)
    -- the master flinches as it comes down beside him
    spawn(function()
        wait(0.18)
        during(0.3, function(p) M.r = lerp(-1.42, -1.5, p) end)
    end)
    while not BLUE.home do
        BLUE.frame({ BLUE.boxOf("kane"), BLUE.boxOf(M, true), BLUE.boxOf(F, BLUE.down), BLUE.boxOf(s, true) }, 3, 1.2)
        coroutine.yield()
    end
    -- Kane looks down at it; the master lifts his head towards him
    kaneAnim("idle", "down")
    spawn(function() during(0.6, function(p) M.r = lerp(-1.5, -1.2, p * p * (3 - 2 * p)) end) end)
    wait(0.9)
    kaneAnim("idle", "left")
    BLUE.anger()
end

-- 6. It gets up and looks at Kane, and for the first time it is angry (before, it didn't care): its eyes narrow, its
-- power shows round it, the ground cracks round its feet, stones round it come up out of the grass and its boulder by
-- the cliff shudders, the ground shaking more and more (he steps back); then its power bursts out of it. Black: the
-- next part (it goes all out) is not made yet.
function BLUE.anger()
    local F = figure
    BLUE.step = "angry"
    waitUntil(function() return BLUE.down end)
    F.hold, F.face = true, "down_right" -- (towards Kane, both its eyes to be seen)
    wait(0.3)
    for _, e in ipairs({ 2, 3, 2, 3, 1 }) do -- its eyes come back, flickering
        eyes = e
        wait(0.07)
    end
    local r0 = F.r
    during(0.5, function(p)
        F.r = lerp(r0, 0, 1 - (1 - p) ^ 2)
        F.z = 2 * math.sin(p * math.pi)
    end)
    F.r, F.z = 0, 0
    fx.dust(F.x - 6, F.y, -14, 0, 0.4)
    fx.dust(F.x + 6, F.y, 14, 0, 0.4)
    local around = { F.x - 44, F.y - 48, F.x + 44, F.y + 26 } -- it, with room for its cracks and stones
    BLUE.frame({ BLUE.boxOf("kane"), around }, 2.5, 1.45)
    wait(0.45)
    -- it looks at him: angry
    local cx, cy = F.x, F.y
    F.angry, F.flash = 4, 0.06
    danger = 0.85
    fx.play("rip", cx, cy, 1, 0.5)
    BLUE.cracks = {}
    for k = 0, 5 do -- (none north: that is the cliff)
        local a = -0.12 * math.pi + k * (1.24 * math.pi / 5) + fx.rand(-0.15, 0.15)
        local L = fx.rand(24, 42)
        local cells, len = crackCells(cx + math.cos(a) * 4, cy + math.sin(a) * 2, cx + math.cos(a) * L,
            cy + math.sin(a) * L * 0.6)
        BLUE.cracks[#BLUE.cracks + 1] = { cells = cells, shown = 0, glow = 1, len = len, at = fx.rand(0, 0.25) }
    end
    BLUE.lifted = {}
    for k = 1, 5 do
        local a = (k - 0.5) / 5 * math.pi * 2 + fx.rand(-0.3, 0.3)
        local st = BLUE.smallStone(4 + (k % 3) + 1, cx + math.cos(a) * fx.rand(18, 30),
            math.max(cy - 12, cy + math.sin(a) * fx.rand(10, 16)))
        st.k, st.top, st.at = k, fx.rand(6, 13), fx.rand(0.2, 0.8)
        BLUE.lifted[#BLUE.lifted + 1] = st
    end
    local b = BLUE.boulder
    local bx = b and b.x
    local kx, ky = kane()
    spawn(function() -- he steps back
        wait(0.7)
        during(0.25, function(p) kaneAt(kx + 3 * math.sin(p * math.pi / 2), ky) end)
    end)
    local T, charged = 1.8, false
    during(T, function(p)
        local t = p * T
        F.aura = math.min(1, p * 1.5)
        F.x = cx + ((p > 0.4 and math.random() < 0.25 + 0.5 * p) and (math.random() < 0.5 and -1 or 1) or 0)
        for _, c in ipairs(BLUE.cracks) do
            c.shown = c.len * math.max(0, math.min(1, (t - 0.25 - c.at) / 0.6))
        end
        for _, st in ipairs(BLUE.lifted) do
            local u = math.max(0, math.min(1, (t - st.at) / 0.5))
            st.z = lerp(-8, st.top, 1 - (1 - u) ^ 2) + (u >= 1 and math.sin(clock * 9 + st.k) or 0)
            st.glow = u
            if u > 0 and not st.torn then
                st.torn = true
                fx.ring(st.x, st.y, 2, 12, 0.5, 0.25, GLOW, 0.7)
                for _ = 1, 4 do
                    fx.bit(st.x + fx.rand(-4, 4), st.y, 1, fx.rand(-20, 20), fx.rand(-6, 6), fx.rand(30, 60),
                        fx.pick(fx.SOIL), 0.5, { bounce = 0.3 })
                end
            end
        end
        if b then -- its boulder by the cliff shudders with it
            b.glow = 0.7 * p
            b.x = bx + ((p > 0.3 and math.random() < 0.3) and (math.random() < 0.5 and -1 or 1) or 0)
        end
        fx.shake(0.12 + 0.35 * p)
        if math.random() < 0.5 then -- grit hopping on the ground round it
            local a = fx.rand(0, math.pi * 2)
            local rr = fx.rand(8, 50)
            fx.bit(cx + math.cos(a) * rr, cy + math.abs(math.sin(a)) * rr * 0.5, 0, 0, 0, fx.rand(30, 70),
                fx.pick(fx.SOIL), 0.5, { bounce = 0.3 })
        end
        if t >= T - 0.36 and not charged then
            charged = true
            fx.play("charge", cx, cy, 1, 0.75)
        end
        BLUE.frame({ BLUE.boxOf("kane"), around }, 2, 1.6)
    end)
    -- its power bursts out of it
    F.x, F.angry, F.flash = cx, 5, 0.1
    if b then
        b.x = bx
    end
    hitStop(0.06)
    SLAB.flash = 0.5
    fx.shake(1.5)
    fx.play("launch", cx, cy, 1, 0.75)
    fx.play("land", cx, cy, 0.9, 0.5)
    fx.ring(cx, cy, 6, 130, 0.5, 0.6, GLOW, 1)
    fx.ring(cx, cy, 4, 44, 0.5, 0.25, { 1, 1, 1 }, 0.9)
    fx.ring(cx, cy - 16, 2, 24, 1, 0.2, { 1, 1, 1 }, 0.8)
    for k = 1, 16 do
        local a = k / 16 * math.pi * 2
        fx.dust(cx + math.cos(a) * 10, cy + math.sin(a) * 5, math.cos(a) * fx.rand(40, 70), math.sin(a) * fx.rand(16, 28),
            fx.rand(0.5, 0.8), 1)
    end
    for _, st in ipairs(BLUE.lifted) do -- the stones it lifted, flung out
        spawn(function()
            local x0, y0, z0 = st.x, st.y, st.z
            local dx, dy = x0 - cx, y0 - cy
            local dl = math.max(1, math.sqrt(dx * dx + dy * dy))
            local tx, ty = x0 + dx / dl * fx.rand(30, 50), y0 + dy / dl * fx.rand(15, 25)
            during(0.4, function(p)
                st.x, st.y = lerp(x0, tx, p), lerp(y0, ty, p)
                st.z = lerp(z0, 0, p) + 8 * math.sin(p * math.pi)
                st.baseY = st.y
            end)
            st.z = 0
            during(0.6, function(p) st.glow = 1 - p end)
        end)
    end
    for _, c in ipairs(BLUE.cracks) do
        c.shown = c.len
    end
    wait(0.2)
    F.angry = 4
    wait(0.7)
    -- black: the next part is not made yet
    danger = 0
    fadeTo(1, 0.35)
    waitReal(0.6)
    caption = { text = "to be continued", t = 0 }
    waitReal(1.8)
    caption = nil
    chase.stop()
    fadeTo(0, 0.6)
end

-- Just above the next stairs, on the road (ctrl + alt + F1): the master lying on the level below where the slab threw
-- him, the figure on the second ledge where the fight on the rim left it; it turns from Kane back to the master
-- (BLUE.goForMaster). At the stairs' head, the stone reacts
function BLUE.stage()
    resetTasks()
    line, caption = nil, nil
    part.setSummit()
    local d = LEDGE.down or BLUE.master
    master.hidden, master.x, master.y, master.z, master.r = false, d[1], d[2], 0, -1.5
    master.alpha, master.noShadow, master.sword, master.low = 1, false, nil, true
    figure.hidden, figure.x, figure.y, figure.z, figure.alpha, figure.r = false, BLUE.from[1], BLUE.from[2], 0, 1, 0
    figure.noShadow, figure.kneel = false, false
    eyes = 1
    takeControl()
    kaneAt(BLUE.kane[1], BLUE.kane[2])
    kaneAnim("idle", "down")
    cut((BLUE.kane[1] + BLUE.from[1]) / 2, (BLUE.kane[2] + BLUE.from[2]) / 2)
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    danger, dangerShown = 0, 0
    race = { trail = { { BLUE.kane[1], BLUE.kane[2] } }, ki = 1, scan = 0, fv = 0, t = 0, kvx = 0, kvy = 0, wait = 0 }
    giveControl()
    retry = BLUE.stage
    BLUE.goForMaster(0.6)
end

local function opening()
    phase = "opening"
    reloadMap()
    takeControl()
    -- the master waits in the gateway; Kane comes up the road to him
    master.x, master.y = MASTER_GATE[1], MASTER_GATE[2]
    kaneAt(KANE_ROAD[1][1], KANE_ROAD[1][2])
    kaneAnim("idle", "right")
    cut(1830, 410)
    playerCamera.zoomMul = 1.3
    look((KANE_GATE[1] + MASTER_GATE[1]) / 2, (KANE_GATE[2] + MASTER_GATE[2]) / 2 - 14, 2, 1.45)
    walk("kane", { KANE_ROAD[2], KANE_GATE }, 80)
    kaneAnim("idle", "right")
    wait(0.3)
    say(master, "Kane. Good, you came.", { hold = 0.6 })
    waitLine()
    say(master, "Here.", { hold = 0.3 })
    waitLine()
    -- the stone: from his hand into Kane's
    do
        local kx, ky = kane()
        stoneItem.hidden = false
        during(0.5, function(p)
            stoneItem.x, stoneItem.y = lerp(master.x - 2, kx + 2, p), lerp(master.y, ky, p)
            stoneItem.z = lerp(12, 10, p) + math.sin(p * math.pi) * 6
            stoneItem.baseY = stoneItem.y + 1
        end)
        stoneItem.hidden = true
        fx.ring(kx, ky, 2, 12, 0.5, 0.35, GLOW, 0.7)
    end
    wait(0.4)
    say(master, "We don't have much time.", { hold = 0.7 })
    waitLine()
    say(master, "I need you to never put a stone in your body.", { cps = 26, hold = 1.2 })
    waitLine()
    wait(0.6)

    -- a boulder south-east of the walls is taken by the power; the figure, out of sight behind the pines, throws it
    local entry = objectsManager.takeRock(BOULDER[1], BOULDER[2], 30)
    local landed = false
    local rock = rockthrow.start(entry, { from = FIGURE_START, target = THROW_AT, time = THROW_TIME, hold = 0.45,
        onLand = function(r, x, y)
            landed = true
            hitStop(0.07)
            slow(1, 10)
            fx.shake(0.6)
            look((x + MASTER_DOWN[1]) / 2, y - 12, 4, 1.3)
        end })
    spawn(function()
        wait(0.2)
        say(master, "!", { cps = 99, hold = 0.8 })
        wait(0.15)
        kaneAnim("idle", "right") -- Kane looks up too
    end)
    -- the camera drifts over to the light on the boulder
    look(lerp(KANE_GATE[1], BOULDER[1], 0.55), lerp(KANE_GATE[2], BOULDER[2], 0.55) - 22, 2.2, 1.3)
    master.face = { x = BOULDER[1], y = BOULDER[2] } -- the master turns to it
    waitUntil(function() return rock.phase == "fly" end)

    -- it comes: slow, and the master throws himself at Kane
    slow(0.3, 7)
    master.face = "kane"
    look(KANE_GATE[1] + 4, KANE_GATE[2] - 14, 9, 1.6)
    local mx0, my0 = master.x, master.y
    during(0.22, function(p)
        master.x, master.y = lerp(mx0, KANE_GATE[1] + 9, p * p), lerp(my0, KANE_GATE[2] - 3, p * p)
        master.r = -0.4 * p
    end)
    fx.play("soft", KANE_GATE[1], KANE_GATE[2], 0.8, 0.8)
    local kx0, ky0 = kane()
    lie()
    master.air = true
    local mx1, my1 = master.x, master.y
    during(0.3, function(p)
        local e = 1 - (1 - p) ^ 2
        kaneAt(lerp(kx0, KANE_DOWN[1], e), lerp(ky0, KANE_DOWN[2], e))
        master.x, master.y = lerp(mx1, MASTER_DOWN[1], e), lerp(my1, MASTER_DOWN[2], e)
        master.r = lerp(-0.4, -1.45, e)
        master.air = p < 0.6
    end)
    fx.play("skid", KANE_DOWN[1], KANE_DOWN[2], 0.5, 1.2)
    for side = -1, 1, 2 do
        fx.dust(KANE_DOWN[1] + side * 8, KANE_DOWN[2], side * 14, 2, 0.5)
    end
    waitUntil(function() return landed end)

    -- up again, and behind the wall
    wait(0.45)
    crouch("right")
    spawn(function()
        during(0.25, function(p) master.r = lerp(-1.45, 0, p) end)
    end)
    wait(0.3)
    kaneAnim("idle", "right")
    say(master, "Take cover!", { hold = 0.4 })
    -- in through the gate (past the boulder's east side) and over to the east wall; Kane a moment after him, taking
    -- it in
    spawn(function()
        walk(master, { { 1876, 420 }, { 1876, 358 }, { 2004, 304 }, MASTER_COVER }, 105)
        master.crouch = true -- down behind the wall, turned to Kane
    end)
    -- the camera goes with them, on the two of them, until Kane is in cover
    local running = true
    spawn(function()
        while running do
            local kx, ky = kane()
            look((kx * 2 + master.x) / 3, (ky * 2 + master.y) / 3 - 14, 5, 1.3)
            coroutine.yield()
        end
    end)
    wait(0.55)
    walk("kane", { { 1874, 426 }, { 1874, 354 }, { 1990, 326 }, KANE_COVER }, 100)
    running = false
    crouch("left")
    look(KANE_COVER[1] + 22, (KANE_COVER[2] + MASTER_COVER[2]) / 2 - 22, 2.5, 1.45)

    -- the figure comes out from behind the pines and walks slowly to the wall while he talks
    figure.hidden, figure.x, figure.y = false, FIGURE_START[1], FIGURE_START[2]
    local talk = 5.6
    local talkStart = clock
    spawn(function()
        local way = dist(FIGURE_START[1], FIGURE_START[2], 2120, 262) + dist(2120, 262, FIGURE_WALL[1], FIGURE_WALL[2])
        walk(figure, { { 2120, 262 }, FIGURE_WALL }, way / talk)
    end)
    wait(0.3)
    say(master, "Stay down.", { hold = 0.9 })
    waitLine()
    say(master, "Whatever happens...", { hold = 0.5 })
    waitLine()
    -- the last line is cut off by the wall right as the figure gets there
    local warning = "...you keep that stone safe. With your life."
    local stopAt = #"...you keep that stone safe. With your li"
    waitUntil(function() return clock - talkStart >= talk - stopAt / 24 end)
    say(master, warning, { cps = 24, stopAt = stopAt })
    spawn(function()
        waitUntil(function() return line and line.shown >= 14 end)
        tremble(EAST_HOLE, (stopAt - 14) / 24)
    end)
    waitUntil(function() return line and line.shown >= stopAt end)

    -- the wall bursts on him, the figure walks through
    line = nil
    figure.x, figure.y = FIGURE_WALL[1], FIGURE_WALL[2]
    wallbreak.burst(EAST_HOLE, -1, 0, { power = 240 })
    hitStop(0.05)
    slow(0.25, 12)
    look(2028, 268, 8, 1.7)
    kaneAnim("idle", "right")
    crouch("right")
    spawn(function() walk(figure, { FIGURE_IN }, 34) end)
    local mx2, my2 = master.x, master.y
    master.crouch, master.air = false, true
    fx.play("soft", mx2, my2, 0.9, 0.7)
    during(0.45, function(p)
        local e = 1 - (1 - p) ^ 2
        master.x, master.y = lerp(mx2, MASTER_HIT[1], e), lerp(my2, MASTER_HIT[2], e)
        master.z = math.sin(p * math.pi) * 10
        master.r = lerp(0, -1.5, e)
    end)
    master.air = false
    fx.dust(MASTER_HIT[1], MASTER_HIT[2], -10, 0, 0.6)
    fx.play("skid", MASTER_HIT[1], MASTER_HIT[2], 0.6, 0.9)
    waitReal(0.7)
    slow(1, 5)
    kaneAnim("idle", "right")
    say(master, "RUN!", { big = true, cps = 99, hold = 1.0 })
    startRace()
end

-- from: nil the start, "run" from "RUN!", "bridge" from right after the dropkick, "path" from the footpath (after the
-- pine), "ledge" from the foot of the far stairs (the fight on the rim), "blue" from just above the next stairs (the
-- stone reacts)
function chase.start(from)
    if not currentWorld or not player then
        return
    end
    if from == true then
        from = "run"
    end
    chase.active = true
    resetTasks()
    tasks, line, caption = {}, nil, nil
    danger, dangerShown = 0, 0
    fade.a, fade.target = 0, 0
    clock = 0
    slow(1, 99)
    game.timeScale = 1
    if from == "run" then
        spawn(stageRun)
    elseif from == "bridge" then
        spawn(part.stageBridge)
    elseif from == "path" then
        SPIKE.wasDown = true -- (the footpath: the pine already down)
        spawn(stagePath)
    elseif from == "ledge" then
        SPIKE.wasDown = true
        spawn(part.stageLedge)
    elseif from == "blue" then
        SPIKE.wasDown = true
        spawn(BLUE.stage)
    else
        spawn(opening)
    end
end

function chase.stop()
    chase.active = false
    phase = nil
    giveControl()
    playerCamera.focus = nil
    playerCamera.zoomMul = 1
    playerCamera.zoomRate = 4
    game.timeScale = 1
    slow(1, 99)
    danger = 0
    line = nil
    -- the map as it was (the walls whole, the bridge and the pine back, the master at his place); he stays where he is
    clearBlocks()
    bridge = nil
    require("src/gameplay/worldmanager").teleport("reload")
    objectsManager.actors = {}
    objectsManager.onGround = nil
    wallbreak.load()
    BLUE.focus, BLUE.flick = nil, nil
    require("src/gameplay/focusview").partial = nil
end

function chase.update(dt, realDt)
    -- the fade runs on real time, and also after the scene has stopped (the screen comes back from black)
    if fade.a < fade.target then
        fade.a = math.min(fade.target, fade.a + fade.speed * realDt)
    elseif fade.a > fade.target then
        fade.a = math.max(fade.target, fade.a - fade.speed * realDt)
    end
    SLAB.flash = math.max(0, SLAB.flash - realDt * 6)
    if not chase.active then
        return
    end
    frameDt, frameReal = dt, realDt
    clock = clock + dt
    -- slow motion and hit stops run on real time
    if stopTimer > 0 then
        stopTimer = stopTimer - realDt
        game.timeScale = 0.02
    else
        game.timeScale = game.timeScale + (slowTarget - game.timeScale) * math.min(1, slowRate * realDt)
        if math.abs(game.timeScale - slowTarget) < 0.01 then
            game.timeScale = slowTarget
        end
    end
    local list = tasks
    tasks = {}
    for _, t in ipairs(list) do
        if t.gen == generation then
            local ok, err = coroutine.resume(t.co)
            if not ok then
                error(debug.traceback(t.co, err))
            end
            if coroutine.status(t.co) ~= "dead" and t.gen == generation then
                tasks[#tasks + 1] = t
            end
        end
    end
    if not chase.active then
        return
    end
    if phase == "run" then
        updateRace(dt)
    elseif phase == "bridge" then
        part.updateBridge(dt)
    elseif phase == "pursuit" or phase == "end" then
        part.updatePursuit(dt)
    elseif phase == "ledge" or phase == "finale" then
        part.updateLedge(dt)
    elseif phase == "flee" then
        part.updateFlee(dt)
    elseif race and race.trail then
        recordTrail(kane()) -- the cut, the rise, the smash: it walks after him on this later
    end
    wallbreak.update(dt)
    MASTER.walker(master, dt)
    MASTER.walker(figure, dt)
    -- the people's feet are what they sort by
    for _, a in ipairs({ master, figure, stoneItem }) do
        if a ~= stoneItem then
            a.baseY = a.y
        end
        a.flash = math.max(0, (a.flash or 0) - realDt)
    end
    if BLUE.stone then -- Kane's stone: in his pouch (drawn over him), or out of it; its light's flares, on real time
        local S = BLUE.stone
        S.baseY = S.out and S.y + 1 or player.y + 2
        S.flare = math.max(0, S.flare - realDt * 2.5)
        if S.ring then
            S.ring = S.ring + realDt
            if S.ring > 0.35 then
                S.ring = nil
            end
        end
        BLUE.rockActor.flash = math.max(0, BLUE.rockActor.flash - realDt / 0.12)
        -- Kane's look flickering into focus, drawn right over him; the stone's focus trying to take hold
        BLUE.kaneLook.baseY = player.y + 0.01
        BLUE.kaneLook.a = math.max(0, BLUE.kaneLook.a - realDt * 3)
        if BLUE.focus or BLUE.flick then
            BLUE.focusTick(dt)
        end
    end
    if line then
        line.t = line.t + dt
        local limit = line.stopAt or #line.text
        line.shown = math.min(limit, math.floor(line.t * line.cps))
        if line.shown >= #line.text and line.t >= #line.text / line.cps + line.hold then
            line.done = true
            line = nil
        end
    end
    if phase ~= "run" and phase ~= "slam" and phase ~= "caught" and phase ~= "west" and phase ~= "pursuit"
        and phase ~= "downed" and phase ~= "ledge" and phase ~= "finale" and phase ~= "flee" and phase ~= "blue" then
        danger = 0
    end
    dangerShown = dangerShown + (danger - dangerShown) * math.min(1, realDt * 3)
end

-- ------------------------------------------------------------------ on the screen
local fonts = {}
local function fontOf(size)
    size = math.max(8, math.floor(size + 0.5))
    if not fonts[size] then
        fonts[size] = love.graphics.newFont("assets/fonts/berylium bd.otf", size)
    end
    return fonts[size]
end

local vignette, vignetteW, vignetteH
local function vignetteMesh(w, h)
    if vignette and vignetteW == w and vignetteH == h then
        return vignette
    end
    local ix, iy = w * 0.24, h * 0.26
    local verts = {
        { 0, 0, 0, 0, 1, 1, 1, 1 }, { w, 0, 0, 0, 1, 1, 1, 1 }, { w, h, 0, 0, 1, 1, 1, 1 }, { 0, h, 0, 0, 1, 1, 1, 1 },
        { ix, iy, 0, 0, 1, 1, 1, 0 }, { w - ix, iy, 0, 0, 1, 1, 1, 0 }, { w - ix, h - iy, 0, 0, 1, 1, 1, 0 },
        { ix, h - iy, 0, 0, 1, 1, 1, 0 },
    }
    vignette = love.graphics.newMesh(verts, "triangles", "static")
    vignette:setVertexMap(1, 2, 6, 1, 6, 5, 2, 3, 7, 2, 7, 6, 3, 4, 8, 3, 8, 7, 4, 1, 5, 4, 5, 8)
    vignetteW, vignetteH = w, h
    return vignette
end

function chase.drawScreen()
    if not chase.active and fade.a <= 0 then
        return
    end
    local W, H = love.graphics.getDimensions()
    love.graphics.setShader()
    -- falling behind: the edges of the screen darken, pulsing like a heartbeat
    if dangerShown > 0.01 then
        local beat = math.max(0, math.sin(clock * 7.5)) ^ 6
        love.graphics.setColor(0.02, 0.01, 0.04, dangerShown * (0.6 + 0.25 * beat))
        love.graphics.draw(vignetteMesh(W, H))
    end
    -- what is being said, small, over the speaker's head: it never stops the game
    if line and line.shown > 0 and line.who then
        local text = line.text:sub(1, line.shown)
        if line.stopAt and line.shown >= line.stopAt then
            text = text .. "-"
        end
        local size = H / (line.big and 26 or 52)
        local f = fontOf(size)
        -- over his head: 34 px over his feet standing; lying, lower and over his upper body (he turns round his feet)
        local r = line.who.r or 0
        local up = 10 + 24 * math.abs(math.cos(r))
        local sx, sy = playerCamera.cam:cameraCoords(line.who.x + 20 * math.sin(r), line.who.y - line.who.z - up)
        local tw, th = f:getWidth(line.text:sub(1, line.stopAt or #line.text)), f:getHeight()
        local pad = math.floor(th * 0.35)
        local bx = math.floor(math.max(pad, math.min(W - tw - pad * 3, sx - tw / 2 - pad)))
        local by = math.floor(sy - th - pad * 2 - th * 0.4)
        if line.big then
            bx, by = bx + love.math.random(-2, 2), by + love.math.random(-2, 2)
        end
        love.graphics.setColor(0.05, 0.05, 0.07, 0.72)
        love.graphics.rectangle("fill", bx, by, tw + pad * 2, th + pad * 2, pad * 0.6, pad * 0.6)
        local tx = math.floor(math.max(bx + pad, math.min(bx + tw + pad, sx)))
        love.graphics.polygon("fill", tx - pad * 0.6, by + th + pad * 2, tx + pad * 0.6, by + th + pad * 2, tx, by + th + pad * 2.9)
        love.graphics.setFont(f)
        if line.big then
            love.graphics.setColor(1, 0.86, 0.8, 1)
        else
            love.graphics.setColor(0.96, 0.95, 0.9, 1)
        end
        love.graphics.print(text, bx + pad, by + pad)
    end
    if SLAB.flash > 0 then -- it hit him: a white flash
        love.graphics.setColor(1, 1, 1, 0.7 * SLAB.flash)
        love.graphics.rectangle("fill", 0, 0, W, H)
    end
    if fade.a > 0 then
        love.graphics.setColor(0, 0, 0, fade.a)
        love.graphics.rectangle("fill", 0, 0, W, H)
    end
    if caption then
        local f = fontOf(H / 44)
        love.graphics.setFont(f)
        love.graphics.setColor(0.85, 0.85, 0.82, 1)
        love.graphics.print(caption.text, math.floor(W / 2 - f:getWidth(caption.text) / 2), math.floor(H * 0.78))
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(font)
end

-- for test runs: the master and the figure
function chase.cast()
    return master, figure, boulder
end

-- for test runs: the walls of rock on the footpath and the far stairs' gate; the race (its charge: t0, at, burst)
function chase.walls()
    return WALL.list, WALL.gate
end

function chase.race()
    return race, RACE
end

function chase.status()
    if not chase.active then
        return "chase: off (F1 from the start, shift + F1 from RUN!, alt + F1 from the bridge, alt + shift + F1 from the footpath, ctrl + shift + F1 from the ledge, ctrl + alt + F1 above the next stairs)"
    end
    local s = "chase: " .. tostring(phase)
    if race and phase == "pursuit" then
        s = s .. string.format("  figure %.0f px behind  walls %d/%d%s  danger %.2f",
            dist(player.x + 6, player.y + 1, figure.x, figure.y), race.walls or 0, #WALL.at,
            WALL.gate.shut and "  stairs shut" or (WALL.closing and "  stairs closing" or ""), danger)
    end
    if race and phase == "run" then
        s = s .. string.format("  figure: %s  %.1f s to spare  danger %.2f", tostring(race.mode), race.left or 0, danger)
    end
    if phase == "blue" then
        s = s .. "  " .. tostring(BLUE.step)
    end
    if phase == "flee" then
        s = s .. string.format("  it goes for the master  %.1f s to get to the stairs  danger %.2f",
            BLUE.deadline - clock, danger)
    end
    if phase == "ledge" or phase == "finale" then
        s = s .. string.format("  %.0f px to the road%s  danger %.2f", LEDGE.toRoad(player.x + 6, player.y + 1),
            LEDGE.finaleAt and "  its end" or (LEDGE.ready and "  waiting for him" or ""), danger)
    end
    return s
end

return chase
