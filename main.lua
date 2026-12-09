---@type Game?
local game = nil
-- Main functions
---Called once by LÖVE on startup: loads the dependencies and creates the Game, or runs the specs with `--test`
---@param args string[] Command line arguments given to the game
function love.load(args)
    -- Setting default filter for loading spritesheets
    love.graphics.setDefaultFilter('nearest', 'nearest')
    require 'dependencies'

    -- Run the specs inside LÖVE: `love . --test [busted args]`
    if args[1] == '--test' then
        local code = 0
        arg = { select(2, unpack(args)) } -- busted reads the global `arg`
        local ok, err = pcall(require('busted.runner'), { standalone = false })
        if not ok then print(err) code = 1 end
        love.event.quit(code)
        return
    end

    if arg[2] == "debug" then
        require("lldebugger").start()
    end

    game = Game()
end
---Called every frame by LÖVE: updates the game
---@param dt number Time, in seconds, since the last frame
function love.update(dt)
    if game then
        game:update(dt)
    end
end
---Called every frame by LÖVE: draws the game
function love.draw()
    if game then
        game:draw()
    end
end

-- Auxiliary functions
---Called by LÖVE when a keyboard key is pressed: forwards it to the game
---@param key love.KeyConstant Key that was pressed
function love.keypressed(key)
    if game then
        game:keypressed(key)
    end
end

---Called by LÖVE when a mouse button is pressed: forwards the button to the game
---@param x number Mouse x position.
---@param y number Mouse y position.
---@param button integer Button that was pressed
---@param istouch boolean If the press comes from a touchscreen. Not forwarded
---@param presses integer Number of presses in a short time (double click). Not forwarded
function love.mousepressed(x, y, button, istouch, presses)
    if game then
        game:mousepressed(x, y, button)
    end
end

---Called by LÖVE when a mouse button is released: forwards the button to the game
---@param x number Mouse x position.
---@param y number Mouse y position.
---@param button integer Button that was released
---@param istouch boolean If the release comes from a touchscreen. Not forwarded
---@param presses integer Number of presses in a short time (double click). Not forwarded
function love.mousereleased(x, y, button, istouch, presses)
    if game then
        game:mousereleased(x, y, button)
    end
end
