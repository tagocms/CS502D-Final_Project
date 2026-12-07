require 'dependencies'

describe('Entity class tests', function ()
    local defaultAnimations = {
        ['idle'] = {
            frames = {1, 2, 3, 4, 5, 6},
            interval = 0.3,
            texture = 'player-soldier'
        },
        ['walk'] = {
            frames = {11, 12, 13, 14, 15, 16, 17, 18},
            interval = 0.1,
            texture = 'player-soldier'
        },
        ['jump'] = {
            frames = {21, 22, 23, 24, 25, 26},
            interval = 0.1,
            texture = 'player-soldier'
        }
    }

    local createLevelGrid = function (gridSize)
        return LevelGrid {
            tileSize = {width = 32, height = 32},
            gridSize = gridSize or {width = 10, height = 10}
        }
    end

    -- Positions are in pixels, top-left aligned. The tile (x, y) starts at ((x - 1) * 32, (y - 1) * 32)
    local createEntity = function (def)
        local def = def or {}

        return Entity {
            position = def.position or {x = 100, y = 200},
            size = def.size or {width = 32, height = 32},
            defaultAnimation = def.defaultAnimation or 'idle',
            animations = def.animations or defaultAnimations,
            levelGrid = def.levelGrid or createLevelGrid(),
            numberOnGrid = def.numberOnGrid,
            speed = def.speed
        }
    end

    local pixelsOfTile = function (tilePosition)
        return {x = (tilePosition.x - 1) * 32, y = (tilePosition.y - 1) * 32}
    end

    -- Creates an entity that starts exactly on the given tile
    local createEntityAtTile = function (levelGrid, tilePosition, def)
        local def = def or {}

        return createEntity({
            levelGrid = levelGrid,
            position = pixelsOfTile(tilePosition),
            size = def.size,
            numberOnGrid = def.numberOnGrid,
            speed = def.speed or 10
        })
    end

    -- Advances the timers (tweens) of the game by the given amount of seconds
    local advance = function (seconds)
        for i = 1, math.floor(seconds / 0.01 + 0.5) do
            Timer.update(0.01)
        end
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

    after_each(function ()
        Timer.clear()
    end)

    describe('Entity:init(def)', function ()
        local entity

        setup(function ()
            entity = createEntity()
        end)

        teardown(function ()
            entity = nil
        end)

        after_each(function ()
            entity = createEntity()
        end)

        it('Holds "n" initialized animations', function ()
            assert(tablelength(entity.animations) == 3, 'Incorrect number of animations.')
        end)

        it('Correctly initializes animations', function ()
            local animations = {}
            animations['idle'] = Animation {
                frames = {1, 2, 3, 4, 5, 6},
                interval = 0.3,
                texture = 'player-soldier'
            }
            animations['walk'] = Animation {
                frames = {11, 12, 13, 14, 15, 16, 17, 18},
                interval = 0.1,
                texture = 'player-soldier'
            }
            animations['jump'] = Animation {
                frames = {21, 22, 23, 24, 25, 26},
                interval = 0.1,
                texture = 'player-soldier'
            }
            assert.are.same(entity.animations, animations)
        end)

        it('Correctly initializes currentAnimation as nil when not passed a defaultAnimation', function ()
            local entity = createEntity({defaultAnimation = ''})

            assert.are.equals(nil, entity.currentAnimation)
        end)

        it('Correctly initializes currentAnimation as nil when passed a defaultAnimation but no animations', function ()
            local entity = createEntity({animations = {}})

            assert.are.equals(nil, entity.currentAnimation)
        end)

        it('Correctly initializes position as 0,0 when not passed a position', function ()
            local entity = createEntity({position = {}})

            assert.are.same(entity.position, {x = 0, y = 0})
        end)

        it('Correctly initializes size as 0,0 when not passed a size', function ()
            local entity = createEntity({size = {}})

            assert.are.same(entity.size, {width = 0, height = 0})
        end)

        it('Correctly initializes currentAnimation', function ()
            assert.are.equals(entity.animations['idle'], entity.currentAnimation)
        end)

        it('Correctly initializes position', function ()
            assert.are.same(entity.position, {x = 100, y = 200})
        end)

        it('Correctly initializes size', function ()
            assert.are.same(entity.size, {width = 32, height = 32})
        end)

        it('Correctly initializes the level grid', function ()
            local levelGrid = createLevelGrid()

            local entity = createEntity({levelGrid = levelGrid})

            assert.are.equals(levelGrid, entity.levelGrid)
        end)

        it('Correctly initializes the anchor tile from the pixel position', function ()
            -- Pixel (100, 200) is in the tile (4, 7)
            assert.are.same({x = 4, y = 7}, entity.anchorTilePosition)
        end)

        it('Correctly initializes the size in tiles from the pixel size', function ()
            assert.are.same({width = 1, height = 1}, entity.sizeInTiles)
        end)

        it('Correctly initializes the size in tiles of an entity bigger than a tile', function ()
            local entity = createEntity({position = {x = 0, y = 0}, size = {width = 96, height = 64}})

            assert.are.same({width = 3, height = 2}, entity.sizeInTiles)
        end)

        it('Correctly initializes numberOnGrid', function ()
            local entity = createEntity({numberOnGrid = 5})

            assert.are.equals(5, entity.numberOnGrid)
        end)

        it('Defaults numberOnGrid to 1', function ()
            assert.are.equals(1, entity.numberOnGrid)
        end)

        it('Correctly initializes speed', function ()
            local entity = createEntity({speed = 25})

            assert.are.equals(25, entity.speed)
        end)

        it('Defaults speed to 10 tiles per second', function ()
            assert.are.equals(10, entity.speed)
        end)

        it('Starts without moving and without being destroyed', function ()
            assert.is_false(entity.isMoving)
            assert.is_false(entity.isDestroyed)
        end)

        it('Starts without a path', function ()
            assert.is_nil(entity.path)
        end)

        describe('Occupation of the grid', function ()
            it('Occupies its tile in the grid', function ()
                local levelGrid = createLevelGrid()

                local entity = createEntity({levelGrid = levelGrid, numberOnGrid = 3})

                assert.are.equals(3, levelGrid:getTile({x = 4, y = 7}))
                assert.are.equals(entity, levelGrid:getOccupantInTile({x = 4, y = 7}))
            end)

            it('Stores the tiles it occupies', function ()
                assert.are.equals(1, #entity.occupiedTiles)
                assert.are.same({x = 4, y = 7}, entity.occupiedTiles[1])
            end)

            it('Only occupies its own tiles', function ()
                local levelGrid = createLevelGrid()

                createEntity({levelGrid = levelGrid})

                assert.are.equals(1, countOccupiedTiles(levelGrid))
            end)

            it('Occupies every tile of an entity bigger than a tile', function ()
                local levelGrid = createLevelGrid()

                local entity = createEntity({levelGrid = levelGrid, position = {x = 0, y = 0}, size = {width = 96, height = 96}})

                assert.are.equals(9, #entity.occupiedTiles)
                assert.are.equals(9, countOccupiedTiles(levelGrid))
                for x = 1, 3 do
                    for y = 1, 3 do
                        assert.are.equals(entity, levelGrid:getOccupantInTile({x = x, y = y}))
                    end
                end
            end)

            it('Allows entities in different tiles of the same grid', function ()
                local levelGrid = createLevelGrid()

                local first = createEntityAtTile(levelGrid, {x = 1, y = 1})
                local second = createEntityAtTile(levelGrid, {x = 2, y = 1})

                assert.are.equals(first, levelGrid:getOccupantInTile({x = 1, y = 1}))
                assert.are.equals(second, levelGrid:getOccupantInTile({x = 2, y = 1}))
            end)

            it('Fails with a clear message when the entity is partially outside of the grid', function ()
                assert.has_error(function ()
                    createEntity({position = {x = 288, y = 288}, size = {width = 96, height = 96}})
                end, 'Entity was not able to be placed during initialization.')
            end)

            it('Fails with a clear message when the entity is completely outside of the grid', function ()
                assert.has_error(function ()
                    createEntity({position = {x = 5000, y = 5000}})
                end, 'Entity was not able to be placed during initialization.')
            end)

            it('Fails with a clear message when the tile is occupied by another entity', function ()
                local levelGrid = createLevelGrid()
                createEntityAtTile(levelGrid, {x = 3, y = 3})

                assert.has_error(function ()
                    createEntityAtTile(levelGrid, {x = 3, y = 3})
                end, 'Entity was not able to be placed during initialization.')
            end)

            it('Fails with a clear message when the tile is a wall', function ()
                local levelGrid = createLevelGrid()
                levelGrid:setTile({x = 3, y = 3}, 9)

                assert.has_error(function ()
                    createEntityAtTile(levelGrid, {x = 3, y = 3})
                end, 'Entity was not able to be placed during initialization.')
            end)

            it('Doesnt change the grid when it fails to be placed', function ()
                local levelGrid = createLevelGrid()
                createEntityAtTile(levelGrid, {x = 3, y = 3})

                pcall(function () createEntityAtTile(levelGrid, {x = 3, y = 3}, {numberOnGrid = 7}) end)

                assert.are.equals(1, countOccupiedTiles(levelGrid))
                assert.are.equals(1, levelGrid:getTile({x = 3, y = 3}))
            end)
        end)
    end)

    describe('Entity:update(dt)', function ()
        local entity

        before_each(function ()
            entity = createEntity()
        end)

        after_each(function ()
            entity = nil
        end)

        it('Correctly updates the frame if there is a currentAnimation', function ()
            assert(entity.currentAnimation:getCurrentFrame() == 1)
            entity:update(0.31)
            assert(entity.currentAnimation:getCurrentFrame() == 2)
            entity:update(0.3)
            assert(entity.currentAnimation:getCurrentFrame() == 3)
            entity:update(0.3)
            assert(entity.currentAnimation:getCurrentFrame() == 4)
            entity:update(0.3)
            assert(entity.currentAnimation:getCurrentFrame() == 5)
            entity:update(0.3)
            assert(entity.currentAnimation:getCurrentFrame() == 6)
            entity:update(0.3)
            assert(entity.currentAnimation:getCurrentFrame() == 1)
        end)

        it('Uses the idle animation when not moving', function ()
            entity:setCurrentAnimation('walk')

            entity:update(0)

            assert.are.equals(entity.animations['idle'], entity.currentAnimation)
        end)

        it('Uses the walk animation when moving', function ()
            entity.isMoving = true

            entity:update(0)

            assert.are.equals(entity.animations['walk'], entity.currentAnimation)
        end)

        it('Goes back to the idle animation when it stops moving', function ()
            entity.isMoving = true
            entity:update(0)

            entity.isMoving = false
            entity:update(0)

            assert.are.equals(entity.animations['idle'], entity.currentAnimation)
        end)

        it('Does nothing when it is destroyed', function ()
            entity.isDestroyed = true
            entity.isMoving = true

            entity:update(0.31)

            assert.are.equals(entity.animations['idle'], entity.currentAnimation)
            assert.are.equals(1, entity.currentAnimation:getCurrentFrame())
        end)
    end)

    describe('Entity:setCurrentAnimation(newAnimation)', function ()
        local entity

        setup(function ()
            entity = createEntity()
        end)

        teardown(function ()
            entity = nil
        end)

        it('Correctly sets currentAnimation when valid animation is passed', function ()
            entity:setCurrentAnimation('walk')
            assert.are.equals(entity.animations['walk'], entity.currentAnimation)
        end)

        it('Correctly sets currentAnimation to nil when invalid animation passed', function ()
            entity:setCurrentAnimation('fly')
            assert.are.equals(nil, entity.currentAnimation)
        end)
    end)

    describe('Entity:moveTo(newTilePosition)', function ()
        local levelGrid, entity

        before_each(function ()
            levelGrid = createLevelGrid()
            entity = createEntityAtTile(levelGrid, {x = 1, y = 1})
        end)

        describe('Starting a movement', function ()
            it('Returns true when the movement began', function ()
                assert.is_true(entity:moveTo({x = 5, y = 1}))
            end)

            it('Starts moving', function ()
                entity:moveTo({x = 5, y = 1})

                assert.is_true(entity.isMoving)
            end)

            it('Stores the path', function ()
                entity:moveTo({x = 5, y = 1})

                assert(entity.path ~= nil, 'Path not stored.')
            end)

            it('Returns false for the tile the entity already is in', function ()
                assert.is_false(entity:moveTo({x = 1, y = 1}))
            end)

            it('Doesnt start moving for the tile the entity already is in', function ()
                entity:moveTo({x = 1, y = 1})

                assert.is_false(entity.isMoving)
                assert.is_nil(entity.path)
            end)

            it('Keeps working after a movement to its own tile', function ()
                entity:moveTo({x = 1, y = 1})

                assert.is_true(entity:moveTo({x = 3, y = 1}))
            end)

            it('Returns false when the destination is occupied by another entity', function ()
                createEntityAtTile(levelGrid, {x = 5, y = 1})

                assert.is_false(entity:moveTo({x = 5, y = 1}))
                assert.is_false(entity.isMoving)
            end)

            it('Returns false when the destination is a wall', function ()
                levelGrid:setTile({x = 5, y = 1}, 9)

                assert.is_false(entity:moveTo({x = 5, y = 1}))
            end)

            it('Returns false when the destination is walled off', function ()
                for y = 1, 10 do
                    levelGrid:setTile({x = 3, y = y}, 9)
                end

                assert.is_false(entity:moveTo({x = 5, y = 1}))
                assert.is_false(entity.isMoving)
                assert.is_nil(entity.path)
            end)

            it('Returns false when the entity doesnt fit in the destination', function ()
                local bigEntity = createEntityAtTile(createLevelGrid(), {x = 1, y = 1}, {size = {width = 64, height = 64}})

                assert.is_false(bigEntity:moveTo({x = 10, y = 10}))
            end)

            it('Returns false while a movement is in progress', function ()
                entity:moveTo({x = 5, y = 1})

                assert.is_false(entity:moveTo({x = 1, y = 5}))
            end)

            it('Ignores the new destination while a movement is in progress', function ()
                entity:moveTo({x = 5, y = 1})
                entity:moveTo({x = 1, y = 5})

                advance(1)

                assert.are.same({x = 5, y = 1}, entity.anchorTilePosition)
            end)
        end)

        describe('During the movement', function ()
            it('Keeps moving until the last step finishes', function ()
                entity:moveTo({x = 5, y = 1})

                -- 4 steps at 10 tiles per second take 0.4 seconds
                advance(0.35)

                assert.is_true(entity.isMoving)
            end)

            it('Stops moving when the last step finishes', function ()
                entity:moveTo({x = 5, y = 1})

                advance(0.45)

                assert.is_false(entity.isMoving)
            end)

            it('Takes the number of steps divided by the speed', function ()
                local fastEntity = createEntityAtTile(levelGrid, {x = 1, y = 5}, {speed = 20})
                fastEntity:moveTo({x = 5, y = 5})

                -- 4 steps at 20 tiles per second take 0.2 seconds
                advance(0.15)
                assert.is_true(fastEntity.isMoving)
                advance(0.1)
                assert.is_false(fastEntity.isMoving)
            end)

            it('Reserves the next tile in the grid right when each step begins', function ()
                entity:moveTo({x = 5, y = 1})

                advance(0.02)

                assert.are.equals(entity, levelGrid:getOccupantInTile({x = 2, y = 1}))
            end)

            it('Keeps the anchor equal to the occupied tile at every moment', function ()
                entity:moveTo({x = 5, y = 1})

                for i = 1, 60 do
                    Timer.update(0.01)

                    assert.are.same(entity.occupiedTiles[1], entity.anchorTilePosition,
                        'Anchor differs from the occupied tile after ' .. i .. ' ticks.')
                end
            end)

            it('Occupies one tile at every moment', function ()
                entity:moveTo({x = 5, y = 1})

                for i = 1, 60 do
                    Timer.update(0.01)

                    assert.are.equals(1, #entity.occupiedTiles)
                    assert.are.equals(1, countOccupiedTiles(levelGrid), 'Wrong number of occupied tiles after ' .. i .. ' ticks.')
                end
            end)

            it('Passes through each tile of the path in order', function ()
                entity:moveTo({x = 5, y = 1})
                local visited = {}

                for i = 1, 60 do
                    Timer.update(0.01)
                    local tile = entity.anchorTilePosition
                    if visited[#visited] ~= tile.x then
                        visited[#visited + 1] = tile.x
                    end
                end

                assert.are.same({2, 3, 4, 5}, visited)
            end)

            it('Frees the tile it left', function ()
                entity:moveTo({x = 3, y = 1})

                advance(0.3)

                assert.is_nil(levelGrid:getOccupantInTile({x = 1, y = 1}))
                assert.is_true(levelGrid:isWalkable({x = 1, y = 1}))
                assert.is_true(levelGrid:isWalkable({x = 2, y = 1}))
            end)

            it('Moves the sprite towards the destination', function ()
                entity:moveTo({x = 5, y = 1})

                advance(0.2)

                assert(entity.position.x > 0 and entity.position.x < 128, 'Sprite not between the origin and the destination.')
            end)

            it('Avoids the walls on its way', function ()
                levelGrid:setTile({x = 3, y = 1}, 9)
                entity:moveTo({x = 5, y = 1})

                for i = 1, 100 do
                    Timer.update(0.01)

                    assert.are_not.same({x = 3, y = 1}, entity.anchorTilePosition)
                end
                assert.are.same({x = 5, y = 1}, entity.anchorTilePosition)
            end)

            it('Avoids the other entities on its way', function ()
                local blocker = createEntityAtTile(levelGrid, {x = 3, y = 1})
                entity:moveTo({x = 5, y = 1})

                for i = 1, 100 do
                    Timer.update(0.01)

                    assert.are_not.same({x = 3, y = 1}, entity.anchorTilePosition)
                end
                assert.are.same({x = 5, y = 1}, entity.anchorTilePosition)
                assert.are.equals(blocker, levelGrid:getOccupantInTile({x = 3, y = 1}))
            end)
        end)

        describe('After the movement', function ()
            before_each(function ()
                entity:moveTo({x = 5, y = 1})
                advance(0.5)
            end)

            it('Is at the destination tile', function ()
                assert.are.same({x = 5, y = 1}, entity.anchorTilePosition)
            end)

            it('Occupies only the destination tile', function ()
                assert.are.same({{x = 5, y = 1}}, entity.occupiedTiles)
                assert.are.equals(entity, levelGrid:getOccupantInTile({x = 5, y = 1}))
                assert.are.equals(1, countOccupiedTiles(levelGrid))
            end)

            it('Has the sprite exactly on the destination tile', function ()
                assert.are.same({x = 128, y = 0}, entity.position)
            end)

            it('Clears the path', function ()
                assert.is_nil(entity.path)
            end)

            it('Is able to move again', function ()
                assert.is_true(entity:moveTo({x = 5, y = 4}))

                advance(0.5)

                assert.are.same({x = 5, y = 4}, entity.anchorTilePosition)
                assert.is_false(entity.isMoving)
            end)
        end)

        describe('When a step is blocked', function ()
            local blocker

            before_each(function ()
                blocker = createEntityAtTile(levelGrid, {x = 8, y = 8})
                entity:moveTo({x = 6, y = 1})
                advance(0.15)
                -- The entity is on the tile 3, 1 and its next step is the tile 4, 1
                levelGrid:move(blocker, {x = 4, y = 1})
                advance(1)
            end)

            it('Stops moving', function ()
                assert.is_false(entity.isMoving)
            end)

            it('Clears the path', function ()
                assert.is_nil(entity.path)
            end)

            it('Stays in the last tile it reached', function ()
                assert.are.same({x = 3, y = 1}, entity.anchorTilePosition)
                assert.are.same({{x = 3, y = 1}}, entity.occupiedTiles)
            end)

            it('Doesnt try the following steps', function ()
                assert.is_nil(levelGrid:getOccupantInTile({x = 5, y = 1}))
                assert.is_nil(levelGrid:getOccupantInTile({x = 6, y = 1}))
                assert.are.same({x = 64, y = 0}, entity.position)
            end)

            it('Keeps the other entity untouched', function ()
                assert.are.equals(blocker, levelGrid:getOccupantInTile({x = 4, y = 1}))
            end)

            it('Is able to move again', function ()
                assert.is_true(entity:moveTo({x = 3, y = 4}))
            end)
        end)

        describe('Entities bigger than a tile', function ()
            local bigEntity

            before_each(function ()
                local bigLevelGrid = createLevelGrid()
                bigEntity = createEntityAtTile(bigLevelGrid, {x = 1, y = 1}, {size = {width = 64, height = 64}})
                levelGrid = bigLevelGrid
            end)

            it('Moves to the destination', function ()
                assert.is_true(bigEntity:moveTo({x = 5, y = 1}))

                advance(0.5)

                assert.are.same({x = 5, y = 1}, bigEntity.anchorTilePosition)
                assert.is_false(bigEntity.isMoving)
            end)

            it('Keeps the anchor equal to its first occupied tile at every moment', function ()
                bigEntity:moveTo({x = 5, y = 1})

                for i = 1, 60 do
                    Timer.update(0.01)

                    assert.are.same(bigEntity.occupiedTiles[1], bigEntity.anchorTilePosition)
                    assert.are.equals(4, #bigEntity.occupiedTiles)
                end
            end)

            it('Occupies only its own tiles when it arrives', function ()
                bigEntity:moveTo({x = 5, y = 1})

                advance(0.5)

                assert.are.equals(4, countOccupiedTiles(levelGrid))
                assert.are.equals(bigEntity, levelGrid:getOccupantInTile({x = 6, y = 2}))
                assert.is_nil(levelGrid:getOccupantInTile({x = 1, y = 1}))
            end)

            it('Doesnt pass through a passage smaller than its size', function ()
                for y = 1, 10 do
                    if y ~= 5 then
                        levelGrid:setTile({x = 4, y = y}, 9)
                    end
                end

                assert.is_false(bigEntity:moveTo({x = 6, y = 5}))
            end)

            it('Passes through a passage of its size', function ()
                for y = 1, 10 do
                    if y ~= 5 and y ~= 6 then
                        levelGrid:setTile({x = 4, y = y}, 9)
                    end
                end

                assert.is_true(bigEntity:moveTo({x = 6, y = 5}))
                advance(1.5)

                assert.are.same({x = 6, y = 5}, bigEntity.anchorTilePosition)
            end)
        end)
    end)

    describe('Entity:setMovementTarget(pixelPosition)', function ()
        local levelGrid, entity

        before_each(function ()
            levelGrid = createLevelGrid()
            entity = createEntityAtTile(levelGrid, {x = 1, y = 1})
        end)

        it('Returns true and starts moving to a valid pixel position', function ()
            -- Center of the tile 5, 1
            assert.is_true(entity:setMovementTarget({x = 144, y = 16}))
            assert.is_true(entity.isMoving)
        end)

        it('Moves to the tile under the pixel position', function ()
            entity:setMovementTarget({x = 144, y = 16})

            advance(0.5)

            assert.are.same({x = 5, y = 1}, entity.anchorTilePosition)
        end)

        it('Returns false for the pixel position of its own tile', function ()
            assert.is_false(entity:setMovementTarget({x = 16, y = 16}))
            assert.is_false(entity.isMoving)
        end)

        it('Returns false for a pixel position before the start of the grid', function ()
            assert.is_false(entity:setMovementTarget({x = -100, y = -100}))
            assert.is_false(entity.isMoving)
        end)

        it('Returns false for a pixel position after the end of the grid', function ()
            assert.is_false(entity:setMovementTarget({x = 5000, y = 5000}))
            assert.is_false(entity.isMoving)
        end)

        it('Returns false for a pixel position of an occupied tile', function ()
            createEntityAtTile(levelGrid, {x = 5, y = 1})

            assert.is_false(entity:setMovementTarget({x = 144, y = 16}))
        end)

        it('Returns the same result as moveTo while moving', function ()
            entity:setMovementTarget({x = 144, y = 16})

            assert.is_false(entity:setMovementTarget({x = 16, y = 144}))
        end)

        it('Centers an entity bigger than a tile on the pixel position', function ()
            local levelGrid = createLevelGrid()
            local bigEntity = createEntityAtTile(levelGrid, {x = 1, y = 1}, {size = {width = 96, height = 96}})

            -- The center of the tile 6, 2 is the middle of a 3x3 entity, so its anchor is the tile 5, 1
            assert.is_true(bigEntity:setMovementTarget({x = 176, y = 48}))
            advance(0.6)

            assert.are.same({x = 5, y = 1}, bigEntity.anchorTilePosition)
        end)

        it('Rejects a pixel position that makes an entity bigger than a tile go outside of the grid', function ()
            local levelGrid = createLevelGrid()
            local bigEntity = createEntityAtTile(levelGrid, {x = 4, y = 4}, {size = {width = 96, height = 96}})

            -- The center of the tile 1, 1 would need the anchor 0, 0
            assert.is_false(bigEntity:setMovementTarget({x = 16, y = 16}))
        end)
    end)

    describe('Entity:remove()', function ()
        local levelGrid, entity

        before_each(function ()
            levelGrid = createLevelGrid()
            entity = createEntityAtTile(levelGrid, {x = 1, y = 1})
        end)

        it('Frees the tile of the entity', function ()
            entity:remove()

            assert.are.equals(0, countOccupiedTiles(levelGrid))
            assert.is_nil(levelGrid:getOccupantInTile({x = 1, y = 1}))
        end)

        it('Frees every tile of an entity bigger than a tile', function ()
            local bigEntity = createEntityAtTile(levelGrid, {x = 4, y = 4}, {size = {width = 96, height = 96}})

            bigEntity:remove()

            assert.are.equals(1, countOccupiedTiles(levelGrid))
        end)

        it('Marks the entity as destroyed', function ()
            entity:remove()

            assert.is_true(entity.isDestroyed)
        end)

        it('Clears the tiles occupied by the entity', function ()
            entity:remove()

            assert.are.same({}, entity.occupiedTiles)
        end)

        it('Doesnt fail when the entity is not moving', function ()
            assert.has_no.errors(function () entity:remove() end)
        end)

        it('Keeps the other entities', function ()
            local other = createEntityAtTile(levelGrid, {x = 5, y = 5})

            entity:remove()

            assert.are.equals(other, levelGrid:getOccupantInTile({x = 5, y = 5}))
        end)

        it('Allows another entity to use its tiles', function ()
            entity:remove()

            assert.has_no.errors(function () createEntityAtTile(levelGrid, {x = 1, y = 1}) end)
        end)

        describe('During a movement', function ()
            -- A movement of 5 steps takes 0.5 seconds; each moment below falls in a different step
            for _, moment in ipairs({0.05, 0.25, 0.45}) do
                describe('After ' .. moment .. ' seconds', function ()
                    before_each(function ()
                        entity:moveTo({x = 6, y = 1})
                        advance(moment)
                    end)

                    it('Doesnt fail', function ()
                        assert.has_no.errors(function () entity:remove() end)
                    end)

                    it('Stops the movement', function ()
                        entity:remove()

                        assert.is_false(entity.isMoving)
                        assert.is_nil(entity.path)
                    end)

                    it('Frees every tile of the grid', function ()
                        entity:remove()

                        assert.are.equals(0, countOccupiedTiles(levelGrid))
                    end)

                    it('Doesnt put the entity back in the grid when the timers pass', function ()
                        entity:remove()

                        advance(2)

                        assert.are.equals(0, countOccupiedTiles(levelGrid))
                        assert.are.same({}, entity.occupiedTiles)
                    end)

                    it('Stops the sprite where it was', function ()
                        entity:remove()
                        local positionAfterRemoving = {x = entity.position.x, y = entity.position.y}

                        advance(2)

                        assert.are.same(positionAfterRemoving, entity.position)
                    end)
                end)
            end
        end)
    end)

    describe('Entity:getCenterPixel()', function ()
        it('Returns the pixel at the center of the tile for an entity of a tile', function ()
            local entity = createEntity()

            -- Tile 4, 7
            assert.are.same({x = 112, y = 208}, entity:getCenterPixel())
        end)

        it('Returns the pixel at the center of the middle tile for a 3x3 entity', function ()
            local entity = createEntity({position = {x = 96, y = 64}, size = {width = 96, height = 96}})

            -- Anchor 4, 3: the middle tile is 5, 4
            assert.are.same({x = 144, y = 112}, entity:getCenterPixel())
        end)

        it('Follows the entity when it moves', function ()
            local levelGrid = createLevelGrid()
            local entity = createEntityAtTile(levelGrid, {x = 1, y = 1})
            entity:moveTo({x = 3, y = 1})

            advance(0.3)

            assert.are.same({x = 80, y = 16}, entity:getCenterPixel())
        end)
    end)

    describe('Entity:getClassName()', function ()
        it('Returns "Entity"', function ()
            assert.are.equals('Entity', createEntity():getClassName())
        end)
    end)
end)
