---Anything that has a position, a size and a set of named animations
---@class Animatable
---@field size Size Size, in pixels
---@field position Position Position, in pixels, of the top-left corner
---@field animations table<string, Animation> Animations, indexed by name (e.g. `'idle'`, `'walk'`)
---@field currentAnimation Animation? Animation being played; `nil` draws nothing
Animatable = Class{}

---@class AnimatableDef
---@field position Position Position, in pixels, of the top-left corner. Missing `x`/`y` default to `0`
---@field size Size Size, in pixels. Missing `width`/`height` default to `0`
---@field animations table<string, AnimationDef> Animation definitions, indexed by name
---@field defaultAnimation string? Name of the animation to start with. Default: `'idle'`

---Initializes an Animatable object
---@param def AnimatableDef Initialization definitions for Animatable class
function Animatable:init(def)
    self.position = {
        x = def.position.x or 0,
        y = def.position.y or 0
    }
    self.size = {
        width = def.size.width or 0,
        height = def.size.height or 0
    }

    self:initializeAnimations(def.animations, def.defaultAnimation)
end

---Builds the `Animation` objects from their definitions and selects the starting one.
---If the default animation does not exist, no animation is selected
---@param animations table<string, AnimationDef> Raw animation data to be constructed into a <string, Animation> table
---@param defaultAnimation string? Name of the default animation. Default: `'idle'`
function Animatable:initializeAnimations(animations, defaultAnimation)
    local defaultAnimation = defaultAnimation or 'idle'

    self.animations = {}
    for key, animation in pairs(animations) do
        local newAnimation = Animation {
            frames = animation.frames,
            interval = animation.interval,
            texture = animation.texture,
            looping = animation.looping ~= false,
        }  
        self.animations[key] = newAnimation
    end

    ---@type Animation?
    local currentAnimation
    if self.animations[defaultAnimation] then
        currentAnimation = self.animations[defaultAnimation]
    end
    self.currentAnimation = currentAnimation
end

---Advances the current animation. Does nothing if there is none
---@param dt number Time, in seconds, since the last frame
function Animatable:update(dt)
    if not self.currentAnimation then return end
    self.currentAnimation:update(dt)
end

---Selects the animation to be played. If the name does not exist, no animation is selected (nothing is drawn)
---@param newAnimation string Name of the animation
function Animatable:setCurrentAnimation(newAnimation)
    if self.animations[newAnimation] then
        self.currentAnimation = self.animations[newAnimation]
    else
        self.currentAnimation = nil
    end
end

---Draws the current frame at the object's position. Does nothing if there is no current animation
---@param scaleX number? Horizontal scale of the sprite. Default: `1`
---@param scaleY number? Vertical scale of the sprite. Default: `1`
---@param offsetX number? Horizontal origin offset, in unscaled sprite pixels. Default: `nil` (no offset)
---@param offsetY number? Vertical origin offset, in unscaled sprite pixels. Default: `nil` (no offset)
function Animatable:draw(scaleX, scaleY, offsetX, offsetY)
    local anim = self.currentAnimation
    if not anim then return end

    local scaleX = scaleX or 1
    local scaleY = scaleY or 1
    local offsetX = offsetX or nil
    local offsetY = offsetY or nil

    love.graphics.draw(
        TEXTURES[anim.texture], FRAMES[anim.texture][anim:getCurrentFrame()],
        self.position.x, self.position.y,
        nil,
        scaleX, scaleY,
        offsetX, offsetY,
        nil, nil
    )
end