function love.conf(t)
    -- No window yet: main.lua opens it once the saved settings are read, straight on the saved screen in the
    -- saved mode (src/system/window.lua). A window opened here would first show up 800x600 on the main screen.
    t.window = false
end
