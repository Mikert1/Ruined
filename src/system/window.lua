-- The game window. It opens once at the start, straight on the saved screen in the saved mode. Every
-- love.window.setMode makes a new window, which stays white until the game draws into it, so the start used to
-- flash: LÖVE's own window, then an 800x600 one on the main screen (white while the game loaded), then the
-- saved screen and mode.
local json = require("src/library/json")
local window = {}

-- width, height and flags for love.window.setMode from the settings: window 1 = fullscreen, windowIndex = the
-- screen, resolution (in a window) 1 = 800x600, 2 = 1024x768, 3 = 1280x720, 0 = as big as the screen
function window.mode(settings)
    local display = math.max(1, math.min(settings.windowIndex or 1, love.window.getDisplayCount()))
    local w, h = love.window.getDesktopDimensions(display)
    local flags = {borderless = false, resizable = true, display = display}
    if settings.window == 1 then
        -- real fullscreen, the same as F11 and the settings toggle. A window the size of the screen is not
        -- fullscreen: vsync then follows Windows' main display, so on a screen with another refresh rate
        -- (a 100 Hz monitor next to a 60 Hz laptop screen) frames came 5 to 40 ms apart instead of every
        -- 10 ms, and the walking player looked as if he was drawn twice.
        flags.fullscreen = true
        flags.fullscreentype = "desktop"
        return w, h, flags
    end
    local size = ({{800, 600}, {1024, 768}, {1280, 720}})[settings.resolution or 0]
    if size and w > size[1] and h > size[2] then
        return size[1], size[2], flags
    end
    return w, h, flags
end

-- is the window already open in that mode?
local function isIn(w, h, flags)
    if not love.window.isOpen() then
        return false
    end
    local cw, ch, current = love.window.getMode()
    if current.display ~= flags.display or (current.fullscreen or false) ~= (flags.fullscreen or false) then
        return false
    end
    return flags.fullscreen or (cw == w and ch == h)
end

-- put the window in the mode the settings ask for; it is only made again when it isn't in that mode yet
function window.apply(settings)
    local w, h, flags = window.mode(settings)
    if not isIn(w, h, flags) then
        love.window.setMode(w, h, flags)
    end
end

-- at the very start (conf.lua opens no window): read the saved settings, open the window and paint it black
-- right away, so it doesn't stay white while the game loads
function window.open()
    local settings = {}
    local text = love.filesystem.read("settings" .. require("src/system/game").version .. ".json")
    if text then
        local ok, decoded = pcall(json.decode, text)
        if ok and type(decoded) == "table" then
            settings = decoded
        end
    end
    window.apply(settings)
    love.graphics.clear(0, 0, 0)
    love.graphics.print("Loading...", 10, 10)
    love.graphics.present()
end

return window
