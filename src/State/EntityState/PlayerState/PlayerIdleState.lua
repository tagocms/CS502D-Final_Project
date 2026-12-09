---Player state while standing still: shows the cursor over the tile under the mouse and starts a movement on click
---@class PlayerIdleState: State
---@field performAction fun(actionType: 'move'|'attack', actionParams: PlayerActionParams) Makes the player perform an action
---@field updateCursor fun(dt: number, params: PlayerUpdateParams, canInput: boolean) Updates the cursor
PlayerIdleState = Class{__includes = BaseState}

---Initializes the state, keeping the player's callbacks
---@param def PlayerStateDef Initialization definitions for PlayerIdleState class
function PlayerIdleState:init(def)
    self.performAction = def.performAction
    self.updateCursor = def.updateCursor
end

---Updates the cursor and, if input is allowed, handles the mouse
---@param dt number Time, in seconds, since the last frame
---@param params PlayerUpdateParams Parameters from the player; reads `canInput`, `mouseButtonsPressed` and `mousePosition`
function PlayerIdleState:update(dt, params)
    self.updateCursor(dt, params, params.canInput)
    if params.canInput then
        self:handleMouseInput(params.mouseButtonsPressed, params.mousePosition)
    end
end

---Makes the player try to move to the clicked position when the left button was pressed
---@param mouseButtonsPressed KeysInteracted Mouse buttons pressed in the current frame
---@param mousePosition Position Mouse position, in pixels, in world space
function PlayerIdleState:handleMouseInput(mouseButtonsPressed, mousePosition)
    if mouseButtonsPressed:isInteracted(1) then
        self.performAction('move', {targetPosition = mousePosition})
    end
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'PlayerIdleState'`
function PlayerIdleState.getName()
    return 'PlayerIdleState'
end