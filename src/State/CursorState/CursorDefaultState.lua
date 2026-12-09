---Cursor state with no effect on the world: it only sets the mouse cursor image
---@class CursorDefaultState: State
CursorDefaultState = Class {__includes = BaseState}

---@class CursorDefaultStateDef: StateDef
---@field imageData love.ImageData Image of the mouse cursor shown while in the state

---Initializes the state, setting the mouse cursor image
---@param def CursorDefaultStateDef Initialization definitions for CursorDefaultState class
function CursorDefaultState:init(def)
    love.mouse.setCursor(love.mouse.newCursor(def.imageData))
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'CursorDefaultState'`
function CursorDefaultState.getName()
    return 'CursorDefaultState'
end