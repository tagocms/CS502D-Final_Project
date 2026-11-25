PlayerExploreMoveState = Class{__includes = BaseState}

function PlayerExploreMoveState:init(def)
    self.performAction = def.performAction
    self.updateCursor = def.updateCursor
    self.drawPath = def.drawPath
end

function PlayerExploreMoveState:update(dt, params)
    self.updateCursor(dt, params, false)
end

function PlayerExploreMoveState:draw()
    self.drawPath()
end

function PlayerExploreMoveState.getName()
    return 'PlayerExploreMoveState'
end