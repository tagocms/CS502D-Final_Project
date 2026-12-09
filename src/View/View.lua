---Base class for the elements drawn over the screen (HUD)
---@class View
---@field size {width: number?, height: number?} Size, in pixels. `width` and `height` are `nil` when not given
---@field position {x: number?, y: number?} Position, in pixels, of the top-left corner. `x` and `y` are `nil` when no position is given
View = Class{}

---@class ViewDef
---@field size {width: number?, height: number?}? Size, in pixels; `width` and `height` may be left `nil` to be calculated by the subclass
---@field position {x: number?, y: number?}? Position, in pixels, of the top-left corner. Missing `x`/`y` default to `0`; without a position, both stay `nil`

---Axis-aligned bounding box in screen space
---@class Bbox
---@field size Size Size, in pixels
---@field position Position Position, in pixels, of the top-left corner

---Initializes a View object
---@param def ViewDef Initialization definitions for View class
function View:init(def)
    if def.size then
        self.size = {
            width = def.size.width or nil,
            height = def.size.height or nil
        }
    else
        self.size = {width = nil, height = nil}
    end
    if def.position then
        self.position = {
            x = def.position.x or 0,
            y = def.position.y or 0
        }
    else
        self.position = {x = nil, y = nil}
    end
end

---Does nothing; subclasses override it (also receiving `params`, a `GameUpdateParams`) to update every frame
---@param dt number Time, in seconds, since the last frame
function View:update(dt)

end

---Does nothing; subclasses override it to draw every frame
function View:draw()

end

---Gets the view's bounding box
---@return Bbox bbox The view's size and position
function View:getBbox()
    return {
        size = self.size,
        position = self.position
    }
end

---Resets the graphics state changed by views: the color goes back to white and the font to the default one
function View.clear()
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(love.graphics.newFont())
end

---Checks if two bounding boxes intersect (touching edges count as intersecting)
---@param bbox1 Bbox First bounding box
---@param bbox2 Bbox Second bounding box
---@return boolean isIntersecting `true` if the boxes intersect; `false` if not
function View.isIntersecting(bbox1, bbox2)
    if bbox1.position.x + bbox1.size.width < bbox2.position.x then
        return false
    end

    if bbox1.position.y + bbox1.size.height < bbox2.position.y then
        return false
    end

    if bbox1.position.x > bbox2.position.x + bbox2.size.width then
        return false
    end

    if bbox1.position.y > bbox2.position.y + bbox2.size.height then
        return false
    end

    return true
end
