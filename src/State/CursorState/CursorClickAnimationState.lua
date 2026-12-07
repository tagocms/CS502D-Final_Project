CursorClickAnimationState = Class{__includes = CursorDefaultState}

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

function CursorClickAnimationState:draw()
    love.graphics.circle(
        'line', 
        self.effectPosition.x + self.effectSize.width / 2, 
        self.effectPosition.y + self.effectSize.height / 2, 
        self.effectRadius
    )
end

function CursorClickAnimationState.getName()
    return 'CursorClickAnimationState'
end