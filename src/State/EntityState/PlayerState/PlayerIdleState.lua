PlayerIdleState = Class{__includes = BaseState}

function PlayerIdleState:init(def)
    self.performAction = def.performAction
    self.updateCursor = def.updateCursor
end

function PlayerIdleState:update(dt, params)
    self.updateCursor(dt, params, params.canInput)
    if params.canInput then
        self:handleMouseInput(params.mouseButtonsPressed, params.mousePosition)
    end
end

function PlayerIdleState:handleMouseInput(mouseButtonsPressed, mousePosition)
    if mouseButtonsPressed:isInteracted(1) then
        self.performAction('move', {targetPosition = mousePosition})
    end
end

function PlayerIdleState.getName()
    return 'PlayerIdleState'
end