---@class Player: Entity
---@field stateMachine StateMachine
Player = Class{ __includes = Entity }

---@class PlayerDef: EntityDef
---@field cursor Cursor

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
            [PlayerExploreIdleState.getName()] = PlayerExploreIdleState,
            [PlayerExploreMoveState.getName()] = PlayerExploreMoveState,
            [PlayerBattleIdleState.getName()] = PlayerBattleIdleState,
        },
        initialStateName = PlayerExploreIdleState.getName(),
        initialStateParams = self.commonStateParams
    }

    self.cursor = def.cursor
end

function Player:update(dt, params)
    Entity.update(self, dt)
    self.stateMachine:update(dt, params)
    if not self.isMoving 
    and self.stateMachine.currentState.getName() ~= PlayerExploreIdleState.getName() then
        self.stateMachine:enterNewState(PlayerExploreIdleState.getName(), self.commonStateParams)
    end
end

function Player:updateCursor(dt, params, canInput)
    local anchor = self.levelGrid:tilePositionFromPixel(params.mousePosition, self.sizeInTiles)
    local anchorConverted = self.levelGrid:convertPositionToPixelsInTileStart(anchor)
    local isAreaFree = self.levelGrid:isAreaFree(anchor, self.sizeInTiles, {self})
    local cursorParams = {position = anchorConverted, size = self.size, tileSize = self.levelGrid:getTileSize().width}
    local currentStateName = self.cursor:getStateName()
    if self.isMoving then
        if self.cursor:getStateName() ~= CursorClickAnimationState.getName() then
            self.cursor:changeState(CursorClickAnimationState.getName(), cursorParams)
        else 
            self.cursor:update(dt, cursorParams)
        end
    elseif not canInput then
        if currentStateName ~= CursorDefaultState.getName() then
            self.cursor:changeState(CursorDefaultState.getName(), {})
        end
    else
        if anchor 
        and isAreaFree
        and currentStateName ~= CursorMoveState.getName() then
            self.cursor:changeState(CursorMoveState.getName(), cursorParams)
        elseif (not anchor or not isAreaFree)
        and currentStateName ~= CursorInvalidState.getName() then
            self.cursor:changeState(CursorInvalidState.getName(), cursorParams)
        else
            self.cursor:update(dt, cursorParams)
        end
    end
end

---Performs an action
---@param actionType 'move'|'attack'
---@param actionParams any
function Player:performAction(actionType, actionParams)
    if actionType == 'move' then
        if self:setMovementTarget(actionParams.targetPosition) then
            self.stateMachine:enterNewState(PlayerExploreMoveState.getName(), self.commonStateParams)
        end
    end
end

function Player:draw()
    self.stateMachine:draw()
    Entity.draw(self)
end

function Player:getClassName()
    return 'Player'
end