---Cursor state shown over a tile where the player can move: highlights the area in green
---@class CursorMoveState: CursorDefaultState
---@field effectPosition Position Top-left corner, in pixels, of the highlighted area
---@field effectSize Size Size, in pixels, of the highlighted area
CursorMoveState = Class {__includes = CursorDefaultState}

---@class CursorMoveStateDef: CursorDefaultStateDef
---@field position Position Top-left corner, in pixels, of the area to highlight
---@field size Size Size, in pixels, of the area to highlight

---Initializes the state, setting the cursor image and the area to highlight
---@param def CursorMoveStateDef Initialization definitions for CursorMoveState class
function CursorMoveState:init(def)
    CursorDefaultState.init(self, def)
    self.effectPosition = def.position
    self.effectSize = def.size
end

---Makes the highlighted area follow the one given by the player
---@param dt number Time, in seconds, since the last frame. Not used
---@param params CursorUpdateParams Parameters from `Player:updateCursor`; only `position` and `size` are read
function CursorMoveState:update(dt, params)
    self.effectPosition = params.position
    self.effectSize = params.size
end

---Draws the highlighted area as a translucent green rectangle
function CursorMoveState:draw()
    local position, size = self.effectPosition, self.effectSize
    love.graphics.setColor(0, 1, 0, 0.2)
    love.graphics.rectangle('fill', position.x, position.y, size.width, size.height)
    love.graphics.setColor(1, 1, 1, 1)
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'CursorMoveState'`
function CursorMoveState.getName()
    return 'CursorMoveState'
end