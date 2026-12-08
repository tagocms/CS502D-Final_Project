---Holds a set of states by name and keeps exactly one of them active at a time
---@class StateMachine
---@field _availableStates table<string, State> State classes the machine can enter, indexed by state name
---@field currentState State The active state instance
---@field callbacks function[] Callbacks forwarded to every state through `StateCallbacks.stateMachineCallbacks`
StateMachine = Class{}

---@class StateMachineDef
---@field availableStates table<string, State> State classes the machine can enter, indexed by state name. Default: `{}`
---@field callbacks function[]? Callbacks forwarded to every state. Default: `{}`
---@field initialStateName string Name of the state to enter on creation
---@field initialStateParams table? Definition given to the initial state

---Initializes a StateMachine and enters its initial state
---@param def StateMachineDef Initialization definitions for StateMachine class
function StateMachine:init(def)
    self._availableStates = def.availableStates or {}
    self.callbacks = def.callbacks or {}
    self:enterNewState(def.initialStateName, def.initialStateParams)
end

---Exits the current state, if any, without entering another one
function StateMachine:exit()
    if not self.currentState then return end

    self.currentState:exit()
end

---Exits the current state and enters a new one. Does nothing if the name is not an available state.
---The new state is created with a copy of the given params plus a `callbacks` field (`StateCallbacks`)
---@param newStateName string Name of the state to enter
---@param newStateParams table? Definition given to the new state's `init`. Default: `{}`
function StateMachine:enterNewState(newStateName, newStateParams)
    if not self._availableStates[newStateName] then return end

    if self.currentState then
        self.currentState:exit()
    end
    local callbacks = {
        enterNewState = function (newName, newParams)
            self:enterNewState(newName, newParams)
        end
    }
    push_with_keyvalue(callbacks, {stateMachineCallbacks = self.callbacks})
    local paramsCopy = push_with_keyvalue({}, newStateParams or {})
    self.currentState = self._availableStates[newStateName](push_with_keyvalue(paramsCopy, {callbacks = callbacks}))
end

---Updates the current state, forwarding the params untouched. Does nothing without a current state
---@param dt number Time, in seconds, since the last frame
---@param params table? Parameters for the current state; their shape depends on who owns the machine
function StateMachine:update(dt, params)
    if not self.currentState then return end

    self.currentState:update(dt, params)
end

---Draws the current state. Does nothing without a current state
function StateMachine:draw()
    if not self.currentState then return end

    self.currentState:draw()
end

---Gets the name of this class
---@return string stateName The name `'StateMachine'`
function StateMachine.getName()
    return 'StateMachine'
end
