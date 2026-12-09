---Mouse cursor of the game: a state machine that changes the cursor image and draws an effect over the world
---@class Cursor
---@field stateMachine StateMachine Machine holding the cursor states
Cursor = Class{}

---Name of the cursor image (key of `CURSOR_IMAGE_DATA`) used by each cursor state, indexed by state name
---@type table<string, string>
Cursor.imageNames = {
    [CursorMoveState.getName()] = 'move',
    [CursorInvalidState.getName()] = 'action-blocked',
    [CursorClickAnimationState.getName()] = 'default',
    [CursorDefaultState.getName()] = 'default'
}

---Initializes a Cursor object, starting on the default state
function Cursor:init()
    ---@type StateMachine
    self.stateMachine = StateMachine {
        availableStates = {
            [CursorDefaultState.getName()] = CursorDefaultState,
            [CursorMoveState.getName()] = CursorMoveState,
            [CursorInvalidState.getName()] = CursorInvalidState,
            [CursorClickAnimationState.getName()] = CursorClickAnimationState,
        },
        initialStateName = CursorDefaultState.getName(),
        initialStateParams = {
            imageData = CURSOR_IMAGE_DATA['default']
        }
    }
end

---Updates the current cursor state
---@param dt number Time, in seconds, since the last frame
---@param params CursorUpdateParams Parameters from `Player:updateCursor`, forwarded untouched to the state
function Cursor:update(dt, params)
    self.stateMachine:update(dt, params)
end

---Draws the effect of the current cursor state over the world
function Cursor:drawEffect()
    self.stateMachine:draw()
end

---Enters another cursor state, adding to its definition the image that matches the state.
---Does nothing if the cursor is already in that state
---@param stateName string Name of the cursor state to enter
---@param newStateParams CursorUpdateParams|table Definition given to the new state (e.g. position, size, tileSize); `{}` if it needs none
function Cursor:changeState(stateName, newStateParams)
    local currentState = self.stateMachine.currentState
    if currentState and currentState.getName() == stateName then return end

    ---@type string
    local imageName = Cursor.getImageName(stateName)

    local newStateParams = push_with_keyvalue(
        push_with_keyvalue(
            {}, 
            newStateParams
        ),
        {imageData = CURSOR_IMAGE_DATA[imageName]}
    )

    self.stateMachine:enterNewState(stateName, newStateParams)
end

---Gets the name of the current cursor state
---@return string stateName Name of the current state; empty if there is none
function Cursor:getStateName()
    return self.stateMachine.currentState and self.stateMachine.currentState.getName() or ''
end

---Gets the name of the cursor image used by a cursor state
---@param stateName string Name of the cursor state
---@return string imageName Key of `CURSOR_IMAGE_DATA`; `'default'` if the state has no image of its own
function Cursor.getImageName(stateName)
    return Cursor.imageNames[stateName] or 'default'
end