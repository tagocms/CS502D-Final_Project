---Static obstacle from the map. Its pixel position and size come from the bounding box of the map object
---@class Collidable: GridObject
Collidable = Class{__includes = GridObject}

---@class CollidableDef
---@field object CollidableShape Map object (rectangle or polygon) the collidable is built from
---@field levelGrid LevelGrid Grid where the collidable is placed
---@field numberOnGrid integer? Number written in the occupied tiles. Default: `1`

---Initializes a Collidable object and marks its tiles in the LevelGrid
---@param def CollidableDef Initilization definitions for Collidable
function Collidable:init(def)
    local object = def.object

    local isPolygon = object.shape == 'polygon'
    local vertices = object.polygon
    if isPolygon and vertices then
        local minX = vertices[1].x
        local maxX = vertices[1].x
        local minY = vertices[1].y
        local maxY = vertices[1].y

        for i = 2, #vertices do
            local p = vertices[i]
            if p.x < minX then minX = p.x end
            if p.x > maxX then maxX = p.x end
            if p.y < minY then minY = p.y end
            if p.y > maxY then maxY = p.y end
        end

        self.size = {
            width = maxX - minX,
            height = maxY - minY
        }
        self.position = {
            x = minX,
            y = minY
        }
    else
        self.size = {
            width = object.width,
            height = object.height
        }
        self.position = {
            x = object.x,
            y = object.y
        }
    end

    GridObject.init(self, {levelGrid = def.levelGrid, numberOnGrid = def.numberOnGrid})

    self:place()
end

---Marks every tile of the collidable in the grid. Unlike entities, collidables don't need a free area:
---they can overlap each other, and the tiles of the union are all marked.
function Collidable:place()
    local footprint = self:getFootprint()
    for i, position in ipairs(footprint) do
        self.levelGrid:setTile(position, self.numberOnGrid)
        self.levelGrid:setOccupantInTile(position, self)
    end
    self.occupiedTiles = footprint
end

---Gets the pixel position of the collidable's top-left corner
---@return Position position Position, in pixels, of the top-left corner
function Collidable:getPosition()
    return self.position
end

---Gets the size of the collidable's bounding box
---@return Size size Size, in pixels
function Collidable:getSize()
    return self.size
end