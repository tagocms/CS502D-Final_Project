local windowWidth, windowHeight = 1080, 720

---Root of the game: owns the window setup, the input state of each frame and the root state machine
---@class Game
---@field stateMachine StateMachine Root state machine (starts on `PlayState`)
---@field keysDown KeysInteracted Keyboard keys (mapped to directions) held down in the current frame
---@field keysPressed KeysInteracted Keyboard keys pressed in the current frame
---@field mouseButtonsDown KeysInteracted Mouse buttons held down in the current frame
---@field mouseButtonsPressed KeysInteracted Mouse buttons pressed in the current frame
---@field mouseButtonsReleased KeysInteracted Mouse buttons released in the current frame
Game = Class{}

---Initializes the Game: sets up the window and the mouse cursor, clears the input and enters `PlayState`
function Game:init()
    love.window.setMode(windowWidth, windowHeight, {
        fullscreen = false,
        vsync = true,
        resizable = true
    })
    love.window.setTitle("Age of Bandits")
    -- TODO: Not the permanent icon
    love.window.setIcon(love.image.newImageData('sprites/cursor/mouse_icon1-SwordPointer.png'))
    Game.setCursor(CURSOR_IMAGE_DATA['default'])

    self:clearKeyDownAndPressed()
    self:clearMouseDownPressedAndReleased()

    self.stateMachine = StateMachine {
        availableStates = {
            [PlayState.getName()] = PlayState
        },
        initialStateName = PlayState.getName(),
        initialStateParams = {gameMapPath = 'src/maps/CastleOutside.lua'}
    }
end

---Runs one frame, in this order: updates the timers, reads the keys and mouse buttons held down, handles the
---`'escape'` key (quits the game), updates the root state machine with a `GameUpdateParams` and clears the input
---@param dt number Time, in seconds, since the last frame
function Game:update(dt)
    Timer.update(dt)

    self:listenToKeyDown()
    self:handleKeyPressed()
    self:listenToMouseButtonsDown()
    self.stateMachine:update(
        dt,
        {
            keysDown = self.keysDown,
            keysPressed = self.keysPressed,
            mouseButtonsDown = self.mouseButtonsDown,
            mouseButtonsPressed = self.mouseButtonsPressed,
            mouseButtonsReleased = self.mouseButtonsReleased,
            realMousePosition = self:getRealMousePosition(),
            isMouseGrabbed = self:isMouseGrabbed()
        }
    )
    self:clearKeyDownAndPressed()
    self:clearMouseDownPressedAndReleased()
end

---Draws the root state machine
function Game:draw()
    self.stateMachine:draw()
end

---Registers a keyboard key as pressed in the current frame (called by `love.keypressed`)
---@param key love.KeyConstant Key that was pressed
function Game:keypressed(key)
    self:setKeyPressed(key)
end

---Registers a key as held down in the current frame
---@param key string Key (already mapped, e.g. `'up'`)
function Game:setKeyDown(key)
    self.keysDown:setKeyInteracted(key)
end

---Registers a key as pressed in the current frame
---@param key string Key that was pressed
function Game:setKeyPressed(key)
    self.keysPressed:setKeyInteracted(key)
end

---Checks if a key is held down in the current frame
---@param key string Key (already mapped, e.g. `'up'`)
---@return boolean isDown `true` if the key is held down; `false` if not
function Game:isDown(key)
    return self.keysDown:isInteracted(key)
end

---Checks if a key was pressed in the current frame
---@param key string Key to check
---@return boolean wasPressed `true` if the key was pressed; `false` if not
function Game:wasPressed(key)
    return self.keysPressed:isInteracted(key)
end

---Forgets the keys pressed in the current frame
function Game:clearKeyPressed()
    self.keysPressed = KeysInteracted()
end

---Forgets the keys held down in the current frame
function Game:clearKeyDown()
    self.keysDown = KeysInteracted()
end

---Reads the keyboard and registers the held keys, mapping the arrows and WASD to `'up'`, `'down'`, `'left'` and `'right'`
function Game:listenToKeyDown()
    local keys = {
        ['up'] = 'up',
        ['w'] = 'up',
        ['down'] = 'down',
        ['s'] = 'down',
        ['left'] = 'left',
        ['a'] = 'left',
        ['right'] = 'right',
        ['d'] = 'right'
    }

    for key, mappedKey in pairs(keys) do
        if love.keyboard.isDown(key) then
            self:setKeyDown(mappedKey)
        end
    end
end

---Quits the game if `'escape'` was pressed in the current frame
function Game:handleKeyPressed()
    if self:wasPressed('escape') then
		love.event.quit()
	end
end

---Forgets the keys held down and pressed in the current frame
function Game:clearKeyDownAndPressed()
    self:clearKeyDown()
    self:clearKeyPressed()
end

---Registers a mouse button as pressed in the current frame (called by `love.mousepressed`)
---@param x number Mouse x position. Not used: the position is read every frame by `Game:getRealMousePosition`
---@param y number Mouse y position. Not used: the position is read every frame by `Game:getRealMousePosition`
---@param button integer Button that was pressed (`1` left, `2` right, `3` middle)
function Game:mousepressed(x, y, button)
    self:setMouseButtonPressed(button)
end

---Registers a mouse button as released in the current frame (called by `love.mousereleased`)
---@param x number Mouse x position. Not used: the position is read every frame by `Game:getRealMousePosition`
---@param y number Mouse y position. Not used: the position is read every frame by `Game:getRealMousePosition`
---@param button integer Button that was released
function Game:mousereleased(x, y, button)
    self:setMouseButtonReleased(button)
end

---Registers a mouse button as held down in the current frame
---@param button integer Button held down
function Game:setMouseButtonDown(button)
    self.mouseButtonsDown:setKeyInteracted(button)
end

---Registers a mouse button as pressed in the current frame
---@param button integer Button that was pressed
function Game:setMouseButtonPressed(button)
    self.mouseButtonsPressed:setKeyInteracted(button)
end

---Registers a mouse button as released in the current frame
---@param button integer Button that was released
function Game:setMouseButtonReleased(button)
    self.mouseButtonsReleased:setKeyInteracted(button)
end

---Grabs or releases the mouse (keeps it inside the window or not)
---@param mouseGrabbed boolean `true` to grab the mouse; `false` to release it
function Game:setMouseGrabbed(mouseGrabbed)
    love.mouse.setGrabbed(mouseGrabbed)
end

---Checks if a mouse button is held down in the current frame
---@param button integer Button to check
---@return boolean isDown `true` if the button is held down; `false` if not
function Game:isMouseButtonDown(button)
    return self.mouseButtonsDown:isInteracted(button)
end

---Checks if a mouse button was pressed in the current frame
---@param button integer Button to check
---@return boolean wasPressed `true` if the button was pressed; `false` if not
function Game:isMouseButtonPressed(button)
    return self.mouseButtonsPressed:isInteracted(button)
end

---Checks if a mouse button was released in the current frame
---@param button integer Button to check
---@return boolean wasReleased `true` if the button was released; `false` if not
function Game:isMouseButtonReleased(button)
    return self.mouseButtonsReleased:isInteracted(button)
end

---Checks if the mouse is grabbed by the window
---@return boolean isGrabbed `true` if the mouse is grabbed; `false` if not
function Game:isMouseGrabbed()
    return love.mouse.isGrabbed()
end

---Forgets the mouse buttons held down in the current frame
function Game:clearMouseButtonsDown()
    self.mouseButtonsDown = KeysInteracted()
end

---Forgets the mouse buttons pressed in the current frame
function Game:clearMouseButtonsPressed()
    self.mouseButtonsPressed = KeysInteracted()
end

---Forgets the mouse buttons released in the current frame
function Game:clearMouseButtonsReleased()
    self.mouseButtonsReleased = KeysInteracted()
end

---Forgets the mouse buttons held down, pressed and released in the current frame
function Game:clearMouseDownPressedAndReleased()
    self:clearMouseButtonsDown()
    self:clearMouseButtonsPressed()
    self:clearMouseButtonsReleased()
end

---Reads the mouse and registers the buttons held down (left, right and middle)
function Game:listenToMouseButtonsDown()
    local buttons = {
        [1] = 1,
        [2] = 2,
        [3] = 3
    }

    for button, mappedButton in pairs(buttons) do
        if love.mouse.isDown(button) then
            self:setMouseButtonDown(mappedButton)
        end
    end
end

---Gets the mouse position relative to the window
---@return Position mousePosition Mouse position, in pixels, in screen space
function Game:getRealMousePosition()
    local x, y = love.mouse.getPosition()
    return {x = x, y = y}
end

---Moves the mouse to a position of the window
---@param position Position Position, in pixels, in screen space
function Game:setMousePosition(position)
    love.mouse.setPosition(position.x, position.y)
end


---Sets the mouse cursor image
---@param imageData love.ImageData Image of the cursor
function Game.setCursor(imageData)
    love.mouse.setCursor(love.mouse.newCursor(imageData))
end
