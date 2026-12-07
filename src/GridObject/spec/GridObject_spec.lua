require 'dependencies'

describe('GridObject class tests', function ()
    -- A subclass that sets `position` and `size` (in pixels) before calling GridObject.init, as Entity and Collidable do
    local TestGridObject = Class{__includes = GridObject}

    function TestGridObject:init(def)
        self.position = def.position
        self.size = def.size
        GridObject.init(self, def)
    end

    local createLevelGrid = function (gridSize)
        return LevelGrid {
            tileSize = {width = 32, height = 32},
            gridSize = gridSize or {width = 10, height = 10}
        }
    end

    local createGridObject = function (def)
        local def = def or {}

        return TestGridObject {
            position = def.position or {x = 100, y = 200},
            size = def.size or {width = 32, height = 32},
            levelGrid = def.levelGrid or createLevelGrid(),
            numberOnGrid = def.numberOnGrid,
            occupiedTiles = def.occupiedTiles
        }
    end

    local containsPosition = function (positions, x, y)
        for i, position in ipairs(positions) do
            if position.x == x and position.y == y then
                return true
            end
        end

        return false
    end

    local countOccupiedTiles = function (levelGrid)
        local occupiedTiles = 0
        for y, line in ipairs(levelGrid._grid) do
            for x, tile in ipairs(line) do
                if tile ~= levelGrid._freeTileValue then
                    occupiedTiles = occupiedTiles + 1
                end
            end
        end

        return occupiedTiles
    end

    describe('GridObject:init(def)', function ()
        it('Correctly initializes the level grid', function ()
            local levelGrid = createLevelGrid()

            local gridObject = createGridObject({levelGrid = levelGrid})

            assert.are.equals(levelGrid, gridObject.levelGrid)
        end)

        it('Correctly initializes numberOnGrid', function ()
            local gridObject = createGridObject({numberOnGrid = 6})

            assert.are.equals(6, gridObject.numberOnGrid)
        end)

        it('Defaults numberOnGrid to 1', function ()
            local gridObject = createGridObject()

            assert.are.equals(1, gridObject.numberOnGrid)
        end)

        it('Correctly initializes the occupied tiles', function ()
            local occupiedTiles = {{x = 1, y = 1}}

            local gridObject = createGridObject({occupiedTiles = occupiedTiles})

            assert.are.equals(occupiedTiles, gridObject.occupiedTiles)
        end)

        it('Defaults the occupied tiles to an empty table', function ()
            local gridObject = createGridObject()

            assert.are.same({}, gridObject.occupiedTiles)
        end)

        it('Doesnt share the default occupied tiles between objects', function ()
            local first = createGridObject()
            local second = createGridObject()

            first.occupiedTiles[1] = {x = 1, y = 1}

            assert.are.same({}, second.occupiedTiles)
        end)

        it('Correctly initializes the anchor tile from the pixel position', function ()
            -- Pixel (100, 200) is in the tile (4, 7)
            local gridObject = createGridObject()

            assert.are.same({x = 4, y = 7}, gridObject.anchorTilePosition)
        end)

        it('Uses the tile of the top-left corner as the anchor', function ()
            local gridObject = createGridObject({position = {x = 64, y = 32}, size = {width = 96, height = 96}})

            assert.are.same({x = 3, y = 2}, gridObject.anchorTilePosition)
        end)

        it('Correctly initializes the size in tiles from the pixel size', function ()
            local gridObject = createGridObject({size = {width = 96, height = 64}})

            assert.are.same({width = 3, height = 2}, gridObject.sizeInTiles)
        end)

        it('Rounds the size in tiles up', function ()
            local gridObject = createGridObject({size = {width = 33, height = 1}})

            assert.are.same({width = 2, height = 1}, gridObject.sizeInTiles)
        end)

        it('Has no size in tiles when it has no size', function ()
            local gridObject = createGridObject({size = {width = 0, height = 0}})

            assert.are.same({width = 0, height = 0}, gridObject.sizeInTiles)
        end)

        it('Uses the tile size of the level grid', function ()
            local levelGrid = LevelGrid {
                tileSize = {width = 16, height = 8},
                gridSize = {width = 20, height = 20}
            }

            local gridObject = createGridObject({levelGrid = levelGrid, position = {x = 40, y = 20}, size = {width = 32, height = 16}})

            assert.are.same({x = 3, y = 3}, gridObject.anchorTilePosition)
            assert.are.same({width = 2, height = 2}, gridObject.sizeInTiles)
        end)

        it('Doesnt place itself in the grid', function ()
            local levelGrid = createLevelGrid()

            local gridObject = createGridObject({levelGrid = levelGrid})

            assert.are.same({}, gridObject.occupiedTiles)
            assert.are.equals(0, countOccupiedTiles(levelGrid))
        end)
    end)

    describe('GridObject:initializeTilePositionsAndSize()', function ()
        it('Calculates the anchor tile again from the current pixel position', function ()
            local gridObject = createGridObject()

            gridObject.position = {x = 0, y = 0}
            gridObject:initializeTilePositionsAndSize()

            assert.are.same({x = 1, y = 1}, gridObject.anchorTilePosition)
        end)

        it('Calculates the size in tiles again from the current pixel size', function ()
            local gridObject = createGridObject()

            gridObject.size = {width = 96, height = 96}
            gridObject:initializeTilePositionsAndSize()

            assert.are.same({width = 3, height = 3}, gridObject.sizeInTiles)
        end)
    end)

    describe('GridObject:place()', function ()
        local levelGrid

        before_each(function ()
            levelGrid = createLevelGrid()
        end)

        it('Returns true when the area is free', function ()
            local gridObject = createGridObject({levelGrid = levelGrid})

            assert.is_true(gridObject:place())
        end)

        it('Occupies its tile in the grid', function ()
            local gridObject = createGridObject({levelGrid = levelGrid, numberOnGrid = 4})

            gridObject:place()

            assert.are.equals(4, levelGrid:getTile({x = 4, y = 7}))
            assert.are.equals(gridObject, levelGrid:getOccupantInTile({x = 4, y = 7}))
        end)

        it('Occupies every tile of an object bigger than a tile', function ()
            local gridObject = createGridObject({levelGrid = levelGrid, position = {x = 0, y = 0}, size = {width = 96, height = 64}})

            gridObject:place()

            assert.are.equals(6, countOccupiedTiles(levelGrid))
            assert.are.equals(6, #gridObject.occupiedTiles)
        end)

        it('Stores the tiles it occupies', function ()
            local gridObject = createGridObject({levelGrid = levelGrid})

            gridObject:place()

            assert.are.same({{x = 4, y = 7}}, gridObject.occupiedTiles)
        end)

        it('Returns false when the area is occupied by another object', function ()
            createGridObject({levelGrid = levelGrid}):place()
            local gridObject = createGridObject({levelGrid = levelGrid})

            assert.is_false(gridObject:place())
        end)

        it('Returns false when the object is outside of the grid', function ()
            local gridObject = createGridObject({levelGrid = levelGrid, position = {x = 5000, y = 5000}})

            assert.is_false(gridObject:place())
            assert.are.equals(0, countOccupiedTiles(levelGrid))
        end)

        it('Returns false when it is already placed', function ()
            local gridObject = createGridObject({levelGrid = levelGrid})
            gridObject:place()

            assert.is_false(gridObject:place())
        end)
    end)

    describe('GridObject:getFootprint()', function ()
        local levelGrid

        before_each(function ()
            levelGrid = createLevelGrid()
        end)

        it('Returns the tile of an object of a tile', function ()
            local gridObject = createGridObject({levelGrid = levelGrid})

            assert.are.same({{x = 4, y = 7}}, gridObject:getFootprint())
        end)

        it('Returns every tile of an object bigger than a tile', function ()
            local gridObject = createGridObject({levelGrid = levelGrid, position = {x = 64, y = 32}, size = {width = 96, height = 64}})

            local footprint = gridObject:getFootprint()

            assert.are.equals(6, #footprint)
            for x = 3, 5 do
                for y = 2, 3 do
                    assert(containsPosition(footprint, x, y), 'Missing tile ' .. x .. ', ' .. y .. '.')
                end
            end
        end)

        it('Returns the tiles of the footprint even when the object is not placed', function ()
            local gridObject = createGridObject({levelGrid = levelGrid})

            assert.are.same({}, gridObject.occupiedTiles)
            assert.are.equals(1, #gridObject:getFootprint())
        end)

        it('Is the same as the footprint of the level grid for its anchor and size', function ()
            local gridObject = createGridObject({levelGrid = levelGrid, position = {x = 64, y = 32}, size = {width = 96, height = 64}})

            assert.are.same(
                levelGrid:getFootprint(gridObject.anchorTilePosition, gridObject.sizeInTiles),
                gridObject:getFootprint()
            )
        end)

        it('Returns the tiles outside of the grid too', function ()
            local gridObject = createGridObject({levelGrid = levelGrid, position = {x = 288, y = 288}, size = {width = 96, height = 96}})

            assert.are.equals(9, #gridObject:getFootprint())
        end)

        it('Returns a new list on every call', function ()
            local gridObject = createGridObject({levelGrid = levelGrid})

            assert.are_not.equals(gridObject:getFootprint(), gridObject:getFootprint())
        end)

        it('Matches the tiles occupied after placing it', function ()
            local gridObject = createGridObject({levelGrid = levelGrid, position = {x = 64, y = 32}, size = {width = 96, height = 64}})
            local footprint = gridObject:getFootprint()

            gridObject:place()

            assert.are.same(footprint, gridObject.occupiedTiles)
        end)
    end)

    describe('Classes that use GridObject', function ()
        it('Gives its methods to Entity', function ()
            assert.are.equals(GridObject.getFootprint, Entity.getFootprint)
            assert.are.equals(GridObject.initializeTilePositionsAndSize, Entity.initializeTilePositionsAndSize)
        end)

        it('Gives its methods to Player through Entity', function ()
            assert.are.equals(GridObject.getFootprint, Player.getFootprint)
        end)

        it('Gives its methods to Collidable', function ()
            assert.are.equals(GridObject.getFootprint, Collidable.getFootprint)
            assert.are.equals(GridObject.initializeTilePositionsAndSize, Collidable.initializeTilePositionsAndSize)
        end)

        it('Uses the place of GridObject in Entity', function ()
            assert.are.equals(GridObject.place, Entity.place)
        end)

        it('Overrides the place of GridObject in Collidable', function ()
            assert.are_not.equals(GridObject.place, Collidable.place)
        end)

        it('Keeps the init of Entity and Collidable', function ()
            assert.are_not.equals(GridObject.init, Entity.init)
            assert.are_not.equals(GridObject.init, Collidable.init)
        end)
    end)
end)
