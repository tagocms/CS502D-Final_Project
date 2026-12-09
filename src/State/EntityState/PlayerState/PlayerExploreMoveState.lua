---Player state while walking in explore mode: ignores the mouse and draws the path being walked
---@class PlayerExploreMoveState: State
---@field performAction fun(actionType: 'move'|'attack', actionParams: PlayerActionParams) Makes the player perform an action. Not used
---@field updateCursor fun(dt: number, params: PlayerUpdateParams, canInput: boolean) Updates the cursor
---@field drawPath fun() Draws the path the player is walking
PlayerExploreMoveState = Class{__includes = BaseState}

---Initializes the state, keeping the player's callbacks
---@param def PlayerStateDef Initialization definitions for PlayerExploreMoveState class
function PlayerExploreMoveState:init(def)
    self.performAction = def.performAction
    self.updateCursor = def.updateCursor
    self.drawPath = def.drawPath
end

---Updates the cursor with input disallowed (`canInput = false`)
---@param dt number Time, in seconds, since the last frame
---@param params PlayerUpdateParams Parameters from the player; forwarded untouched to the cursor update
function PlayerExploreMoveState:update(dt, params)
    self.updateCursor(dt, params, false)
end

---Draws the path the player is walking
function PlayerExploreMoveState:draw()
    self.drawPath()
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'PlayerExploreMoveState'`
function PlayerExploreMoveState.getName()
    return 'PlayerExploreMoveState'
end