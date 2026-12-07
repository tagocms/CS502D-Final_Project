require 'dependencies'

describe('Cursor class tests', function ()
    local createEffectParams = function ()
        return {
            position = {x = 64, y = 96},
            size = {width = 32, height = 32},
            tileSize = 32
        }
    end

    describe('Cursor:init(def)', function ()
        it('Starts in the default state', function ()
            local cursor = Cursor()

            assert.are.equals(CursorDefaultState.getName(), cursor:getStateName())
        end)

        it('Starts with a state already created', function ()
            local cursor = Cursor()

            assert(cursor.stateMachine.currentState ~= nil, 'Cursor has no current state.')
        end)

        it('Makes every cursor state available', function ()
            local cursor = Cursor()
            local params = createEffectParams()

            for i, state in ipairs({CursorMoveState, CursorInvalidState, CursorClickAnimationState, CursorDefaultState}) do
                cursor:changeState(state.getName(), params)

                assert.are.equals(state.getName(), cursor:getStateName())
            end
        end)
    end)

    describe('Cursor:changeState(stateName, newStateParams)', function ()
        local cursor

        before_each(function ()
            cursor = Cursor()
        end)

        it('Changes to the move state', function ()
            cursor:changeState(CursorMoveState.getName(), createEffectParams())

            assert.are.equals(CursorMoveState.getName(), cursor:getStateName())
        end)

        it('Changes to the invalid state', function ()
            cursor:changeState(CursorInvalidState.getName(), createEffectParams())

            assert.are.equals(CursorInvalidState.getName(), cursor:getStateName())
        end)

        it('Changes to the click animation state', function ()
            cursor:changeState(CursorClickAnimationState.getName(), createEffectParams())

            assert.are.equals(CursorClickAnimationState.getName(), cursor:getStateName())
        end)

        it('Changes back to the default state', function ()
            cursor:changeState(CursorMoveState.getName(), createEffectParams())

            cursor:changeState(CursorDefaultState.getName(), {})

            assert.are.equals(CursorDefaultState.getName(), cursor:getStateName())
        end)

        it('Passes the parameters to the new state', function ()
            local params = createEffectParams()

            cursor:changeState(CursorMoveState.getName(), params)

            local state = cursor.stateMachine.currentState
            assert.are.same({x = 64, y = 96}, state.effectPosition)
            assert.are.same({width = 32, height = 32}, state.effectSize)
        end)

        it('Passes the parameters to the click animation state', function ()
            cursor:changeState(CursorClickAnimationState.getName(), createEffectParams())

            assert.are.equals(32, cursor.stateMachine.currentState.tileSize)
        end)

        it('Doesnt enter the state again when it is already the current state', function ()
            cursor:changeState(CursorMoveState.getName(), createEffectParams())
            local stateBefore = cursor.stateMachine.currentState

            cursor:changeState(CursorMoveState.getName(), createEffectParams())

            assert.are.equals(stateBefore, cursor.stateMachine.currentState)
        end)

        it('Doesnt enter the default state again when it is already the current state', function ()
            local stateBefore = cursor.stateMachine.currentState

            cursor:changeState(CursorDefaultState.getName(), {})

            assert.are.equals(stateBefore, cursor.stateMachine.currentState)
        end)

        it('Keeps the current state when the state doesnt exist', function ()
            cursor:changeState(CursorMoveState.getName(), createEffectParams())

            cursor:changeState('UnknownState', {})

            assert.are.equals(CursorMoveState.getName(), cursor:getStateName())
        end)

        it('Doesnt change the parameters it receives', function ()
            local params = createEffectParams()
            local paramsBefore = deepcopy(params)

            cursor:changeState(CursorMoveState.getName(), params)

            assert.are.same(paramsBefore, params)
            assert.is_nil(params.imageData)
        end)

        it('Doesnt change the parameters it receives when the state is the same', function ()
            cursor:changeState(CursorMoveState.getName(), createEffectParams())
            local params = createEffectParams()
            local paramsBefore = deepcopy(params)

            cursor:changeState(CursorMoveState.getName(), params)

            assert.are.same(paramsBefore, params)
        end)

        it('Doesnt change the parameters it receives when the state is the default one', function ()
            local params = {}

            cursor:changeState(CursorMoveState.getName(), createEffectParams())
            cursor:changeState(CursorDefaultState.getName(), params)

            assert.are.same({}, params)
        end)

        it('Can use the same table of parameters for every change', function ()
            local params = createEffectParams()

            cursor:changeState(CursorMoveState.getName(), params)
            cursor:changeState(CursorInvalidState.getName(), params)
            cursor:changeState(CursorClickAnimationState.getName(), params)

            assert.are.equals(CursorClickAnimationState.getName(), cursor:getStateName())
        end)
    end)

    describe('Cursor:update(dt, params)', function ()
        it('Updates the effect of the current state', function ()
            local cursor = Cursor()
            cursor:changeState(CursorMoveState.getName(), createEffectParams())

            cursor:update(0.01, {position = {x = 200, y = 300}, size = {width = 64, height = 64}})

            local state = cursor.stateMachine.currentState
            assert.are.same({x = 200, y = 300}, state.effectPosition)
            assert.are.same({width = 64, height = 64}, state.effectSize)
        end)

        it('Doesnt fail in the default state', function ()
            local cursor = Cursor()

            assert.has_no.errors(function () cursor:update(0.01, {}) end)
        end)
    end)

    describe('Cursor:drawEffect()', function ()
        it('Doesnt fail in the default state', function ()
            local cursor = Cursor()

            assert.has_no.errors(function () cursor:drawEffect() end)
        end)
    end)

    describe('Cursor:getStateName()', function ()
        it('Returns the name of the current state', function ()
            local cursor = Cursor()
            cursor:changeState(CursorInvalidState.getName(), createEffectParams())

            assert.are.equals('CursorInvalidState', cursor:getStateName())
        end)

        it('Returns an empty name when there is no current state', function ()
            local cursor = Cursor()
            cursor.stateMachine.currentState = nil

            assert.are.equals('', cursor:getStateName())
        end)
    end)

    describe('Cursor.getImageName(stateName)', function ()
        it('Returns the move image for the move state', function ()
            assert.are.equals('move', Cursor.getImageName(CursorMoveState.getName()))
        end)

        it('Returns the blocked image for the invalid state', function ()
            assert.are.equals('action-blocked', Cursor.getImageName(CursorInvalidState.getName()))
        end)

        it('Returns the default image for the click animation state', function ()
            assert.are.equals('default', Cursor.getImageName(CursorClickAnimationState.getName()))
        end)

        it('Returns the default image for the default state', function ()
            assert.are.equals('default', Cursor.getImageName(CursorDefaultState.getName()))
        end)

        it('Returns the default image for an unknown state', function ()
            assert.are.equals('default', Cursor.getImageName('UnknownState'))
        end)

        it('Returns an image that exists for every state', function ()
            for i, state in ipairs({CursorMoveState, CursorInvalidState, CursorClickAnimationState, CursorDefaultState}) do
                assert(CURSOR_IMAGE_DATA[Cursor.getImageName(state.getName())] ~= nil,
                    'Image of ' .. state.getName() .. ' not found.')
            end
        end)
    end)

    describe('CursorClickAnimationState', function ()
        local createState = function (def)
            local def = def or {}

            return CursorClickAnimationState {
                imageData = CURSOR_IMAGE_DATA['default'],
                position = {x = 0, y = 0},
                size = {width = 32, height = 32},
                tileSize = 32,
                maxNumberOfLoops = def.maxNumberOfLoops
            }
        end

        it('Starts without radius', function ()
            assert.are.equals(0, createState().effectRadius)
        end)

        it('Grows the radius while the animation runs', function ()
            local state = createState()

            state:update(0.1)

            assert(state.effectRadius > 0, 'Radius did not grow.')
        end)

        it('Doesnt pass much of half of a tile before shrinking back', function ()
            local state = createState()
            local biggestRadius = 0

            for i = 1, 200 do
                state:update(0.01)
                biggestRadius = math.max(biggestRadius, state.effectRadius)
            end

            assert(biggestRadius > 0, 'Radius did not grow.')
            assert(biggestRadius < 32, 'Radius grew much more than the size of a tile.')
        end)

        it('Ends with no radius after its loops', function ()
            local state = createState({maxNumberOfLoops = 1})

            for i = 1, 300 do
                state:update(0.01)
            end

            assert.are.equals(0, state.effectRadius)
            assert.are.equals(1, state.numberOfLoops)
        end)

        it('Never has a negative radius, whatever the time between frames', function ()
            for _, frameTime in ipairs({0.001, 0.01, 0.016, 0.05, 0.2, 0.5}) do
                local state = createState()

                for i = 1, math.ceil(3 / frameTime) do
                    state:update(frameTime)

                    assert(state.effectRadius >= 0, 'Negative radius with frames of ' .. frameTime .. ' seconds.')
                end
            end
        end)

        it('Ends with no radius whatever the time between frames', function ()
            for _, frameTime in ipairs({0.001, 0.01, 0.016, 0.05, 0.2, 0.5}) do
                local state = createState()

                for i = 1, math.ceil(3 / frameTime) do
                    state:update(frameTime)
                end

                assert.are.equals(0, state.effectRadius, 'Radius left with frames of ' .. frameTime .. ' seconds.')
                assert.are.equals(1, state.numberOfLoops)
            end
        end)

        it('Stays at no radius after the animation ended', function ()
            local state = createState()
            for i = 1, 300 do
                state:update(0.01)
            end

            for i = 1, 50 do
                state:update(0.01)

                assert.are.equals(0, state.effectRadius)
            end
        end)

        it('Never grows past half of a tile, whatever the time between frames', function ()
            for _, frameTime in ipairs({0.001, 0.01, 0.016, 0.05, 0.2, 0.5}) do
                local state = createState()

                for i = 1, math.ceil(3 / frameTime) do
                    state:update(frameTime)

                    assert(state.effectRadius <= 16, 'Radius of ' .. state.effectRadius .. ' with frames of ' .. frameTime .. ' seconds.')
                end
            end
        end)

        it('Reaches exactly half of a tile, whatever the time between frames', function ()
            for _, frameTime in ipairs({0.001, 0.01, 0.016, 0.05, 0.2, 0.5}) do
                local state = createState()
                local biggestRadius = 0

                for i = 1, math.ceil(3 / frameTime) do
                    state:update(frameTime)
                    biggestRadius = math.max(biggestRadius, state.effectRadius)
                end

                assert.are.equals(16, biggestRadius, 'Wrong biggest radius with frames of ' .. frameTime .. ' seconds.')
            end
        end)

        it('Reaches half of a tile with frames of 60 per second', function ()
            local state = createState()
            local biggestRadius = 0

            for i = 1, 200 do
                state:update(1 / 60)
                biggestRadius = math.max(biggestRadius, state.effectRadius)
            end

            assert(biggestRadius >= 15 and biggestRadius <= 17, 'Biggest radius was ' .. biggestRadius .. '.')
        end)

        it('Doesnt start more loops than the maximum', function ()
            local state = createState({maxNumberOfLoops = 2})

            for i = 1, 600 do
                state:update(0.01)
            end

            assert.are.equals(2, state.numberOfLoops)
        end)
    end)
end)
