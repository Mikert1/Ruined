-- The inn's inside (made by .claude/tools/interior/inside_build.py from the user's AI picture; don't edit).
-- Coordinates are pixels of inside.png, whose (0, 0) is the room's left edge, wallHeight px above the
-- footprint's top (see interiors.lua).
return {
    image = "inside.png",
    pieces = "pieces.png",
    -- what Kane can stand behind: drawn over him while his feet box's top is above `base`
    front = {
        { name = "bar", sx = 0, sy = 0, w = 146, h = 51, x = 152, y = 49, base = 100 },
        { name = "stool1", sx = 147, sy = 0, w = 12, h = 18, x = 166, y = 92, base = 109 },
        { name = "stool2", sx = 160, sy = 0, w = 13, h = 18, x = 190, y = 92, base = 109 },
        { name = "stool3", sx = 174, sy = 0, w = 13, h = 18, x = 214, y = 92, base = 109 },
        { name = "stool4", sx = 188, sy = 0, w = 13, h = 18, x = 239, y = 92, base = 109 },
        { name = "stool5", sx = 202, sy = 0, w = 13, h = 18, x = 263, y = 92, base = 109 },
        { name = "long table", sx = 216, sy = 0, w = 82, h = 47, x = 29, y = 90, base = 137 },
        { name = "table left", sx = 299, sy = 0, w = 52, h = 28, x = 156, y = 124, base = 149 },
        { name = "table right", sx = 352, sy = 0, w = 52, h = 28, x = 294, y = 123, base = 149 },
        { name = "stairs", sx = 405, sy = 0, w = 64, h = 57, x = 374, y = 47, base = 104 },
        { name = "barrel", sx = 470, sy = 0, w = 16, h = 21, x = 421, y = 91, base = 112 },
    },
    -- what stands on the floor: solid
    boxes = {
        { name = "log basket", x = 32, y = 57, w = 17, h = 12 },
        { name = "fireplace", x = 51, y = 57, w = 47, h = 11 },
        { name = "shelves", x = 173, y = 57, w = 48, h = 10 },
        { name = "barrel rack", x = 225, y = 57, w = 42, h = 10 },
        { name = "bar", x = 152, y = 90, w = 147, h = 10 },
        { name = "bar end left", x = 152, y = 57, w = 16, h = 33 },
        { name = "bar end right", x = 283, y = 82, w = 16, h = 8 },
        { name = "stool1", x = 169, y = 105, w = 6, h = 4 },
        { name = "stool2", x = 193, y = 105, w = 7, h = 4 },
        { name = "stool3", x = 217, y = 105, w = 7, h = 4 },
        { name = "stool4", x = 242, y = 105, w = 7, h = 4 },
        { name = "stool5", x = 266, y = 105, w = 7, h = 4 },
        { name = "long table", x = 31, y = 96, w = 77, h = 41 },
        { name = "table left", x = 157, y = 138, w = 50, h = 11 },
        { name = "table right", x = 295, y = 138, w = 50, h = 11 },
        { name = "barrel", x = 423, y = 106, w = 12, h = 6 },
        { name = "stairs 0", x = 374, y = 79, w = 64, h = 25 },
        { name = "stairs 1", x = 379, y = 75, w = 59, h = 4 },
        { name = "stairs 2", x = 384, y = 71, w = 54, h = 4 },
        { name = "stairs 3", x = 390, y = 68, w = 48, h = 3 },
        { name = "stairs 4", x = 395, y = 64, w = 43, h = 4 },
        { name = "stairs 5", x = 400, y = 61, w = 38, h = 3 },
        { name = "stairs 6", x = 406, y = 57, w = 32, h = 4 },
    },
}
