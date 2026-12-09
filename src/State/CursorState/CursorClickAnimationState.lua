---Cursor state shown while the player walks: draws a circle that grows to half a tile and shrinks back to zero
---@class CursorClickAnimationState: CursorDefaultState
---@field effectPosition Position Top-left corner, in pixels, of the area the circle is centered on
---@field effectSize Size Size, in pixels, of the area the circle is centered on
---@field tileSize integer Size, in pixels, of a grid tile; the circle grows up to half of it
---@field growthConstant number Radius growth, in pixels/second
---@field animationTimer number Time, in seconds, of the animation; the radius is this times `growthConstant`
---@field effectRadius number Current radius, in pixels, of the circle
---@field animationGrowing boolean If the circle is growing (`true`) or shrinking (`false`)
---@field numberOfLoops integer Loops (grow and shrink) already completed
---@field maxNumberOfLoops integer Loops to play before the circle disappears
CursorClickAnimationState = Class{__includes = CursorDefaultState}

---@class CursorClickAnimationStateDef: CursorMoveStateDef
---@field tileSize integer Size, in pixels, of a grid tile
---@field growthConstant number? Radius growth, in pixels/second. Default: `50`
---@field maxNumberOfLoops integer? Loops to play before the circle disappears. Default: `1`

---Initializes the state with the circle at radius zero, growing
---@param def CursorClickAnimationStateDef Initialization definitions for CursorClickAnimationState class
function CursorClickAnimationState:init(def)
    CursorDefaultState.init(self, def)
    self.effectPosition = def.position
    self.effectSize = def.size
    self.tileSize = def.tileSize

    self.growthConstant = def.growthConstant or 50
    self.animationTimer = 0
    self.effectRadius = 0
    self.animationGrowing = true
    self.numberOfLoops = 0
    self.maxNumberOfLoops = def.maxNumberOfLoops or 1
end

---Advances the animation. The radius never goes past half a tile, whatever `dt` is;
---after `maxNumberOfLoops` loops the radius stays at zero
---@param dt number Time, in seconds, since the last frame
---@param params CursorUpdateParams Parameters from `Player:updateCursor`.
function CursorClickAnimationState:update(dt, params)
    if self.numberOfLoops < self.maxNumberOfLoops then
        if self.animationGrowing then
            if self.effectRadius < self.tileSize / 2 then
                self.animationTimer = math.min(self.animationTimer + dt, (self.tileSize / 2) / self.growthConstant)
            else
                self.animationGrowing = false
            end
        else
            if self.effectRadius > 0 then
                self.animationTimer = math.max(self.animationTimer - dt, 0)
            else
                self.animationGrowing = true
                self.numberOfLoops = self.numberOfLoops + 1
            end
        end

        self.effectRadius = self.animationTimer * self.growthConstant
    else
        if self.effectRadius > 0 then
            self.effectRadius = 0
        end
    end
end

---Draws the circle centered on the area given on creation
function CursorClickAnimationState:draw()
    love.graphics.circle(
        'line', 
        self.effectPosition.x + self.effectSize.width / 2, 
        self.effectPosition.y + self.effectSize.height / 2, 
        self.effectRadius
    )
end

---Gets the name used to register the state in a `StateMachine`
---@return string stateName The name `'CursorClickAnimationState'`
function CursorClickAnimationState.getName()
    return 'CursorClickAnimationState'
end