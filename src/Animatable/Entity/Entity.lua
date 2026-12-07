---@class Entity: Animatable
---@field anchorTilePosition Position
---@field sizeInTiles Size
---@field speed number In tiles/second
---@field numberOnGrid integer
---@field occupiedTiles Position[]
---@field path JumperPath?
---@field isMoving boolean
---@field isDestroyed boolean
---@field currentTimer Timer
Entity = Class{__includes = Animatable}

---@class EntityDef: AnimatableDef
---@field speed number
---@field numberOnGrid integer
---@field occupiedTiles Position[]?
---@field levelGrid LevelGrid

---@param def EntityDef Initialization definitions for Entity class
function Entity:init(def)
    Animatable.init(self, def)
    self.numberOnGrid = def.numberOnGrid or 1
    self.occupiedTiles = def.occupiedTiles or {}
    self.levelGrid = def.levelGrid

    self.anchorTilePosition = self.levelGrid:convertPositionToGrid(self.position)
    self.sizeInTiles = self.levelGrid:convertSizeToGrid(self.size)

    self.speed = def.speed or 10
    self.isMoving = false
    self.isDestroyed = false
    assert(self:place(), "Entity was not able to be placed during initialization.")

    self._spriteScale = 3
end

function Entity:update(dt)
    if self.isDestroyed then return end
    
    Animatable.update(self, dt)
    if self.isMoving then
        self:setCurrentAnimation('walk')
    else
        self:setCurrentAnimation('idle')
    end
end

function Entity:place()
    return self.levelGrid:place(self, self.anchorTilePosition)
end

---comment
---@param newTilePosition Position New tile position
---@return boolean movementBegan If the movement began
function Entity:moveTo(newTilePosition)
    if not self.isMoving and not (table.deepEquals(self.anchorTilePosition, newTilePosition)) then
        self.path = self.levelGrid:getPath(self.anchorTilePosition, newTilePosition, self)
        if self.path then
            self:animateMovement(newTilePosition, 1 / self.speed)
            return true
        end
    end

    return false
end

function Entity:remove()
    self.levelGrid:remove(self)
    self.isDestroyed = true
    self.currentTimer:remove()
end

function Entity:animateMovement(newTilePosition, tweenTimePerSegment)
    if self.path then
        self.isMoving = true
        local nodes = {}
        for node, count in self.path:iter() do
            nodes[count] = node
        end

        local function moveToNext(node, nodeCount, nodes)
            local nextNodeCount = nodeCount + 1
            if nodeCount == 1 then
                moveToNext(nodes[nextNodeCount], nextNodeCount, nodes)
            elseif nodeCount <= #nodes then
                local newPixelPosition = self.levelGrid:convertPositionToPixelsInTileStart({x = node:getX(), y = node:getY()})
                if not self.levelGrid:move(self, {x = node:getX(), y = node:getY()}) then
                    self.path = nil
                    self.isMoving = false
                    return
                end

                self.currentTimer = Timer.tween(tweenTimePerSegment, {
                    [self.position] = {x = newPixelPosition.x, y = newPixelPosition.y}
                })
                :finish(function ()
                    self.anchorTilePosition = {
                        x = node:getX(),
                        y = node:getY()
                    }
                    moveToNext(nodes[nextNodeCount], nextNodeCount, nodes)
                    self.currentTimer = nil
                end)
            else
                self.path = nil
                self.isMoving = false
            end
        end

        moveToNext(nodes[1], 1, nodes)
    end
end


---Sets the player's movement target to the pixel position
---@param pixelPosition Position Destination position
---@return boolean movementTargetSet If the movement target was set
function Entity:setMovementTarget(pixelPosition)
    local gridTarget = self.levelGrid:tilePositionFromPixel(pixelPosition, self.sizeInTiles)
    if self.levelGrid:isTilePositionValid(gridTarget) then
        return self:moveTo(gridTarget)
    end

    return false
end

---Returns the entity's pixel position, centered on its sprite 
---@return Position centerPixel The entity's pixel position, centered on its sprite
function Entity:getCenterPixel()
    return self.levelGrid:getCenterPixel(self.anchorTilePosition, self.sizeInTiles)
end

function Entity:draw()
    Animatable.draw(self, self._spriteScale, self._spriteScale, self.size.width / self._spriteScale, self.size.height / self._spriteScale)
end

function Entity:drawPath()
    if self.path then
        local previousNode
        local tileSize = self.levelGrid:getTileSize()
        local tileWidth, tileHeight = tileSize.width, tileSize.height
        local offsetCenter = {
            x = self.size.width / self._spriteScale,
            y = self.size.height / self._spriteScale
        }
        for node, count in self.path:iter() do
            if previousNode then
                local previousNodeTileCenter = self.levelGrid:convertPositionToPixelsInTileCenter({
                    x = previousNode:getX(),
                    y = previousNode:getY()
                })
                local newNodeTileCenter = self.levelGrid:convertPositionToPixelsInTileCenter({
                    x = node:getX(),
                    y = node:getY()
                })
                love.graphics.line(
                previousNodeTileCenter.x + offsetCenter.x,
                previousNodeTileCenter.y + offsetCenter.y,
                newNodeTileCenter.x + offsetCenter.x,
                newNodeTileCenter.y + offsetCenter.y
            )
            end
            previousNode = node
        end
    end
end

function Entity:getClassName()
    return 'Entity'
end