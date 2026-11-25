PlayerExploreIdleState = Class{__includes = BaseState}

function PlayerExploreIdleState:init(def)
    self.performAction = def.performAction
    self.updateCursor = def.updateCursor
end

function PlayerExploreIdleState:update(dt, params)
    self.updateCursor(dt, params, params.canInput)
    if params.canInput then
        self:handleMouseInput(params.mouseButtonsPressed, params.mousePosition)
    end
end

function PlayerExploreIdleState:handleMouseInput(mouseButtonsPressed, mousePosition)
    if mouseButtonsPressed:isInteracted(1) then
        self.performAction('move', {targetPosition = mousePosition})
    end
end

function PlayerExploreIdleState.getName()
    return 'PlayerExploreIdleState'
end