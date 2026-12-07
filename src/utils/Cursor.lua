---@class Cursor
Cursor = Class{}

Cursor.imageNames = {
    [CursorMoveState.getName()] = 'move',
    [CursorInvalidState.getName()] = 'action-blocked',
    [CursorClickAnimationState.getName()] = 'default',
    [CursorDefaultState.getName()] = 'default'
}

function Cursor:init(def)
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

function Cursor:update(dt, params)
    self.stateMachine:update(dt, params)
end

function Cursor:drawEffect()
    self.stateMachine:draw()
end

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

function Cursor:getStateName()
    return self.stateMachine.currentState and self.stateMachine.currentState.getName() or ''
end

function Cursor.getImageName(stateName)
    return Cursor.imageNames[stateName] or 'default'
end