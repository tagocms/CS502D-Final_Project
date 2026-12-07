require 'dependencies'

describe('PlayState class tests', function ()
    local createPlayState = function ()
        return PlayState {gameMapPath = 'src/maps/CastleOutside.lua', callbacks = {enterNewState = function () end}}
    end

    -- Parameters the game gives to the states on every update
    local createUpdateParams = function (def)
        local def = def or {}
        local mouseButtonsPressed = KeysInteracted()
        if def.clicked then
            mouseButtonsPressed:setKeyInteracted(1)
        end

        return {
            keysDown = KeysInteracted(),
            keysPressed = def.keysPressed or KeysInteracted(),
            mouseButtonsDown = KeysInteracted(),
            mouseButtonsPressed = mouseButtonsPressed,
            mouseButtonsReleased = KeysInteracted(),
            realMousePosition = def.realMousePosition or {x = 0, y = 0},
            isMouseGrabbed = false
        }
    end

    local countOccupiedTilesBy = function (levelGrid, isOccupant)
        local count = 0
        for y = 1, levelGrid._gridSize.height do
            for x = 1, levelGrid._gridSize.width do
                local occupant = levelGrid:getOccupantInTile({x = x, y = y})
                if occupant and isOccupant(occupant) then
                    count = count + 1
                end
            end
        end

        return count
    end

    -- Finds an anchor, near the player, where the player can go and that is not the tile it already is in
    local findReachableAnchor = function (playState)
        local player, levelGrid = playState.player, playState.levelGrid
        local origin = player.anchorTilePosition

        for distance = 2, 6 do
            for i, direction in ipairs({{0, -1}, {-1, 0}, {1, 0}, {0, 1}}) do
                local target = {x = origin.x + direction[1] * distance, y = origin.y + direction[2] * distance}
                if levelGrid:isTilePositionValid(target) and levelGrid:getPath(origin, target, player) then
                    return target
                end
            end
        end

        return nil
    end

    after_each(function ()
        Timer.clear()
    end)

    describe('PlayState:init(def)', function ()
        local playState

        setup(function ()
            playState = createPlayState()
        end)

        teardown(function ()
            playState = nil
        end)

        it('Loads a 60x60 grid', function()
            local gameMap = playState.gameMap
            assert(gameMap.width * gameMap.height == 60 * 60, 'Map grid size divergent from 60 * 60.')
        end)

        it('Correctly initializes camera and collidables', function ()
            assert(playState.camera ~= nil, 'Camera not initialized.')
            assert(tablelength(playState.collidables) > 0, 'Collidables not loaded.')
        end)

        it('Doesnt create a physics world', function ()
            assert.is_nil(playState.world)
        end)

        it('Correctly initializes the level grid with the size of the map', function ()
            assert.are.same({width = 32, height = 32}, playState.levelGrid._tileSize)
            assert.are.same({width = 60, height = 60}, playState.levelGrid._gridSize)
            assert.are.equals(0, playState.levelGrid._freeTileValue)
        end)

        it('Correctly initializes the map size in pixels', function ()
            assert.are.same({width = 1920, height = 1920}, playState.mapSize)
        end)

        it('Correctly initializes the cursor', function ()
            assert.are.equals(Cursor, getmetatable(playState.cursor))
            assert.are.equals(CursorDefaultState.getName(), playState.cursor:getStateName())
        end)

        it('Correctly initializes player', function ()
            assert(playState.player ~= nil, 'Player not initialized.')
        end)

        it('Gives the cursor of the play state to the player', function ()
            assert.are.equals(playState.cursor, playState.player.cursor)
        end)

        it('Correctly initializes enemies', function ()
            assert(#playState.enemies == 2, 'Incorrect number of enemies initialized.')
        end)

        it('Starts with the debug turned off', function ()
            assert.is_false(playState.showDebug)
        end)

        describe('Grid', function ()
            it('Places the player in the grid', function ()
                assert.are.equals(9, #playState.player.occupiedTiles)
            end)

            it('Makes the player the occupant of each one of its tiles', function ()
                for i, tile in ipairs(playState.player.occupiedTiles) do
                    assert.are.equals(playState.player, playState.levelGrid:getOccupantInTile(tile),
                        'Tile ' .. tile.x .. ', ' .. tile.y .. ' of the player has another occupant.')
                end
            end)

            it('Places the player inside of the grid', function ()
                local player = playState.player

                for i, tile in ipairs(player:getFootprint()) do
                    assert.is_true(playState.levelGrid:isTilePositionValid(tile),
                        'Tile ' .. tile.x .. ', ' .. tile.y .. ' of the player is outside of the grid.')
                end
            end)

            it('Places the player inside of the map', function ()
                local player = playState.player

                assert(player.position.x >= 0 and player.position.x + player.size.width <= playState.mapSize.width,
                    'Player is outside of the map in x.')
                assert(player.position.y >= 0 and player.position.y + player.size.height <= playState.mapSize.height,
                    'Player is outside of the map in y.')
            end)

            it('Places every enemy in the grid', function ()
                for i, enemy in ipairs(playState.enemies) do
                    assert.are.equals(9, #enemy.occupiedTiles, 'Enemy ' .. i .. ' is not in the grid.')
                end
            end)

            it('Makes each enemy the occupant of each one of its tiles', function ()
                for i, enemy in ipairs(playState.enemies) do
                    for j, tile in ipairs(enemy.occupiedTiles) do
                        assert.are.equals(enemy, playState.levelGrid:getOccupantInTile(tile))
                    end
                end
            end)

            it('Doesnt share tiles between the player and the enemies', function ()
                -- Only entities have a class name; the collidables are the other occupants of the grid
                local occupiedByEntities = countOccupiedTilesBy(playState.levelGrid, function (occupant)
                    return occupant.getClassName ~= nil
                end)

                assert.are.equals((1 + #playState.enemies) * 9, occupiedByEntities)
            end)

            it('Marks every tile of every collidable', function ()
                local levelGrid = playState.levelGrid

                for i, collidable in ipairs(playState.collidables) do
                    for j, tile in ipairs(collidable:getFootprint()) do
                        if levelGrid:isTilePositionValid(tile) then
                            assert.is_false(levelGrid:isWalkable(tile),
                                'Tile ' .. tile.x .. ', ' .. tile.y .. ' of collidable ' .. i .. ' is walkable.')
                        end
                    end
                end
            end)

            it('Doesnt leave a collidable without a table of occupied tiles', function ()
                for i, collidable in ipairs(playState.collidables) do
                    assert.are.equals('table', type(collidable.occupiedTiles), 'Collidable ' .. i .. ' has no occupied tiles table.')
                end
            end)

            it('Places the player and the enemies in free tiles, away from the collidables', function ()
                for i, collidable in ipairs(playState.collidables) do
                    for j, tile in ipairs(collidable:getFootprint()) do
                        local occupant = playState.levelGrid:getOccupantInTile(tile)
                        assert.are_not.equals(playState.player, occupant)
                        for k, enemy in ipairs(playState.enemies) do
                            assert.are_not.equals(enemy, occupant)
                        end
                    end
                end
            end)
        end)
    end)

    describe('PlayState:getName()', function ()
        it('Returns "PlayState"', function ()
            assert.are.equals('PlayState', PlayState.getName())
        end)
    end)

    describe('PlayState:createEntity(name, pixelPosition)', function ()
        local playState

        before_each(function ()
            playState = createPlayState()
        end)

        -- Anchor of a free area of the size of the entities, found scanning the grid
        local findFreeAnchor = function (sizeInTiles)
            for y = 1, 60 do
                for x = 1, 60 do
                    if playState.levelGrid:isAreaFree({x = x, y = y}, sizeInTiles) then
                        return {x = x, y = y}
                    end
                end
            end
        end

        it('Creates a player for the "player" entity', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local player = playState:createEntity('player', pixelPosition)

            assert.are.equals('Player', player:getClassName())
        end)

        it('Gives the cursor of the play state to the player created', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local player = playState:createEntity('player', pixelPosition)

            assert.are.equals(playState.cursor, player.cursor)
        end)

        it('Creates a plain entity for the "enemy" entity', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local enemy = playState:createEntity('enemy', pixelPosition)

            assert.are.equals('Entity', enemy:getClassName())
        end)

        it('Uses the size defined for the entity', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local enemy = playState:createEntity('enemy', pixelPosition)

            assert.are.same(ENTITIES['enemy'].size, enemy.size)
        end)

        it('Uses the animations defined for the entity', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local enemy = playState:createEntity('enemy', pixelPosition)

            assert.are.equals(tablelength(ENTITIES['enemy'].animations), tablelength(enemy.animations))
            assert.are.equals(enemy.animations[ENTITIES['enemy'].defaultAnimation], enemy.currentAnimation)
        end)

        it('Puts the entity in the given pixel position', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local enemy = playState:createEntity('enemy', pixelPosition)

            assert.are.same(pixelPosition, enemy.position)
            assert.are.same(anchor, enemy.anchorTilePosition)
        end)

        it('Doesnt keep a reference to the table of the pixel position', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local enemy = playState:createEntity('enemy', pixelPosition)

            assert.are_not.equals(pixelPosition, enemy.position)
        end)

        it('Places the entity in the grid of the play state', function ()
            local anchor = findFreeAnchor({width = 3, height = 3})
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(anchor)

            local enemy = playState:createEntity('enemy', pixelPosition)

            assert.are.equals(playState.levelGrid, enemy.levelGrid)
            assert.are.equals(9, #enemy.occupiedTiles)
        end)

        it('Doesnt create an entity where there is no room for it', function ()
            local playerTile = playState.player.anchorTilePosition
            local pixelPosition = playState.levelGrid:convertPositionToPixelsInTileStart(playerTile)

            assert.has_error(function ()
                playState:createEntity('enemy', pixelPosition)
            end, 'Entity was not able to be placed during initialization.')
        end)
    end)

    describe('PlayState:update(dt, params)', function ()
        local playState

        before_each(function ()
            playState = createPlayState()
        end)

        describe('Camera', function ()
            local screenSize

            before_each(function ()
                screenSize = PlayState.getScreenSize()
            end)

            local placePlayer = function (x, y)
                playState.player.position.x = x
                playState.player.position.y = y
                playState:update(0, createUpdateParams())
            end

            local centerOfPlayer = function ()
                local player = playState.player
                return {
                    x = player.position.x + player.size.width / 2,
                    y = player.position.y + player.size.height / 2
                }
            end

            it('Correctly fixes the camera to player position when centered', function ()
                placePlayer(
                    playState.mapSize.width / 2 - playState.player.size.width / 2,
                    playState.mapSize.height / 2 - playState.player.size.height / 2
                )

                assert.are.equals(centerOfPlayer().x, playState.camera.x)
                assert.are.equals(centerOfPlayer().y, playState.camera.y)
            end)

            it('Fixes the camera to the center of the player and not to its corner', function ()
                placePlayer(
                    playState.mapSize.width / 2 - playState.player.size.width / 2,
                    playState.mapSize.height / 2 - playState.player.size.height / 2
                )

                assert.are.equals(playState.mapSize.width / 2, playState.camera.x)
                assert.are.equals(playState.mapSize.height / 2, playState.camera.y)
            end)

            it('Correctly fixes the camera to player position when to the left of the screen', function ()
                placePlayer(0, playState.mapSize.height / 2)

                assert.are.equals(screenSize.width / 2, playState.camera.x)
                assert.are.equals(centerOfPlayer().y, playState.camera.y)
            end)

            it('Correctly fixes the camera to player position when to the right of the screen', function ()
                placePlayer(playState.mapSize.width, playState.mapSize.height / 2)

                assert.are.equals((playState.mapSize.width - screenSize.width / 2), playState.camera.x)
                assert.are.equals(centerOfPlayer().y, playState.camera.y)
            end)

            it('Correctly fixes the camera to player position when to the top of the screen', function ()
                placePlayer(playState.mapSize.width / 2, 0)

                assert.are.equals(centerOfPlayer().x, playState.camera.x)
                assert.are.equals(screenSize.height / 2, playState.camera.y)
            end)

            it('Correctly fixes the camera to player position when to the bottom of the screen', function ()
                placePlayer(playState.mapSize.width / 2, playState.mapSize.height)

                assert.are.equals(centerOfPlayer().x, playState.camera.x)
                assert.are.equals((playState.mapSize.height - screenSize.height / 2), playState.camera.y)
            end)

            it('Keeps following the center of the player while it moves', function ()
                local target = findReachableAnchor(playState)
                assert(target ~= nil, 'No reachable tile found near the player.')
                playState.player:moveTo(target)

                for i = 1, 60 do
                    Timer.update(0.01)
                    playState:update(0.01, createUpdateParams())
                    local center = centerOfPlayer()

                    assert.are.equals(
                        clamp(center.x, screenSize.width / 2, playState.mapSize.width - screenSize.width / 2),
                        playState.camera.x
                    )
                    assert.are.equals(
                        clamp(center.y, screenSize.height / 2, playState.mapSize.height - screenSize.height / 2),
                        playState.camera.y
                    )
                end
            end)
        end)

        describe('Player', function ()
            -- Makes the mouse, as the game sees it, be in the center of the given anchor of the player
            local aimMouseAt = function (anchor)
                local center = playState.levelGrid:getCenterPixel(anchor, playState.player.sizeInTiles)
                playState.convertMousePositionToGame = function () return center end
            end

            it('Starts moving to the tile clicked', function ()
                local target = findReachableAnchor(playState)
                assert(target ~= nil, 'No reachable tile found near the player.')
                aimMouseAt(target)

                playState:update(0.01, createUpdateParams({clicked = true}))

                assert.is_true(playState.player.isMoving)
            end)

            it('Arrives at the tile clicked', function ()
                local target = findReachableAnchor(playState)
                assert(target ~= nil, 'No reachable tile found near the player.')
                aimMouseAt(target)
                playState:update(0.01, createUpdateParams({clicked = true}))

                for i = 1, 200 do
                    Timer.update(0.01)
                    playState:update(0.01, createUpdateParams())
                end

                assert.is_false(playState.player.isMoving)
                assert.are.same(target, playState.player.anchorTilePosition)
            end)

            it('Keeps occupying 9 tiles all along the movement', function ()
                local target = findReachableAnchor(playState)
                assert(target ~= nil, 'No reachable tile found near the player.')
                aimMouseAt(target)
                playState:update(0.01, createUpdateParams({clicked = true}))

                for i = 1, 100 do
                    Timer.update(0.01)
                    playState:update(0.01, createUpdateParams())

                    assert.are.equals(9, #playState.player.occupiedTiles)
                end
            end)

            it('Doesnt move when the mouse is not pressed', function ()
                local target = findReachableAnchor(playState)
                assert(target ~= nil, 'No reachable tile found near the player.')
                aimMouseAt(target)

                playState:update(0.01, createUpdateParams({clicked = false}))

                assert.is_false(playState.player.isMoving)
            end)

            it('Doesnt move when the click is on top of a view of the screen', function ()
                local target = findReachableAnchor(playState)
                assert(target ~= nil, 'No reachable tile found near the player.')
                aimMouseAt(target)
                local screenSize = PlayState.getScreenSize()
                -- The button to lock the camera is 200 pixels from the right border of the screen
                local realMousePosition = {x = screenSize.width - 195, y = 45}

                playState:update(0.01, createUpdateParams({clicked = true, realMousePosition = realMousePosition}))

                assert.is_false(playState.player.isMoving)
            end)

            it('Doesnt move when the click is on a wall', function ()
                local origin = playState.player.anchorTilePosition
                local wall = {x = origin.x, y = origin.y - 2}
                playState.levelGrid:setTile(wall, 9)
                aimMouseAt(wall)

                playState:update(0.01, createUpdateParams({clicked = true}))

                assert.is_false(playState.player.isMoving)
            end)

            it('Doesnt move when the click is on the tile the player is in', function ()
                aimMouseAt(playState.player.anchorTilePosition)

                playState:update(0.01, createUpdateParams({clicked = true}))

                assert.is_false(playState.player.isMoving)
            end)

            it('Uses the move cursor when the mouse is over a tile the player can go to', function ()
                local target = findReachableAnchor(playState)
                assert(target ~= nil, 'No reachable tile found near the player.')
                aimMouseAt(target)

                playState:update(0.01, createUpdateParams())

                assert.are.equals(CursorMoveState.getName(), playState.cursor:getStateName())
            end)
        end)

        describe('Debug', function ()
            it('Turns the debug on when "g" is pressed', function ()
                local keysPressed = KeysInteracted()
                keysPressed:setKeyInteracted('g')

                playState:update(0, createUpdateParams({keysPressed = keysPressed}))

                assert.is_true(playState.showDebug)
            end)

            it('Turns the debug off when "g" is pressed again', function ()
                local keysPressed = KeysInteracted()
                keysPressed:setKeyInteracted('g')
                playState:update(0, createUpdateParams({keysPressed = keysPressed}))

                playState:update(0, createUpdateParams({keysPressed = keysPressed}))

                assert.is_false(playState.showDebug)
            end)

            it('Keeps the debug as it is when "g" is not pressed', function ()
                playState:update(0, createUpdateParams())

                assert.is_false(playState.showDebug)
            end)
        end)
    end)
end)
