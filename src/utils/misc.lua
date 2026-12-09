---Limits a value to an interval
---@param value number Value to limit
---@param min number Lower bound of the interval
---@param max number Upper bound of the interval
---@return number clampedValue `min` if the value is below it, `max` if above it, otherwise the value itself
function clamp(value, min, max)
    return math.min(math.max(value, min), max)
end
