---Entity controlled by the user, whose behavior depends on its current state (idle, moving)
---@class Player: Entity
---@field stateMachine StateMachine Machine holding the player's states (`PlayerIdleState`, `PlayerExploreMoveState`)
---@field commonStateParams PlayerStateDef Definition given to every player state, with the callbacks they use
---@field cursor Cursor Cursor driven by the player
Player = Class{ __includes = Entity }

---@class PlayerDef: EntityDef
---@field cursor Cursor Cursor the player will drive

---Definition given to every player state: the player's callbacks, so the states don't need a reference to the player
---@class PlayerStateDef
---@field updateCursor fun(dt: number, params: PlayerUpdateParams, canInput: boolean) Updates the cursor (see `Player:updateCursor`)
---@field performAction fun(actionType: 'move'|'attack', actionParams: PlayerActionParams) Makes the player perform an action (see `Player:performAction`)
---@field drawPath fun() Draws the path the player is walking (see `Entity:drawPath`)

---Initializes a Player object, starting on the idle state
---@param def PlayerDef Initialization definitions for Player class
function Player:init(def)
    Entity.init(self, def)
    self.commonStateParams = {
        updateCursor = function (dt, params, canInput) self:updateCursor(dt, params, canInput) end,
        performAction = function (actionType, actionParams) self:performAction(actionType, actionParams) end,
        drawPath = function () self:drawPath() end
    }
    self.stateMachine = StateMachine {
        availableStates = {
            [PlayerIdleState.getName()] = PlayerIdleState,
            [PlayerExploreMoveState.getName()] = PlayerExploreMoveState,
        },
        initialStateName = PlayerIdleState.getName(),
        initialStateParams = self.commonStateParams
    }

    self.cursor = def.cursor
end

---Updates the entity, then the current state (which receives `params` untouched).
---Once the player stops moving, it goes back to the idle state
---@param dt number Time, in seconds, since the last frame
---@param params PlayerUpdateParams Parameters from `ExploreState`: input, mouse positions and `canInput`
function Player:update(dt, params)
    Entity.update(self, dt)
    self.stateMachine:update(dt, params)
    if not self.isMoving 
    and self.stateMachine.currentState.getName() ~= PlayerIdleState.getName() then
        self.stateMachine:enterNewState(PlayerIdleState.getName(), self.commonStateParams)
    end
end

---Chooses the cursor state from the tile under the mouse, then updates the cursor. The state is:
---click animation while the player is moving; default if input is not allowed;
---move if the player's area on the tile under the mouse is free; invalid otherwise
---@param dt number Time, in seconds, since the last frame
---@param params PlayerUpdateParams Parameters from `ExploreState`; only `mousePosition` is read
---@param canInput boolean If the mouse may act on the world (`false` when over a view or while moving)
function Player:updateCursor(dt, params, canInput)
    local anchor = self.levelGrid:tilePositionFromPixel(params.mousePosition, self.sizeInTiles)
    local anchorConverted = self.levelGrid:convertPositionToPixelsInTileStart(anchor)
    local isAreaFree = self.levelGrid:isAreaFree(anchor, self.sizeInTiles, {self})
    local cursorParams = {position = anchorConverted, size = self.size, tileSize = self.levelGrid:getTileSize().width}
    if self.isMoving then
        self.cursor:changeState(CursorClickAnimationState.getName(), cursorParams)
    elseif not canInput then
        self.cursor:changeState(CursorDefaultState.getName(), {})
    else
        if anchor
        and isAreaFree then
            self.cursor:changeState(CursorMoveState.getName(), cursorParams)
        elseif not anchor
        or not isAreaFree then
            self.cursor:changeState(CursorInvalidState.getName(), cursorParams)
        end
    end

    self.cursor:update(dt, cursorParams)
end

---@class PlayerActionParams
---@field targetPosition Position Position, in pixels (world space), the action is aimed at

---Performs an action. For `'move'`, sets the movement target and, if the movement began, enters the move state.
---@param actionType 'move'|'attack' Action to perform
---@param actionParams PlayerActionParams Parameters of the action
function Player:performAction(actionType, actionParams)
    if actionType == 'move' then
        if self:setMovementTarget(actionParams.targetPosition) then
            self.stateMachine:enterNewState(PlayerExploreMoveState.getName(), self.commonStateParams)
        end
    end
end

---Draws the current state, then the entity
function Player:draw()
    self.stateMachine:draw()
    Entity.draw(self)
end

---Gets the name of this class
---@return string className The name `'Player'`
function Player:getClassName()
    return 'Player'
end