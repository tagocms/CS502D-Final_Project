require 'dependencies'

describe('Collidable class tests', function ()
    local createRectangle = function (x, y, width, height)
        return {
            shape = 'rectangle',
            x = x or 0,
            y = y or 0,
            width = width or 32,
            height = height or 32
        }
    end

    -- Vertices are expected in world coordinates, as STI converts them when loading a map
    local createPolygon = function (vertices, x, y)
        return {
            shape = 'polygon',
            x = x or 0,
            y = y or 0,
            width = 0,
            height = 0,
            polygon = vertices
        }
    end

    local createLevelGrid = function (gridSize)
        return LevelGrid {
            tileSize = {width = 32, height = 32},
            gridSize = gridSize or {width = 60, height = 60}
        }
    end

    local createCollidable = function (object, levelGrid, numberOnGrid)
        return Collidable {
            object = object,
            levelGrid = levelGrid or createLevelGrid(),
            numberOnGrid = numberOnGrid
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

    -- Same shape as the polygon in the CastleOutside map that starts at its bottom-left corner:
    -- relative vertices (0, 0), (64, 0), (64, -64) on the object at (1472, 160)
    local createTriangleWithOriginAtTheBottom = function ()
        return createPolygon({
            {x = 1472, y = 160}, {x = 1536, y = 160}, {x = 1536, y = 96}
        }, 1472, 160)
    end

    -- Relative vertices (0, 0), (0, 64), (64, 64) on the object at (1632, 96)
    local createTriangleWithOriginAtTheTop = function ()
        return createPolygon({
            {x = 1632, y = 96}, {x = 1632, y = 160}, {x = 1696, y = 160}
        }, 1632, 96)
    end

    describe('Collidable:init(def)', function ()
        describe('Rectangles', function ()
            it('Correctly initializes position from the object', function ()
                local collidable = createCollidable(createRectangle(96, 160, 64, 32))

                assert.are.same({x = 96, y = 160}, collidable.position)
            end)

            it('Correctly initializes size from the object', function ()
                local collidable = createCollidable(createRectangle(96, 160, 64, 32))

                assert.are.same({width = 64, height = 32}, collidable.size)
            end)

            it('Correctly initializes the anchor tile', function ()
                local collidable = createCollidable(createRectangle(96, 160, 64, 32))

                assert.are.same({x = 4, y = 6}, collidable.anchorTilePosition)
            end)

            it('Correctly initializes the size in tiles', function ()
                local collidable = createCollidable(createRectangle(96, 160, 64, 32))

                assert.are.same({width = 2, height = 1}, collidable.sizeInTiles)
            end)
        end)

        describe('Polygons', function ()
            it('Correctly initializes position as the top-left corner of the bounding box', function ()
                local collidable = createCollidable(createPolygon({
                    {x = 40, y = 70}, {x = 100, y = 50}, {x = 90, y = 120}
                }))

                assert.are.same({x = 40, y = 50}, collidable.position)
            end)

            it('Correctly initializes size as the size of the bounding box', function ()
                local collidable = createCollidable(createPolygon({
                    {x = 40, y = 70}, {x = 100, y = 50}, {x = 90, y = 120}
                }))

                assert.are.same({width = 60, height = 70}, collidable.size)
            end)

            it('Finds the bounding box when the minimum is not in the first vertex', function ()
                local collidable = createCollidable(createPolygon({
                    {x = 100, y = 100}, {x = 120, y = 90}, {x = 30, y = 40}, {x = 80, y = 60}
                }))

                assert.are.same({x = 30, y = 40}, collidable.position)
                assert.are.same({width = 90, height = 60}, collidable.size)
            end)

            it('Doesnt use the origin of the object as the position', function ()
                local collidable = createCollidable(createTriangleWithOriginAtTheBottom())

                assert.are_not.equals(160, collidable.position.y, 'Position is the origin of the object, not the bounding box.')
            end)

            it('Correctly handles a triangle whose origin is at the bottom', function ()
                local collidable = createCollidable(createTriangleWithOriginAtTheBottom())

                assert.are.same({x = 1472, y = 96}, collidable.position)
                assert.are.same({width = 64, height = 64}, collidable.size)
            end)

            it('Correctly handles a triangle whose origin is at the top', function ()
                local collidable = createCollidable(createTriangleWithOriginAtTheTop())

                assert.are.same({x = 1632, y = 96}, collidable.position)
                assert.are.same({width = 64, height = 64}, collidable.size)
            end)

            it('Correctly handles a polygon with a single vertex as a point', function ()
                local collidable = createCollidable(createPolygon({{x = 50, y = 80}}))

                assert.are.same({x = 50, y = 80}, collidable.position)
                assert.are.same({width = 0, height = 0}, collidable.size)
            end)

            it('Correctly initializes the anchor tile of a triangle whose origin is at the bottom', function ()
                local collidable = createCollidable(createTriangleWithOriginAtTheBottom())

                assert.are.same({x = 47, y = 4}, collidable.anchorTilePosition)
                assert.are.same({width = 2, height = 2}, collidable.sizeInTiles)
            end)

            it('Correctly initializes the anchor tile of a triangle whose origin is at the top', function ()
                local collidable = createCollidable(createTriangleWithOriginAtTheTop())

                assert.are.same({x = 52, y = 4}, collidable.anchorTilePosition)
                assert.are.same({width = 2, height = 2}, collidable.sizeInTiles)
            end)

            it('Doesnt change the vertices of the object', function ()
                local object = createTriangleWithOriginAtTheBottom()
                local original = deepcopy(object)

                createCollidable(object)

                assert.are.same(original, object)
            end)
        end)

        describe('Grid object', function ()
            it('Correctly initializes the level grid', function ()
                local levelGrid = createLevelGrid()

                local collidable = createCollidable(createRectangle(), levelGrid)

                assert.are.equals(levelGrid, collidable.levelGrid)
            end)

            it('Defaults numberOnGrid to 1', function ()
                local collidable = createCollidable(createRectangle())

                assert.are.equals(1, collidable.numberOnGrid)
            end)

            it('Correctly initializes numberOnGrid', function ()
                local collidable = createCollidable(createRectangle(), nil, 7)

                assert.are.equals(7, collidable.numberOnGrid)
            end)

            it('Always has a table of occupied tiles', function ()
                assert.are.equals('table', type(createCollidable(createRectangle()).occupiedTiles))
                assert.are.equals('table', type(createCollidable(createTriangleWithOriginAtTheBottom()).occupiedTiles))
                assert.are.equals('table', type(createCollidable(createRectangle(0, 0, 0, 0)).occupiedTiles))
            end)

            it('Always has a table of occupied tiles even when it overlaps another collidable', function ()
                local levelGrid = createLevelGrid()
                createCollidable(createRectangle(0, 0, 64, 64), levelGrid)

                local overlapping = createCollidable(createRectangle(32, 32, 64, 64), levelGrid)

                assert.are.equals('table', type(overlapping.occupiedTiles))
            end)

            it('Can be removed from the grid without failing', function ()
                local levelGrid = createLevelGrid()
                local collidable = createCollidable(createRectangle(), levelGrid)

                assert.has_no.errors(function () levelGrid:remove(collidable) end)
            end)
        end)
    end)

    describe('Collidable:place()', function ()
        local levelGrid

        before_each(function ()
            levelGrid = createLevelGrid()
        end)

        it('Marks the tile of a rectangle of a tile', function ()
            createCollidable(createRectangle(32, 64, 32, 32), levelGrid)

            assert.are.equals(1, levelGrid:getTile({x = 2, y = 3}))
        end)

        it('Marks every tile of a rectangle', function ()
            createCollidable(createRectangle(32, 32, 96, 64), levelGrid)

            assert.are.equals(6, countOccupiedTiles(levelGrid))
            for x = 2, 4 do
                for y = 2, 3 do
                    assert.are_not.equals(0, levelGrid:getTile({x = x, y = y}), 'Tile ' .. x .. ', ' .. y .. ' is free.')
                end
            end
        end)

        it('Marks the tiles with the numberOnGrid of the collidable', function ()
            createCollidable(createRectangle(32, 32, 32, 32), levelGrid, 6)

            assert.are.equals(6, levelGrid:getTile({x = 2, y = 2}))
        end)

        it('Sets the collidable as the occupant of its tiles', function ()
            local collidable = createCollidable(createRectangle(32, 32, 64, 32), levelGrid)

            assert.are.equals(collidable, levelGrid:getOccupantInTile({x = 2, y = 2}))
            assert.are.equals(collidable, levelGrid:getOccupantInTile({x = 3, y = 2}))
        end)

        it('Doesnt mark tiles outside of its footprint', function ()
            createCollidable(createRectangle(32, 32, 64, 32), levelGrid)

            assert.is_true(levelGrid:isWalkable({x = 1, y = 2}))
            assert.is_true(levelGrid:isWalkable({x = 4, y = 2}))
            assert.is_true(levelGrid:isWalkable({x = 2, y = 1}))
            assert.is_true(levelGrid:isWalkable({x = 2, y = 3}))
        end)

        it('Makes the tiles not walkable', function ()
            createCollidable(createRectangle(32, 32, 32, 32), levelGrid)

            assert.is_false(levelGrid:isWalkable({x = 2, y = 2}))
        end)

        it('Doesnt mark any tile for an object without size', function ()
            createCollidable(createRectangle(64, 64, 0, 0), levelGrid)

            assert.are.equals(0, countOccupiedTiles(levelGrid))
        end)

        it('Marks only the tiles inside of the grid when it goes beyond the grid', function ()
            local smallLevelGrid = createLevelGrid({width = 4, height = 4})

            assert.has_no.errors(function ()
                createCollidable(createRectangle(96, 96, 96, 96), smallLevelGrid)
            end)

            assert.are.equals(1, countOccupiedTiles(smallLevelGrid))
            assert.are_not.equals(0, smallLevelGrid:getTile({x = 4, y = 4}))
        end)

        it('Doesnt fail for an object completely outside of the grid', function ()
            assert.has_no.errors(function ()
                createCollidable(createRectangle(5000, 5000, 64, 64), levelGrid)
            end)

            assert.are.equals(0, countOccupiedTiles(levelGrid))
        end)

        it('Keeps the tiles marked when it is placed again', function ()
            local collidable = createCollidable(createRectangle(32, 32, 64, 32), levelGrid)

            collidable:place()

            assert.are.equals(2, countOccupiedTiles(levelGrid))
        end)

        it('Stores the tiles it occupies', function ()
            local collidable = createCollidable(createRectangle(32, 32, 96, 64), levelGrid)

            assert.are.equals(6, #collidable.occupiedTiles)
            assert.are.same(collidable:getFootprint(), collidable.occupiedTiles)
        end)

        it('Stores no tiles for an object without size', function ()
            local collidable = createCollidable(createRectangle(64, 64, 0, 0), levelGrid)

            assert.are.same({}, collidable.occupiedTiles)
        end)

        it('Stores the tiles of a polygon', function ()
            local collidable = createCollidable(createTriangleWithOriginAtTheBottom(), levelGrid)

            assert.are.equals(4, #collidable.occupiedTiles)
            assert(containsPosition(collidable.occupiedTiles, 47, 4), 'Missing tile 47, 4.')
            assert(containsPosition(collidable.occupiedTiles, 48, 5), 'Missing tile 48, 5.')
        end)

        it('Keeps the same tiles stored when it is placed again', function ()
            local collidable = createCollidable(createRectangle(32, 32, 64, 32), levelGrid)

            collidable:place()

            assert.are.equals(2, #collidable.occupiedTiles)
        end)

        it('Frees its tiles when it is removed from the grid', function ()
            local collidable = createCollidable(createRectangle(32, 32, 96, 64), levelGrid)

            levelGrid:remove(collidable)

            assert.are.equals(0, countOccupiedTiles(levelGrid))
            assert.are.same({}, collidable.occupiedTiles)
        end)

        it('Removes it as the occupant of its tiles when it is removed from the grid', function ()
            local collidable = createCollidable(createRectangle(32, 32, 64, 32), levelGrid)

            levelGrid:remove(collidable)

            assert.is_nil(levelGrid:getOccupantInTile({x = 2, y = 2}))
            assert.is_nil(levelGrid:getOccupantInTile({x = 3, y = 2}))
        end)

        it('Keeps the other collidables when it is removed from the grid', function ()
            local removed = createCollidable(createRectangle(32, 32, 32, 32), levelGrid)
            local kept = createCollidable(createRectangle(128, 128, 32, 32), levelGrid)

            levelGrid:remove(removed)

            assert.are.equals(kept, levelGrid:getOccupantInTile({x = 5, y = 5}))
            assert.are.equals(1, countOccupiedTiles(levelGrid))
        end)

        it('Stores the whole footprint even when it overlaps another collidable', function ()
            createCollidable(createRectangle(0, 0, 64, 64), levelGrid)

            local overlapping = createCollidable(createRectangle(32, 32, 64, 64), levelGrid)

            assert.are.equals(4, #overlapping.occupiedTiles)
        end)

        describe('Overlapping collidables', function ()
            it('Marks the tiles of both collidables', function ()
                createCollidable(createRectangle(0, 0, 64, 64), levelGrid)
                createCollidable(createRectangle(32, 32, 64, 64), levelGrid)

                -- 4 tiles + 4 tiles with 1 shared
                assert.are.equals(7, countOccupiedTiles(levelGrid))
            end)

            it('Doesnt lose the tiles of the second collidable that dont overlap the first one', function ()
                createCollidable(createRectangle(0, 0, 64, 64), levelGrid)

                createCollidable(createRectangle(32, 32, 64, 64), levelGrid)

                assert.are_not.equals(0, levelGrid:getTile({x = 3, y = 3}), 'Tile of the second collidable is free.')
                assert.are_not.equals(0, levelGrid:getTile({x = 2, y = 3}), 'Tile of the second collidable is free.')
                assert.are_not.equals(0, levelGrid:getTile({x = 3, y = 2}), 'Tile of the second collidable is free.')
            end)

            it('Keeps the tiles of the first collidable', function ()
                createCollidable(createRectangle(0, 0, 64, 64), levelGrid)

                createCollidable(createRectangle(32, 32, 64, 64), levelGrid)

                assert.are_not.equals(0, levelGrid:getTile({x = 1, y = 1}))
                assert.are_not.equals(0, levelGrid:getTile({x = 2, y = 1}))
                assert.are_not.equals(0, levelGrid:getTile({x = 1, y = 2}))
            end)

            it('Marks a collidable that is completely inside of another one', function ()
                createCollidable(createRectangle(0, 0, 128, 128), levelGrid)

                assert.has_no.errors(function ()
                    createCollidable(createRectangle(32, 32, 32, 32), levelGrid)
                end)

                assert.are.equals(16, countOccupiedTiles(levelGrid))
            end)

            it('Marks the tiles when two collidables have the exact same area', function ()
                createCollidable(createRectangle(32, 32, 64, 64), levelGrid)
                createCollidable(createRectangle(32, 32, 64, 64), levelGrid)

                assert.are.equals(4, countOccupiedTiles(levelGrid))
            end)

            it('Marks adjacent collidables', function ()
                createCollidable(createRectangle(0, 0, 32, 32), levelGrid)
                createCollidable(createRectangle(32, 0, 32, 32), levelGrid)

                assert.are.equals(2, countOccupiedTiles(levelGrid))
            end)

            it('Makes the last collidable the occupant of a shared tile', function ()
                createCollidable(createRectangle(0, 0, 64, 64), levelGrid)
                local second = createCollidable(createRectangle(32, 32, 64, 64), levelGrid)

                assert.are.equals(second, levelGrid:getOccupantInTile({x = 2, y = 2}))
            end)
        end)

        describe('Polygons', function ()
            it('Marks the tiles of the bounding box of a triangle whose origin is at the bottom', function ()
                createCollidable(createTriangleWithOriginAtTheBottom(), levelGrid)

                assert.are.equals(4, countOccupiedTiles(levelGrid))
                for x = 47, 48 do
                    for y = 4, 5 do
                        assert.are_not.equals(0, levelGrid:getTile({x = x, y = y}), 'Tile ' .. x .. ', ' .. y .. ' is free.')
                    end
                end
            end)

            it('Marks the tiles of the bounding box of a triangle whose origin is at the top', function ()
                createCollidable(createTriangleWithOriginAtTheTop(), levelGrid)

                assert.are.equals(4, countOccupiedTiles(levelGrid))
                for x = 52, 53 do
                    for y = 4, 5 do
                        assert.are_not.equals(0, levelGrid:getTile({x = x, y = y}), 'Tile ' .. x .. ', ' .. y .. ' is free.')
                    end
                end
            end)

            it('Doesnt leave the origin of the object as the only marked tile', function ()
                createCollidable(createTriangleWithOriginAtTheBottom(), levelGrid)

                -- The origin of the object is at the pixel 1472, 160, which is in the tile 47, 6
                assert.are.equals(0, levelGrid:getTile({x = 47, y = 6}))
            end)
        end)
    end)

    describe('Collidable:getPosition()', function ()
        it('Returns the position', function ()
            local collidable = createCollidable(createRectangle(96, 160))

            assert.are.equals(collidable.position, collidable:getPosition())
        end)

        it('Returns the top-left corner of the bounding box for polygons', function ()
            local collidable = createCollidable(createTriangleWithOriginAtTheBottom())

            assert.are.same({x = 1472, y = 96}, collidable:getPosition())
        end)
    end)

    describe('Collidable:getSize()', function ()
        it('Returns the size', function ()
            local collidable = createCollidable(createRectangle(96, 160, 64, 32))

            assert.are.equals(collidable.size, collidable:getSize())
        end)

        it('Returns the size of the bounding box for polygons', function ()
            local collidable = createCollidable(createTriangleWithOriginAtTheBottom())

            assert.are.same({width = 64, height = 64}, collidable:getSize())
        end)
    end)

    describe('Collidable with the objects of the CastleOutside map', function ()
        local gameMap, objects

        setup(function ()
            gameMap = Sti('src/maps/CastleOutside.lua')
            objects = gameMap.layers['Collidable'].objects
        end)

        teardown(function ()
            gameMap, objects = nil, nil
        end)

        local createMapLevelGrid = function ()
            return createLevelGrid({width = gameMap.width, height = gameMap.height})
        end

        it('Has polygons to test', function ()
            local polygons = 0
            for i, object in ipairs(objects) do
                if object.shape == 'polygon' then
                    polygons = polygons + 1
                end
            end

            assert(polygons > 0, 'No polygons in the Collidable layer.')
        end)

        it('Has a bounding box that contains every vertex of each polygon', function ()
            for i, object in ipairs(objects) do
                if object.shape == 'polygon' then
                    local collidable = createCollidable(object)
                    local position, size = collidable:getPosition(), collidable:getSize()

                    for j, vertex in ipairs(object.polygon) do
                        assert(vertex.x >= position.x and vertex.x <= position.x + size.width,
                            'Vertex ' .. j .. ' of object ' .. object.id .. ' is outside of the bounding box in x.')
                        assert(vertex.y >= position.y and vertex.y <= position.y + size.height,
                            'Vertex ' .. j .. ' of object ' .. object.id .. ' is outside of the bounding box in y.')
                    end
                end
            end
        end)

        it('Has a bounding box that touches the polygon on every side', function ()
            for i, object in ipairs(objects) do
                if object.shape == 'polygon' then
                    local collidable = createCollidable(object)
                    local position, size = collidable:getPosition(), collidable:getSize()
                    local touchesLeft, touchesRight, touchesTop, touchesBottom = false, false, false, false

                    for j, vertex in ipairs(object.polygon) do
                        touchesLeft = touchesLeft or vertex.x == position.x
                        touchesRight = touchesRight or vertex.x == position.x + size.width
                        touchesTop = touchesTop or vertex.y == position.y
                        touchesBottom = touchesBottom or vertex.y == position.y + size.height
                    end

                    assert(touchesLeft and touchesRight and touchesTop and touchesBottom,
                        'Bounding box of object ' .. object.id .. ' is bigger than the polygon.')
                end
            end
        end)

        it('Uses the position and size of the object for rectangles', function ()
            for i, object in ipairs(objects) do
                if object.shape == 'rectangle' then
                    local collidable = createCollidable(object)

                    assert.are.same({x = object.x, y = object.y}, collidable:getPosition())
                    assert.are.same({width = object.width, height = object.height}, collidable:getSize())
                end
            end
        end)

        it('Has all of its objects aligned to the tiles', function ()
            local levelGrid = createMapLevelGrid()

            for i, object in ipairs(objects) do
                local collidable = createCollidable(object, levelGrid)
                local position, size = collidable:getPosition(), collidable:getSize()

                assert.are.equals(0, position.x % 32, 'Object ' .. object.id .. ' is not aligned in x.')
                assert.are.equals(0, position.y % 32, 'Object ' .. object.id .. ' is not aligned in y.')
                assert.are.equals(0, size.width % 32, 'Object ' .. object.id .. ' has a width that is not a multiple of a tile.')
                assert.are.equals(0, size.height % 32, 'Object ' .. object.id .. ' has a height that is not a multiple of a tile.')
            end
        end)

        it('Marks every tile of its footprint in the grid', function ()
            local levelGrid = createMapLevelGrid()
            local collidables = {}
            for i, object in ipairs(objects) do
                collidables[#collidables + 1] = createCollidable(object, levelGrid)
            end

            for i, collidable in ipairs(collidables) do
                for j, tile in ipairs(collidable:getFootprint()) do
                    if levelGrid:isTilePositionValid(tile) then
                        assert.are_not.equals(levelGrid._freeTileValue, levelGrid:getTile(tile),
                            'Tile ' .. tile.x .. ', ' .. tile.y .. ' of the collidable ' .. i .. ' is free.')
                    end
                end
            end
        end)

        it('Has an occupied tiles table for every collidable', function ()
            local levelGrid = createMapLevelGrid()

            for i, object in ipairs(objects) do
                assert.are.equals('table', type(createCollidable(object, levelGrid).occupiedTiles))
            end
        end)

        it('Occupies the same tiles regardless of the order the collidables are created', function ()
            local forwardLevelGrid, backwardLevelGrid = createMapLevelGrid(), createMapLevelGrid()

            for i = 1, #objects do
                createCollidable(objects[i], forwardLevelGrid)
            end
            for i = #objects, 1, -1 do
                createCollidable(objects[i], backwardLevelGrid)
            end

            for y = 1, forwardLevelGrid._gridSize.height do
                for x = 1, forwardLevelGrid._gridSize.width do
                    local tile = {x = x, y = y}
                    assert.are.equals(
                        forwardLevelGrid:isWalkable(tile),
                        backwardLevelGrid:isWalkable(tile),
                        'Tile ' .. x .. ', ' .. y .. ' depends on the order of the collidables.'
                    )
                end
            end
        end)
    end)
end)
