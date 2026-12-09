---Grid of tiles of the level: tells which tiles are occupied and by whom, and finds paths between tiles.
---It is 1-based and indexed `[y][x]`; objects are anchored by their top-left tile
---@class LevelGrid
---@field _tileSize Size Size, in pixels, of a tile
---@field _gridSize Size Size, in tiles, of the grid
---@field _freeTileValue integer Number that marks a free tile in `_grid`
---@field _occupiedTileValue integer Number that marks an occupied tile in the grids built for pathfinding
---@field _grid integer[][] Number of each tile (`_freeTileValue` if free), indexed `[y][x]`; read by the pathfinder
---@field _occupants GridObject[][] Object occupying each tile (`nil` if free), indexed `[y][x]`
---@field pathfinder Pathfinder Pathfinder over `_grid`
LevelGrid = Class{}

---@class LevelGridDef
---@field tileSize Size? Size, in pixels, of a tile. Default: `32` x `32`
---@field gridSize Size? Size, in tiles, of the grid. Default: `32` x `32`
---@field freeTileValue integer? Number that marks a free tile. Default: `0`
---@field occupiedTileValue integer? Number that marks an occupied tile in pathfinding. Default: `freeTileValue + 1`

---Initializes a LevelGrid object
---@param def LevelGridDef Initialization definitions for LevelGrid class
function LevelGrid:init(def)
    self._tileSize = def.tileSize or {
        width = 32,
        height = 32
    }
    self._gridSize = def.gridSize or {
        width = 32,
        height = 32
    }
    self._freeTileValue = def.freeTileValue or 0
    self._occupiedTileValue = def.occupiedTileValue or self._freeTileValue + 1

    self:initializeGrid()
    self:initializePathfinder()
end

---Initializes the grid. 
---Grid is 1-based, indexed at `grid[y][x]` and entity anchor positions are top-left aligned
function LevelGrid:initializeGrid()
    self._grid = {}
    self._occupants = {}

    for i = 1, self._gridSize.height do
        ---@type integer[]
        local gridLine = {}
        ---@type GridObject[]
        local occupantsLine = {}
        for j = 1, self._gridSize.width do
            table.insert(gridLine, j, self._freeTileValue)
            table.insert(occupantsLine, j, nil)
        end
        table.insert(self._grid, i, gridLine)
        table.insert(self._occupants, i, occupantsLine)
    end
end

---Initializes the pathfinder object.
function LevelGrid:initializePathfinder()
    self.pathfinder = Pathfinder(Grid:new(self._grid), 'JPS', self._freeTileValue)
    self.pathfinder:setMode('ORTHOGONAL')
end

---Converts a given size from pixel to tile size
---@param sizeInPixels Size Size, in pixels
---@return Size sizeInTiles The input size, converted to tile space
function LevelGrid:convertSizeToGrid(sizeInPixels)
    ---@type Size
    local sizeInTiles = {
        width = math.ceil(sizeInPixels.width / self._tileSize.width),
        height = math.ceil(sizeInPixels.height / self._tileSize.height)
    }
    return sizeInTiles
end

---Converts a given size from tiles to pixel size
---@param sizeInTiles Size Size, in tiles
---@return Size sizeInPixels The input size, converted to pixel space
function LevelGrid:convertSizeToPixels(sizeInTiles)
    ---@type Size
    local sizeInPixels = {
        width = sizeInTiles.width * self._tileSize.width,
        height = sizeInTiles.height * self._tileSize.height
    }
    return sizeInPixels
end

---Converts a given position from tile to pixel space
---@param tilePosition Position Target tile position
---@param tileSize Size Grid tile size
---@param center boolean? Default: `false`. If the conversion should return the pixel position centered or top-left aligned to the target tile
---@return Position pixelPosition The position, in pixels, of the given tile position (centered or top-left aligned)
function LevelGrid.convertPositionFromGridToPixels(tilePosition, tileSize, center)
    local tileWidth, tileHeight = tileSize.width, tileSize.height
    local center = center or false

    local x = (tilePosition.x - 1) * tileWidth + (center and tileWidth / 2 or 0)
    local y = (tilePosition.y - 1) * tileHeight + (center and tileHeight / 2 or 0)
    ---@type Position
    local pixelPosition = {
        x = x,
        y = y
    }

    return pixelPosition
end

---Converts a given position from tile to pixel space, utilizing this instance's tileSize and top-left aligned
---@param tilePosition Position Target tile position
---@return Position pixelPosition The position, in pixels, of the given tile position (top-left aligned)
function LevelGrid:convertPositionToPixelsInTileStart(tilePosition)
    return LevelGrid.convertPositionFromGridToPixels(tilePosition, self._tileSize, false)
end

---Converts a given position from tile to pixel space, utilizing this instance's tileSize and center aligned
---@param tilePosition Position Target tile position
---@return Position pixelPosition The position, in pixels, of the given tile position (center aligned)
function LevelGrid:convertPositionToPixelsInTileCenter(tilePosition)
    return LevelGrid.convertPositionFromGridToPixels(tilePosition, self._tileSize, true)
end

---Converts a given position from pixel to tile space
---@param pixelPosition Position Target pixel position
---@param tileSize Size Grid tile size
---@return Position tilePosition The position, in tile space, of the given pixel position
function LevelGrid.convertPositionFromPixelsToGrid(pixelPosition, tileSize)
    local tileWidth, tileHeight = tileSize.width, tileSize.height

    local x = math.floor(pixelPosition.x / tileWidth) + 1
    local y = math.floor(pixelPosition.y / tileHeight) + 1
    ---@type Position
    local tilePosition = {
        x = x,
        y = y
    }

    return tilePosition
end

---Converts a given position from pixel to tile space, utilizing this instance's tileSize
---@param pixelPosition Position Target pixel position
---@return Position tilePosition The position, in tile space, of the given pixel position
function LevelGrid:convertPositionToGrid(pixelPosition)
    return LevelGrid.convertPositionFromPixelsToGrid(pixelPosition, self._tileSize)
end

---Calculates an object's occupied tiles, considering the object's anchor and size in pixels
---@param pixelPosition Position Target pixel position
---@param objectSizeInPixels Size The object's size, in pixels
---@return Position[] occupiedPositions The object's footprint, in tile space
function LevelGrid:convertPositionAndSizeFromPixelsToGrid(pixelPosition, objectSizeInPixels)
    local tileWidth, tileHeight = self._tileSize.width, self._tileSize.height

    local first = self:convertPositionToGrid(pixelPosition)
    local lastX = math.ceil((pixelPosition.x + objectSizeInPixels.width) / tileWidth)
    local lastY = math.ceil((pixelPosition.y + objectSizeInPixels.height) / tileHeight)

    ---@type Position[]
    local positionsOccupied = {}
    for x = math.max(1, first.x), math.min(self._gridSize.width, lastX) do
        for y = math.max(1, first.y), math.min(self._gridSize.height, lastY) do
            positionsOccupied[#positionsOccupied+1] = {x = x, y = y}
        end
    end

    return positionsOccupied
end

---Calculates the tiles an object occupies, from its anchor tile and size in tiles (tiles outside the grid are not filtered)
---@param tilePosition Position Position at the top-left corner of the object
---@param sizeInTiles Size Size of the object in tiles
---@return Position[] occupiedTiles The tiles the object occupies
function LevelGrid:getFootprint(tilePosition, sizeInTiles)
    ---@type Position[]
    local occupiedTiles = {}
    for y = tilePosition.y, tilePosition.y + sizeInTiles.height - 1 do
        for x = tilePosition.x, tilePosition.x + sizeInTiles.width - 1 do
            occupiedTiles[#occupiedTiles+1] = {x = x, y = y}
        end
    end

    return occupiedTiles
end

---Places an entity inside the specified tile position, anchored to its top-left corner.
---Fails, changing nothing, if the entity has no size in tiles, if the area is not free (ignoring the entity itself)
---or if the entity already occupies tiles
---@param entity GridObject Entity to place
---@param tilePosition Position Position to be placed
---@return boolean wasAbleToPlace If the placement of the entity was successful 
function LevelGrid:place(entity, tilePosition)
    if entity.sizeInTiles == nil then
        return false
    end
    if not self:isAreaFree(tilePosition, entity.sizeInTiles, {entity})
    or (entity.occupiedTiles and #entity.occupiedTiles > 0) then
        return false
    end

    local tilesToOccupy = self:getFootprint(tilePosition, entity.sizeInTiles)
    for i, tilesToOccupy in ipairs(tilesToOccupy) do
        self:setTile(tilesToOccupy, entity.numberOnGrid)
        self:setOccupantInTile(tilesToOccupy, entity)
    end
    entity.occupiedTiles = tilesToOccupy

    return true
end

---Frees every tile the entity occupies and clears its `occupiedTiles`
---@param entity GridObject Entity to remove from occupied tiles
function LevelGrid:remove(entity)
    for i, occupiedTile in ipairs(entity.occupiedTiles) do
        self:setTile(occupiedTile, self._freeTileValue)
        self:setOccupantInTile(occupiedTile, nil)
    end
    entity.occupiedTiles = {}
end

---Moves the entity to a new anchor tile: frees its tiles and places it again. Fails, changing nothing, if the new area is not free
---@param entity GridObject Entity to move
---@param newTilePosition Position New anchor tile (top-left)
---@return boolean wasAbleToMove If the movement of the entity was successful 
function LevelGrid:move(entity, newTilePosition)
    if not self:isAreaFree(newTilePosition, entity.sizeInTiles, {entity}) then return false end
    self:remove(entity)
    self:place(entity, newTilePosition)

    return true
end

---@alias TilePositionValid {x: integer, y: integer, isTileValid: boolean}

---Returns all positions for the entity in the grid, marked as valid or invalid
---@param entity GridObject Entity to check
---@return TilePositionValid[] positions Positions in the whole grid for the entity, marked as valid or invalid
function LevelGrid:getValidPositionsFor(entity)
    ---@type TilePositionValid[]
    local positions = {}

    for y = 1, #self._grid do
        for x = 1, #self._grid[y] do
            local tilePosition = {x = x, y = y}
            tilePosition.isTileValid = self:isAreaFree(tilePosition, entity.sizeInTiles, {entity})
            positions[#positions+1] = tilePosition
        end
    end

    return positions
end

---Gets the path, if valid, to target position. A tile is walkable only if the whole footprint of the entity
---fits on it (ignoring the entity itself); movement is orthogonal
---@param from Position Origin tile (the entity's anchor)
---@param to Position Destination tile (the entity's anchor)
---@param entity GridObject Object to move from origin to destination
---@return JumperPath? path Path from origin to the destination, if possible and/or valid
function LevelGrid:getPath(from, to, entity)
    local positions = self:getValidPositionsFor(entity)
    local gridCopy = {}
    for i = 1, self._gridSize.height do
        local line = {}
        for j = 1, self._gridSize.width do
            table.insert(line, j, self._freeTileValue)
        end
        table.insert(gridCopy, i, line)
    end

    for i, position in ipairs(positions) do
        if position.isTileValid then
            gridCopy[position.y][position.x] = self._freeTileValue
        else
            gridCopy[position.y][position.x] = self._occupiedTileValue
        end
    end

    ---@type Pathfinder
    local finder = Pathfinder:new(Grid:new(gridCopy), nil, self._freeTileValue)
    finder:setMode('ORTHOGONAL')

    return finder:getPath(from.x, from.y, to.x, to.y)
end

---Gets, along a single axis, the anchor (top-left) tile of an object so that its center is under the given pixel.
---Odd sizes are centered on the middle tile; even sizes snap to the closest intersection between tiles
---(ties go down/right).
---@param pixel number Pixel along the axis
---@param tileSize number Size, in pixels, of a tile along the axis
---@param sizeInTiles integer Size, in tiles, of the object along the axis
---@return integer anchor Anchor tile along the axis
function LevelGrid.anchorFromPixelAxis(pixel, tileSize, sizeInTiles)
    if sizeInTiles % 2 == 0 then
        return math.floor(pixel / tileSize + 0.5) + 1 - sizeInTiles / 2
    end

    return math.floor(pixel / tileSize) + 1 - math.floor(sizeInTiles / 2)
end

---Gets, along a single axis, the pixel at the center of an object given its anchor (top-left) tile.
---Inverse of `LevelGrid.anchorFromPixelAxis`
---@param anchor integer Anchor tile along the axis
---@param tileSize number Size, in pixels, of a tile along the axis
---@param sizeInTiles integer Size, in tiles, of the object along the axis
---@return number centerPixel Pixel at the center of the object along the axis
function LevelGrid.centerPixelAxis(anchor, tileSize, sizeInTiles)
    local centerTile = anchor + math.floor(sizeInTiles / 2)
    local isSizeEven = sizeInTiles % 2 == 0

    return (centerTile - 1) * tileSize + (isSizeEven and 0 or tileSize / 2)
end

---Gets the tile position anchor from a pixel position and the entity's size in tiles
---@param pixelPosition Position Position, in pixels
---@param sizeInTiles Size Size, in tiles, of the entity
---@return Position tilePosition Anchor for the entity (given its size) on the grid
function LevelGrid:tilePositionFromPixel(pixelPosition, sizeInTiles)
    ---@type Position
    local tilePosition = {
        x = LevelGrid.anchorFromPixelAxis(pixelPosition.x, self._tileSize.width, sizeInTiles.width),
        y = LevelGrid.anchorFromPixelAxis(pixelPosition.y, self._tileSize.height, sizeInTiles.height)
    }

    return tilePosition
end

---Gets the center pixel position for an anchor, given its entity's size in tiles
---@param tilePositionAnchor Position Entity's tile anchor
---@param sizeInTiles Size Entity's size in tiles
---@return Position centerPixelPosition The pixel at the center of the entity, given the anchor and its size in tiles
function LevelGrid:getCenterPixel(tilePositionAnchor, sizeInTiles)
    ---@type Position
    local centerPixelPosition = {
        x = LevelGrid.centerPixelAxis(tilePositionAnchor.x, self._tileSize.width, sizeInTiles.width),
        y = LevelGrid.centerPixelAxis(tilePositionAnchor.y, self._tileSize.height, sizeInTiles.height)
    }

    return centerPixelPosition
end

---Distance between the first and second entities, given their positions and footprints
---@param firstEntity GridObject First entity
---@param secondEntity GridObject Second entity
---@return number minDistance The minimum distance between both entities
function LevelGrid:distanceBetweenEntities(firstEntity, secondEntity)
    ---@type number?
    local minDistance = nil

    local firstEntityFootprint = self:getFootprint(firstEntity.anchorTilePosition, firstEntity.sizeInTiles)
    local secondEntityFootprint = self:getFootprint(secondEntity.anchorTilePosition, secondEntity.sizeInTiles)

    for i, firstEntityPosition in ipairs(firstEntityFootprint) do
        for j, secondEntityPosition in ipairs(secondEntityFootprint) do
            local deltaX, deltaY = firstEntityPosition.x - secondEntityPosition.x, firstEntityPosition.y - secondEntityPosition.y
            local distance = math.sqrt((deltaX * deltaX) + (deltaY * deltaY))
            if not minDistance then
                minDistance = distance
            elseif distance < minDistance then
                minDistance = distance
            end
        end
    end

    return minDistance
end

---Checks if an entity with a given anchor and size in tiles is inside the target tile position
---@param targetTilePosition Position Target tile's position
---@param anchorTilePosition Position Entity's anchor tile's position
---@param sizeInTiles Size Entity's size in tiles
---@return boolean isInside `true` if the entity is inside the tile; `false` if not.
function LevelGrid:isInside(targetTilePosition, anchorTilePosition, sizeInTiles)
    local positionsOccupied = self:getFootprint(anchorTilePosition, sizeInTiles)

    for i, position in ipairs(positionsOccupied) do
        if position.x == targetTilePosition.x and position.y == targetTilePosition.y then
            return true
        end
    end

    return false
end

---Checks if the destination tile is walkable
---@param tilePosition Position The target tile's position
---@return boolean isWalkable If the target tile is walkable
function LevelGrid:isWalkable(tilePosition)
    if not self:isTilePositionValid(tilePosition) then
        return false
    else
        return self:getTile(tilePosition) == self._freeTileValue
    end
end

---Checks if the tile position is inside the LevelGrid
---@param tilePosition Position The tile position to check
---@return boolean isTileValid `true` if the position is inside the grid; `false` if not
function LevelGrid:isTilePositionValid(tilePosition)
    return tilePosition.x <= self._gridSize.width
    and tilePosition.x >= 1
    and tilePosition.y <= self._gridSize.height
    and tilePosition.y >= 1
end

---Returns the number in the tile position, for the pathfinder
---@param tilePosition Position The position of the tile to check
---@return integer? numberOnGrid If the tile is valid and if there is an occupant inside the tile, returns its number; else, returns `nil`
function LevelGrid:getTile(tilePosition)
    if not self:isTilePositionValid(tilePosition) then
        return nil
    end
    return self._grid[tilePosition.y][tilePosition.x]
end

---Returns the occupant in the tile position
---@param tilePosition Position The position of the tile to check
---@return GridObject? occupant If the tile is valid and if there is an occupant inside the tile, returns it; else, returns `nil`
function LevelGrid:getOccupantInTile(tilePosition)
    if not self:isTilePositionValid(tilePosition) then
        return nil
    end
    return self._occupants[tilePosition.y][tilePosition.x]
end

---Sets the value in the tile position if it's valid.
---@param tilePosition Position Tile position to have its value changed
---@param newValue integer New value
function LevelGrid:setTile(tilePosition, newValue)
    if self:isTilePositionValid(tilePosition) then
        self._grid[tilePosition.y][tilePosition.x] = newValue
    end
end

---Sets the occupant in the tile position if it's valid.
---@param tilePosition Position Tile position to have its value changed
---@param newOccupant GridObject? New occupant
function LevelGrid:setOccupantInTile(tilePosition, newOccupant)
    if self:isTilePositionValid(tilePosition) then
        self._occupants[tilePosition.y][tilePosition.x] = newOccupant
    end
end

---Checks if the target area is free and can be moved into.
---@param tilePosition Position The target position
---@param sizeInTiles Size? The size, in tiles, of the object. Default: `1` x `1`
---@param entitiesToIgnore GridObject[]? The references to entities to ignore. Default: `{}`
---@return boolean isAreaFree The result, if the area is free or not
function LevelGrid:isAreaFree(tilePosition, sizeInTiles, entitiesToIgnore)
    if not tilePosition then return false end

    local sizeInTiles = sizeInTiles or {width = 1, height = 1}
    local entitiesToIgnore = entitiesToIgnore or {}

    for y = tilePosition.y, tilePosition.y + sizeInTiles.height - 1 do
        for x = tilePosition.x, tilePosition.x + sizeInTiles.width - 1 do
            local position = {x = x, y = y}
            if not self:isWalkable(position)
                and not table.contains(entitiesToIgnore, self:getOccupantInTile(position)) then
                return false
            end
        end
    end

    return true
end

---Gets the grid's tile size in pixels
---@return Size tileSize The grid's tile size in pixels
function LevelGrid:getTileSize()
    return self._tileSize
end

---Gets the grid's size in tiles
---@return Size gridSize The grid's size in tiles
function LevelGrid:getGridSize()
    return self._gridSize
end

---Draws the level grid to the screen.
function LevelGrid:draw()
    for y, line in ipairs(self._grid) do
        for x, tile in ipairs(line) do
            local pixelPosition = self:convertPositionToPixelsInTileStart({x = x, y = y})
            -- Tile text
            love.graphics.printf(
                tile,
                pixelPosition.x, pixelPosition.y,
                self._tileSize.width,
                'center',
                nil, nil, nil, nil, -8
            )
            -- Rectangle
            love.graphics.rectangle(
                'line', 
                pixelPosition.x, pixelPosition.y,
                self._tileSize.width, self._tileSize.height
            )
        end
    end
end