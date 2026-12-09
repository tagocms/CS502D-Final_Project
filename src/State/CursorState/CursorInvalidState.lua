---Cursor state shown over a tile where the player cannot move: same as `CursorMoveState`, but highlights the area in red
---@class CursorInvalidState: CursorMoveState
CursorInvalidState = Class {__includes = CursorMoveState}

---Draws the highlighted area as a translucent red rectangle
function CursorInvalidState:draw()
    local position, size = self.effectPosition, self.effectSize
    love.graphics.setColor(1, 0, 0, 0.2)
    love.graphics.rectangle('fill', position.x, position.y, size.width, size.height)
    love.graphics.setColor(1, 1, 1, 1)
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'CursorInvalidState'`
function CursorInvalidState.getName()
    return 'CursorInvalidState'
end