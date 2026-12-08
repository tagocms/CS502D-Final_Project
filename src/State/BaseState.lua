---Base class for every state. Does nothing by default: subclasses override only what they need
---@class State
---@field init fun(self: State, def: StateDef) Initializes the state with the definition given by the `StateMachine`
---@field exit fun(self: State) Called when the state is left
---@field update fun(self: State, dt: number, params: table?) Updates the state; the shape of `params` depends on the owner state
---@field draw fun(self: State) Draws the state
---@field getName fun(): string Name used to register the state in a `StateMachine`
BaseState = Class{}

---Does nothing; subclasses override it (receiving a `StateDef`) to read their own definition
function BaseState:init() end

---Does nothing; subclasses override it to release what they hold when the state is left
function BaseState:exit() end

---Does nothing; subclasses override it (also receiving `params`, the parameters from the owner state) to update every frame
---@param dt number Time, in seconds, since the last frame
function BaseState:update(dt) end

---Does nothing; subclasses override it to draw every frame
function BaseState:draw() end

---Gets the name used to register the state in a `StateMachine`. Empty for the base state
---@return string stateName The state's name
function BaseState.getName() return '' end
