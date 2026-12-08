---Animated object that occupies tiles of the LevelGrid and can walk along paths on it
---@class Entity: Animatable, GridObject
---@field speed number Movement speed, in tiles/second
---@field path JumperPath? Path being walked; `nil` when the entity is not moving
---@field isMoving boolean If the entity is walking along a path (stays `true` until the last step's tween finishes)
---@field isDestroyed boolean If the entity was removed with `Entity:remove`; a destroyed entity is no longer updated
---@field currentTimer TimerHandle? Tween of the step being animated; `nil` between movements
---@field _spriteScale integer Scale applied when drawing the sprite
Entity = Class{__includes = {Animatable, GridObject}}

---@class EntityDef: AnimatableDef, GridObjectDef
---@field speed number? Movement speed, in tiles/second. Default: `10`

---Initializes an Entity object and places it in the LevelGrid. Raises an error if the placement fails
---@param def EntityDef Initialization definitions for Entity class
function Entity:init(def)
    Animatable.init(self, def)
    GridObject.init(self, def)

    self.speed = def.speed or 10
    self.isMoving = false
    self.isDestroyed = false
    assert(self:place(), "Entity was not able to be placed during initialization.")

    self._spriteScale = 3
end

---Advances the animation, which is `'walk'` while the entity is moving and `'idle'` otherwise. Does nothing if destroyed
---@param dt number Time, in seconds, since the last frame
function Entity:update(dt)
    if self.isDestroyed then return end
    
    Animatable.update(self, dt)
    if self.isMoving then
        self:setCurrentAnimation('walk')
    else
        self:setCurrentAnimation('idle')
    end
end

---Starts walking to a tile along the shortest valid path. Does nothing if the entity is already moving,
---is already on the target tile or there is no path to it
---@param newTilePosition Position Anchor tile (top-left) the entity must end on
---@return boolean movementBegan `true` if a path was found and the movement began; `false` if not
function Entity:moveTo(newTilePosition)
    if not self.isMoving and not (table.deepEquals(self.anchorTilePosition, newTilePosition)) then
        self.path = self.levelGrid:getPath(self.anchorTilePosition, newTilePosition, self)
        if self.path then
            self:animateMovement(1 / self.speed)
            return true
        end
    end

    return false
end

---Removes the entity: cancels the step being animated, frees its tiles in the LevelGrid and marks it as destroyed
function Entity:remove()
    if self.currentTimer then
        self.currentTimer:remove()
    end
    self.levelGrid:remove(self)
    self.isDestroyed = true
    self.isMoving = false
    self.path = nil
end

---Walks along `self.path`, one tile per tween. Before animating each step, the next tile is reserved in the LevelGrid
---and `anchorTilePosition` is updated at once; if the reservation fails, the movement stops there.
---Does nothing without a path
---@param tweenTimePerSegment number Time, in seconds, to walk each tile
function Entity:animateMovement(tweenTimePerSegment)
    if self.path then
        self.isMoving = true
        local nodes = {}
        for node, count in self.path:iter() do
            nodes[count] = node
        end

        ---Moves to the given node and chains the next one when the tween finishes. The first node (current tile) is skipped
        ---@param node JumperNode? Node to walk to; `nil` past the last node, which ends the movement
        ---@param nodeCount integer Position of the node in the path
        ---@param nodes JumperNode[] Every node of the path, in order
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
                self.anchorTilePosition = {
                    x = node:getX(),
                    y = node:getY()
                }

                self.currentTimer = Timer.tween(tweenTimePerSegment, {
                    [self.position] = {x = newPixelPosition.x, y = newPixelPosition.y}
                })
                :finish(function ()
                    self.currentTimer = nil
                    moveToNext(nodes[nextNodeCount], nextNodeCount, nodes)
                end)
            else
                self.path = nil
                self.isMoving = false
            end
        end

        moveToNext(nodes[1], 1, nodes)
    end
end


---Starts moving so that the entity's center ends under the pixel. Does nothing if the resulting tile is outside the grid
---@param pixelPosition Position Destination position, in pixels (world space)
---@return boolean movementTargetSet `true` if the movement began; `false` if the tile is outside the grid or `Entity:moveTo` refused
function Entity:setMovementTarget(pixelPosition)
    local gridTarget = self.levelGrid:tilePositionFromPixel(pixelPosition, self.sizeInTiles)
    if self.levelGrid:isTilePositionValid(gridTarget) then
        return self:moveTo(gridTarget)
    end

    return false
end

---Returns the pixel at the center of the entity, calculated from its anchor tile (so it already points to the destination while walking)
---@return Position centerPixel The pixel, in world space, at the center of the entity
function Entity:getCenterPixel()
    return self.levelGrid:getCenterPixel(self.anchorTilePosition, self.sizeInTiles)
end

---Draws the current animation frame, scaled by `_spriteScale`
function Entity:draw()
    Animatable.draw(self, self._spriteScale, self._spriteScale, self.size.width / self._spriteScale, self.size.height / self._spriteScale)
end

---Draws a line along the path being walked, from tile center to tile center. Draws nothing without a path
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

---Gets the name of this class
---@return string className The name `'Entity'`
function Entity:getClassName()
    return 'Entity'
end