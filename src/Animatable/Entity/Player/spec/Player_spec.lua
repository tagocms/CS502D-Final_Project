require 'dependencies'

describe('Player class tests', function ()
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

    local createLevelGrid = function ()
        return LevelGrid {
            tileSize = {width = 32, height = 32},
            gridSize = {width = 10, height = 10}
        }
    end

    -- Positions are in pixels, top-left aligned. The tile (x, y) starts at ((x - 1) * 32, (y - 1) * 32)
    local createPlayer = function (def)
        local def = def or {}

        return Player {
            position = def.position or {x = 100, y = 200},
            size = def.size or {width = 32, height = 32},
            defaultAnimation = def.defaultAnimation or 'idle',
            animations = def.animations or defaultAnimations,
            levelGrid = def.levelGrid or createLevelGrid(),
            cursor = def.cursor or Cursor(),
            numberOnGrid = def.numberOnGrid,
            speed = def.speed or 500
        }
    end

    -- Creates a player that starts exactly on the given tile
    local createPlayerAtTile = function (levelGrid, tilePosition, def)
        local def = def or {}

        return createPlayer({
            levelGrid = levelGrid,
            position = {x = (tilePosition.x - 1) * 32, y = (tilePosition.y - 1) * 32},
            size = def.size,
            speed = def.speed or 10
        })
    end

    -- Pixel in the center of the given tile
    local centerOfTile = function (tilePosition)
        return {x = (tilePosition.x - 1) * 32 + 16, y = (tilePosition.y - 1) * 32 + 16}
    end

    local createUpdateParams = function (mousePosition, clicked, canInput)
        local mouseButtonsPressed = KeysInteracted()
        if clicked then
            mouseButtonsPressed:setKeyInteracted(1)
        end

        return {
            mousePosition = mousePosition or {x = 0, y = 0},
            mouseButtonsPressed = mouseButtonsPressed,
            canInput = canInput ~= false
        }
    end

    -- Updates the timers and the player, as the game does every frame
    local advance = function (player, seconds, params)
        local params = params or createUpdateParams()
        for i = 1, math.floor(seconds / 0.01 + 0.5) do
            Timer.update(0.01)
            player:update(0.01, params)
        end
    end

    local getStateName = function (player)
        return player.stateMachine.currentState.getName()
    end

    after_each(function ()
        Timer.clear()
    end)

    describe('Player:init(def)', function ()
        local player

        setup(function ()
            player = createPlayer()
        end)

        teardown(function ()
            player = nil
        end)

        after_each(function ()
            player = createPlayer()
        end)

        it('Holds "n" initialized animations', function ()
            assert(tablelength(player.animations) == 3, 'Incorrect number of animations.')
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
            assert.are.same(player.animations, animations)
        end)

        it('Correctly initializes currentAnimation as nil when not passed a defaultAnimation', function ()
            local player = createPlayer({defaultAnimation = ''})

            assert.are.equals(nil, player.currentAnimation)
        end)

        it('Correctly initializes currentAnimation as nil when passed a defaultAnimation but no animations', function ()
            local player = createPlayer({animations = {}})

            assert.are.equals(nil, player.currentAnimation)
        end)

        it('Correctly initializes position as 0,0 when not passed a position', function ()
            local player = createPlayer({position = {}})

            assert.are.same(player.position, {x = 0, y = 0})
        end)

        it('Correctly initializes size as 0,0 when not passed a size', function ()
            local player = createPlayer({size = {}})

            assert.are.same(player.size, {width = 0, height = 0})
        end)

        it('Correctly initializes currentAnimation', function ()
            assert.are.equals(player.animations['idle'], player.currentAnimation)
        end)

        it('Correctly initializes position', function ()
            assert.are.same(player.position, {x = 100, y = 200})
        end)

        it('Correctly initializes size', function ()
            assert.are.same(player.size, {width = 32, height = 32})
        end)

        it('Correctly initializes speed', function ()
            assert.are.equals(500, player.speed)
        end)

        it('Correctly initializes the cursor', function ()
            local cursor = Cursor()

            local player = createPlayer({cursor = cursor})

            assert.are.equals(cursor, player.cursor)
        end)

        it('Occupies its tile in the grid', function ()
            local levelGrid = createLevelGrid()

            local player = createPlayer({levelGrid = levelGrid})

            assert.are.equals(player, levelGrid:getOccupantInTile({x = 4, y = 7}))
        end)

        it('Starts in the idle state', function ()
            assert.are.equals(PlayerIdleState.getName(), getStateName(player))
        end)

        it('Provides the actions the states need', function ()
            assert.are.equals('function', type(player.commonStateParams.updateCursor))
            assert.are.equals('function', type(player.commonStateParams.performAction))
            assert.are.equals('function', type(player.commonStateParams.drawPath))
        end)
    end)

    describe('Player:update(dt, params)', function ()
        local player

        setup(function ()
            player = createPlayer()
        end)

        teardown(function ()
            player = nil
        end)

        it('Correctly updates the frame if there is a currentAnimation', function ()
            assert(player.currentAnimation:getCurrentFrame() == 1)
            player:update(0.31, createUpdateParams())
            assert(player.currentAnimation:getCurrentFrame() == 2)
            player:update(0.3, createUpdateParams())
            assert(player.currentAnimation:getCurrentFrame() == 3)
            player:update(0.3, createUpdateParams())
            assert(player.currentAnimation:getCurrentFrame() == 4)
            player:update(0.3, createUpdateParams())
            assert(player.currentAnimation:getCurrentFrame() == 5)
            player:update(0.3, createUpdateParams())
            assert(player.currentAnimation:getCurrentFrame() == 6)
            player:update(0.3, createUpdateParams())
            assert(player.currentAnimation:getCurrentFrame() == 1)
        end)
    end)

    describe('Player:update(dt, params) with the mouse', function ()
        local levelGrid, player

        before_each(function ()
            levelGrid = createLevelGrid()
            player = createPlayerAtTile(levelGrid, {x = 2, y = 2})
        end)

        it('Starts moving when the left button is pressed over a free tile', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true))

            assert.is_true(player.isMoving)
        end)

        it('Goes to the tile under the mouse', function ()
            local params = createUpdateParams(centerOfTile({x = 5, y = 2}), true)
            player:update(0.01, params)

            advance(player, 1)

            assert.are.same({x = 5, y = 2}, player.anchorTilePosition)
        end)

        it('Doesnt move when the button is not pressed', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), false))

            assert.is_false(player.isMoving)
        end)

        it('Doesnt move when it cant receive input', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true, false))

            assert.is_false(player.isMoving)
        end)

        it('Doesnt move when the tile under the mouse is a wall', function ()
            levelGrid:setTile({x = 5, y = 2}, 9)

            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true))

            assert.is_false(player.isMoving)
        end)

        it('Doesnt move when the mouse is outside of the grid', function ()
            player:update(0.01, createUpdateParams({x = -200, y = -200}, true))

            assert.is_false(player.isMoving)
        end)

        it('Goes to the moving state when it starts moving', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true))

            assert.are.equals(PlayerExploreMoveState.getName(), getStateName(player))
        end)

        it('Goes back to the idle state when it stops moving', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true))

            advance(player, 1)

            assert.is_false(player.isMoving)
            assert.are.equals(PlayerIdleState.getName(), getStateName(player))
        end)

        it('Stays in the moving state while it is moving', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true))

            advance(player, 0.15)

            assert.is_true(player.isMoving)
            assert.are.equals(PlayerExploreMoveState.getName(), getStateName(player))
        end)

        it('Ignores clicks while it is moving', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true))

            player:update(0.01, createUpdateParams(centerOfTile({x = 2, y = 6}), true))
            advance(player, 1)

            assert.are.same({x = 5, y = 2}, player.anchorTilePosition)
        end)

        it('Is able to move again after it stops', function ()
            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 2}), true))
            advance(player, 1)

            player:update(0.01, createUpdateParams(centerOfTile({x = 5, y = 6}), true))
            advance(player, 1)

            assert.are.same({x = 5, y = 6}, player.anchorTilePosition)
        end)
    end)

    describe('Player:performAction(actionType, actionParams)', function ()
        local levelGrid, player

        before_each(function ()
            levelGrid = createLevelGrid()
            player = createPlayerAtTile(levelGrid, {x = 2, y = 2})
        end)

        describe('Move', function ()
            it('Starts moving to a valid target', function ()
                player:performAction('move', {targetPosition = centerOfTile({x = 5, y = 2})})

                assert.is_true(player.isMoving)
            end)

            it('Goes to the moving state when the movement began', function ()
                player:performAction('move', {targetPosition = centerOfTile({x = 5, y = 2})})

                assert.are.equals(PlayerExploreMoveState.getName(), getStateName(player))
            end)

            it('Keeps the idle state when the target is the tile it already is in', function ()
                player:performAction('move', {targetPosition = centerOfTile({x = 2, y = 2})})

                assert.is_false(player.isMoving)
                assert.are.equals(PlayerIdleState.getName(), getStateName(player))
            end)

            it('Keeps the idle state when the target is outside of the grid', function ()
                player:performAction('move', {targetPosition = {x = -500, y = -500}})

                assert.is_false(player.isMoving)
                assert.are.equals(PlayerIdleState.getName(), getStateName(player))
            end)

            it('Keeps the idle state when the target is a wall', function ()
                levelGrid:setTile({x = 5, y = 2}, 9)

                player:performAction('move', {targetPosition = centerOfTile({x = 5, y = 2})})

                assert.is_false(player.isMoving)
                assert.are.equals(PlayerIdleState.getName(), getStateName(player))
            end)

            it('Keeps the idle state when the target is occupied by another entity', function ()
                Entity {
                    position = {x = 128, y = 32},
                    size = {width = 32, height = 32},
                    animations = defaultAnimations,
                    levelGrid = levelGrid
                }

                player:performAction('move', {targetPosition = centerOfTile({x = 5, y = 2})})

                assert.is_false(player.isMoving)
                assert.are.equals(PlayerIdleState.getName(), getStateName(player))
            end)

            it('Keeps the moving state when asked to move again during the movement', function ()
                player:performAction('move', {targetPosition = centerOfTile({x = 5, y = 2})})

                player:performAction('move', {targetPosition = centerOfTile({x = 2, y = 6})})

                assert.are.equals(PlayerExploreMoveState.getName(), getStateName(player))
            end)
        end)

        it('Ignores unknown actions', function ()
            assert.has_no.errors(function ()
                player:performAction('dance', {})
            end)
            assert.is_false(player.isMoving)
            assert.are.equals(PlayerIdleState.getName(), getStateName(player))
        end)
    end)

    describe('Player:updateCursor(dt, params, canInput)', function ()
        local levelGrid, player

        before_each(function ()
            levelGrid = createLevelGrid()
            player = createPlayerAtTile(levelGrid, {x = 2, y = 2})
        end)

        it('Uses the move cursor over a free tile', function ()
            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), true)

            assert.are.equals(CursorMoveState.getName(), player.cursor:getStateName())
        end)

        it('Uses the invalid cursor over a wall', function ()
            levelGrid:setTile({x = 5, y = 5}, 9)

            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), true)

            assert.are.equals(CursorInvalidState.getName(), player.cursor:getStateName())
        end)

        it('Uses the invalid cursor over a tile occupied by another entity', function ()
            Entity {
                position = {x = 128, y = 128},
                size = {width = 32, height = 32},
                animations = defaultAnimations,
                levelGrid = levelGrid
            }

            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), true)

            assert.are.equals(CursorInvalidState.getName(), player.cursor:getStateName())
        end)

        it('Uses the invalid cursor outside of the grid', function ()
            player:updateCursor(0.01, createUpdateParams({x = -200, y = -200}), true)

            assert.are.equals(CursorInvalidState.getName(), player.cursor:getStateName())
        end)

        it('Uses the invalid cursor when the entity wouldnt fit around the tile under the mouse', function ()
            local bigPlayer = createPlayerAtTile(createLevelGrid(), {x = 4, y = 4}, {size = {width = 96, height = 96}})

            -- A 3x3 entity centered on the tile 1, 1 would be partially outside of the grid
            bigPlayer:updateCursor(0.01, createUpdateParams(centerOfTile({x = 1, y = 1})), true)

            assert.are.equals(CursorInvalidState.getName(), bigPlayer.cursor:getStateName())
        end)

        it('Uses the move cursor over the tiles the player occupies', function ()
            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 2, y = 2})), true)

            assert.are.equals(CursorMoveState.getName(), player.cursor:getStateName())
        end)

        it('Uses the default cursor when it cant receive input', function ()
            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), false)

            assert.are.equals(CursorDefaultState.getName(), player.cursor:getStateName())
        end)

        it('Goes back to the default cursor when it stops being able to receive input', function ()
            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), true)

            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), false)

            assert.are.equals(CursorDefaultState.getName(), player.cursor:getStateName())
        end)

        it('Uses the click animation cursor while moving', function ()
            player:moveTo({x = 6, y = 2})

            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), true)

            assert.are.equals(CursorClickAnimationState.getName(), player.cursor:getStateName())
        end)

        it('Uses the click animation cursor while moving even without input', function ()
            player:moveTo({x = 6, y = 2})

            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 5})), false)

            assert.are.equals(CursorClickAnimationState.getName(), player.cursor:getStateName())
        end)

        it('Goes back to the move cursor after the movement ends', function ()
            player:moveTo({x = 4, y = 2})
            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 8, y = 8})), true)
            for i = 1, 40 do Timer.update(0.01) end

            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 8, y = 8})), true)

            assert.are.equals(CursorMoveState.getName(), player.cursor:getStateName())
        end)

        it('Follows the tile under the mouse with the cursor effect', function ()
            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 3})), true)

            local effect = player.cursor.stateMachine.currentState
            assert.are.same({x = 128, y = 64}, effect.effectPosition)
            assert.are.same(player.size, effect.effectSize)
        end)

        it('Updates the position of the cursor effect when the mouse moves', function ()
            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 5, y = 3})), true)

            player:updateCursor(0.01, createUpdateParams(centerOfTile({x = 7, y = 6})), true)

            local effect = player.cursor.stateMachine.currentState
            assert.are.same({x = 192, y = 160}, effect.effectPosition)
        end)

        it('Centers the cursor effect of an entity bigger than a tile on the tile under the mouse', function ()
            local bigPlayer = createPlayerAtTile(createLevelGrid(), {x = 1, y = 1}, {size = {width = 96, height = 96}})

            bigPlayer:updateCursor(0.01, createUpdateParams(centerOfTile({x = 6, y = 5})), true)

            -- The anchor is the tile 5, 4, which starts at the pixel 128, 96
            local effect = bigPlayer.cursor.stateMachine.currentState
            assert.are.same({x = 128, y = 96}, effect.effectPosition)
        end)
    end)

    describe('Player:setCurrentAnimation(newAnimation)', function ()
        local player

        setup(function ()
            player = createPlayer()
        end)

        teardown(function ()
            player = nil
        end)

        it('Correctly sets currentAnimation when valid animation is passed', function ()
            player:setCurrentAnimation('walk')
            assert.are.equals(player.animations['walk'], player.currentAnimation)
        end)

        it('Correctly sets currentAnimation to nil when invalid animation passed', function ()
            player:setCurrentAnimation('fly')
            assert.are.equals(nil, player.currentAnimation)
        end)
    end)

    describe('Player:getClassName()', function ()
        it('Returns "Player"', function ()
            assert.are.equals('Player', createPlayer():getClassName())
        end)
    end)
end)
