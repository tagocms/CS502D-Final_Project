PlayerBattleIdleState = Class{__includes = BaseState}

function PlayerBattleIdleState:init(def)
    self.performAction = def.performAction
end

function PlayerBattleIdleState:update(dt, params)
    self.updateCursor(dt, params, params.canInput)
    if params.canInput then
        self:handleMouseInput(params.mouseButtonsPressed, params.mousePosition)
    end
end

function PlayerBattleIdleState:handleMouseInput(mouseButtonsPressed, mousePosition)
    if mouseButtonsPressed:isInteracted(1) then
        self.performAction('move', {mousePosition = mousePosition})
    end
end

function PlayerBattleIdleState:draw()
    
end

function PlayerBattleIdleState.getName()
    return 'PlayerBattleIdleState'
end