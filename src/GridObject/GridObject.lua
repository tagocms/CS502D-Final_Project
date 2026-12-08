---Base class for everything that occupies tiles in a LevelGrid (entities, collidables, ...).
---Subclasses must set `position` and `size` (in pixels, top-left aligned) before calling `GridObject.init`.
---@class GridObject
---@field levelGrid LevelGrid Grid where the object lives
---@field position Position Position, in pixels, of the object's top-left corner
---@field size Size Size, in pixels
---@field anchorTilePosition Position Tile of the object's top-left corner
---@field sizeInTiles Size Size, in tiles
---@field numberOnGrid integer Number written in the grid tiles the object occupies
---@field occupiedTiles Position[] Tiles currently occupied in the grid
GridObject = Class{}

---@class GridObjectDef
---@field levelGrid LevelGrid Grid where the object lives
---@field numberOnGrid integer? Number written in the occupied tiles. Default: `1`
---@field occupiedTiles Position[]? Tiles already occupied. Default: `{}`

---Initializes a GridObject object. Does not place it in the grid
---@param def GridObjectDef Initialization definitions for GridObject class
function GridObject:init(def)
    self.levelGrid = def.levelGrid
    self.numberOnGrid = def.numberOnGrid or 1
    self.occupiedTiles = def.occupiedTiles or {}

    self:initializeTilePositionsAndSize()
end

---Calculates the anchor tile and the size in tiles from the pixel position and size
function GridObject:initializeTilePositionsAndSize()
    self.anchorTilePosition = self.levelGrid:convertPositionToGrid(self.position)
    self.sizeInTiles = self.levelGrid:convertSizeToGrid(self.size)
end

---Places the object in the grid, on its anchor tile
---@return boolean wasAbleToPlace If the placement was successful
function GridObject:place()
    return self.levelGrid:place(self, self.anchorTilePosition)
end

---Returns the tiles the object would occupy from its anchor tile and size in tiles
---@return Position[] footprint The object's footprint
function GridObject:getFootprint()
    return self.levelGrid:getFootprint(self.anchorTilePosition, self.sizeInTiles)
end
