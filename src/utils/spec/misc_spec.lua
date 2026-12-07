require 'dependencies'

describe('Misc utilities tests', function ()
    describe('clamp(value, min, max)', function ()
        it('Returns the value when it is between the limits', function ()
            assert.are.equals(5, clamp(5, 0, 10))
        end)

        it('Returns the minimum when the value is below it', function ()
            assert.are.equals(0, clamp(-5, 0, 10))
        end)

        it('Returns the maximum when the value is above it', function ()
            assert.are.equals(10, clamp(15, 0, 10))
        end)

        it('Returns the value when it is equal to the minimum', function ()
            assert.are.equals(0, clamp(0, 0, 10))
        end)

        it('Returns the value when it is equal to the maximum', function ()
            assert.are.equals(10, clamp(10, 0, 10))
        end)

        it('Returns the limit when both limits are the same', function ()
            assert.are.equals(4, clamp(1, 4, 4))
            assert.are.equals(4, clamp(9, 4, 4))
            assert.are.equals(4, clamp(4, 4, 4))
        end)

        it('Works with negative limits', function ()
            assert.are.equals(-3, clamp(-3, -5, -1))
            assert.are.equals(-5, clamp(-9, -5, -1))
            assert.are.equals(-1, clamp(0, -5, -1))
        end)

        it('Works with decimal numbers', function ()
            assert.are.equals(0.5, clamp(0.5, 0, 1))
            assert.are.equals(0.25, clamp(0.1, 0.25, 0.75))
            assert.are.equals(0.75, clamp(0.9, 0.25, 0.75))
        end)

        it('Doesnt change the value when it is already inside of the limits', function ()
            local value = 7.3

            assert.are.equals(value, clamp(value, 0, 10))
        end)
    end)
end)
