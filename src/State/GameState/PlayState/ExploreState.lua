---Gameplay state where the player walks freely: moves the camera, updates enemies and player, and shows the HUD views
---@class ExploreState: State
---@field gameMap StiMap Tiled map of the level
---@field mapSize Size Size, in pixels, of the whole map
---@field camera Camera Camera that follows the player or is moved by the keyboard
---@field enemies Entity[] Enemies of the level
---@field player Player Entity controlled by the user
---@field getScreenSize fun(): Size Gets the current size of the game window
---@field isCameraLocked boolean If the camera follows the player (`true`) or is moved by the keyboard (`false`)
---@field views table<string, TextWithBackground> HUD views, indexed by name (e.g. `lockCameraToggleButton`)
ExploreState = Class {__includes = BaseState}

---@class ExploreStateDef: StateDef
---@field gameMap StiMap Tiled map of the level
---@field mapSize Size Size, in pixels, of the whole map
---@field camera Camera Camera of the level
---@field enemies Entity[] Enemies of the level
---@field player Player Entity controlled by the user
---@field getScreenSize fun(): Size Gets the current size of the game window
---@field isCameraLocked boolean? If the camera starts following the player. Default: `false`

---Initializes the state and its HUD views
---@param def ExploreStateDef Initialization definitions for ExploreState class
function ExploreState:init(def)
    self.gameMap = def.gameMap
    self.mapSize = def.mapSize
    self.camera = def.camera
    self.enemies = def.enemies
    self.player = def.player
    self.getScreenSize = def.getScreenSize

    self.isCameraLocked = def.isCameraLocked or false
    self:initializeViews()
end

---Gets the text of the camera lock button, which depends on the current lock state
---@return string text `'Unlock camera (k)'` if the camera is locked; `'Lock camera (k)'` if not
function ExploreState:getLockCameraToggleButtonText()
    return self.isCameraLocked and 'Unlock camera (k)' or 'Lock camera (k)'
end

---Updates the enemies, then the input (camera and player), then the views
---@param dt number Time, in seconds, since the last frame
---@param params PlayUpdateParams Parameters from `PlayState`; forwarded to the player (with `canInput`) and to the views
function ExploreState:update(dt, params)
    for i, enemy in pairs(self.enemies) do
        enemy:update(dt)
    end

    self:handleInput(dt, params)
    self:updateViews(dt, params)
end

---Handles the keyboard (camera movement, `'k'` toggles the camera lock) and updates the player with a copy of `params`
---plus `canInput`, which is `false` while the mouse is over any view
---@param dt number Time, in seconds, since the last frame
---@param params PlayUpdateParams Parameters from `PlayState`; the copy given to the player is a `PlayerUpdateParams`
function ExploreState:handleInput(dt, params)

    self:handleCameraMovement(dt, params.keysDown)
    if params.keysPressed:isInteracted('k') then
        self:toggleCameraLock()
        self.views.lockCameraToggleButton:fireInteractionAnimation()
    end

    local paramsCopy = push_with_keyvalue({}, params)
    self.player:update(
        dt, 
        push_with_keyvalue(
            paramsCopy, 
            {canInput = not self:mouseIntersectsAnyView(params.realMousePosition)}
        )
    )
end

---Checks if the mouse is over any of the state's views
---@param realMousePosition Position Mouse position, in pixels, in screen space
---@return boolean intersects `true` if the mouse is over some view; `false` if not
function ExploreState:mouseIntersectsAnyView(realMousePosition)
    for k, view in pairs(self.views) do
        if View.isIntersecting({
            size = {width = 1, height = 1},
            position = realMousePosition
        }, view:getBbox()) then
            return true
        end
    end

    return false
end

---Moves the camera and keeps it inside the map. If locked, it looks at the center of the player's sprite;
---if not, it is moved by the 'up', 'down', 'left' and 'right' keys at `camera.speed`
---@param dt number Time, in seconds, since the last frame
---@param keysDown KeysInteracted Keys held down in the current frame
function ExploreState:handleCameraMovement(dt, keysDown)
    if self.isCameraLocked then
        self.camera:lookAt(self.player.position.x + self.player.size.width / 2, self.player.position.y + self.player.size.height / 2)
    else
        if keysDown:isInteracted('up') then
            self.camera.y = self.camera.y - (self.camera.speed * dt)
        end
        if keysDown:isInteracted('down') then
            self.camera.y = self.camera.y + (self.camera.speed * dt)
        end
        if keysDown:isInteracted('left') then
            self.camera.x = self.camera.x - (self.camera.speed * dt)
        end
        if keysDown:isInteracted('right') then
            self.camera.x = self.camera.x + (self.camera.speed * dt)
        end
    end 

    local screenSize = self.getScreenSize()

    -- Clamping camera x and y to the screen bounds
    self.camera.x = clamp(
        self.camera.x, 
        screenSize.width / 2, 
        (self.mapSize.width - screenSize.width / 2)
    )
    self.camera.y = clamp(
        self.camera.y,
        screenSize.height / 2,
        (self.mapSize.height - screenSize.height / 2)
    )
end

---Updates every view of the state
---@param dt number Time, in seconds, since the last frame
---@param params PlayUpdateParams Parameters from `PlayState`; the views read `realMousePosition` and `mouseButtonsPressed`
function ExploreState:updateViews(dt, params)
    for k, view in pairs(self.views) do
        view:update(dt, params)
    end
end

---Creates the HUD views: the button that toggles the camera lock, at the top-right of the window
function ExploreState:initializeViews()
    local screenSize = self.getScreenSize()
    local lockCameraToggleButton = TextWithBackground {
        position = {x = screenSize.width - 200, y = 40},
        text = self:getLockCameraToggleButtonText(),
        filled = true,
        textColor = {red = 1, green = 1, blue = 1, alpha = 1},
        backgroundColor = {red = 0, green = 0, blue = 0, alpha = 1},
        padding = {horizontal = 16, vertical = 8},
        textAlign = 'center',
        cornerRadius = 8,
        isHoverAllowed = true
    }
    lockCameraToggleButton.onInteractionCallback = function (mouseButtonsPressed)
        if mouseButtonsPressed:isInteracted(1) then
            self:toggleCameraLock()
            return true
        end

        return false
    end
        
    self.views = {
        lockCameraToggleButton = lockCameraToggleButton
    }
end

---Toggles whether the camera follows the player and updates the button text. Does nothing if the button is disabled
function ExploreState:toggleCameraLock()
    if not self.views.lockCameraToggleButton.isDisabled then
        self.isCameraLocked = not self.isCameraLocked
        self.views.lockCameraToggleButton.text = self:getLockCameraToggleButtonText()
    end
end

---Draws every view of the state
function ExploreState:draw()
    for k, view in pairs(self.views) do
        view:draw()
    end
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'ExploreState'`
function ExploreState.getName()
    return 'ExploreState'
end